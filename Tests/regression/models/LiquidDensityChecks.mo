package LiquidDensityChecks "Liquid densities near and above the critical temperature, and the units that use them"
  model AcrossTc "LiquidDensity from 300 to 900 K: the correlation itself well below the critical temperature, then positive, never rising and without a jump, also for compounds whose correlation ends below their critical temperature (acetic anhydride, methyl diethanolamine, acrolein)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import Simulator.Files.ThermodynamicFunctions.LiquidDensity;
    import Simulator.Files.ThermodynamicFunctions.Correlation;
    parameter data.Dimethylether c1;
    parameter data.Methane c2;
    parameter data.Aceticanhydride c3;
    parameter data.MethylDiEthanolAmine c4;
    parameter data.Acrolein c5;
    parameter Integer Nc = 5;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4, c5};
    parameter Integer M = 1201 "Temperatures, 0.5 K apart";
    final parameter Real rho[Nc, M] = {{LiquidDensity(C[i].LiqDen, C[i].Tc, 300 + 0.5 * (m - 1)) for m in 1:M} for i in 1:Nc};
    Real rmin = min(rho), up = max({max({rho[i, m + 1] / rho[i, m] - 1 for m in 1:M - 1}) for i in 1:Nc}), down = max({max({1 - rho[i, m + 1] / rho[i, m] for m in 1:M - 1}) for i in 1:Nc});
  equation
    assert(rmin > 1000, "Density not positive and liquid-like: " + String(rmin) + " mol/m3");
    assert(up <= 0, "A liquid density rises with temperature");
    assert(down < 0.05, "A liquid density jumps by " + String(100 * down) + " % within 0.5 K");
    assert(abs(rho[1, 1] / (1000 * Correlation(C[1].LiqDen, 300, C[1].Tc)) - 1) < 1e-12, "Below the critical temperature the correlation itself applies");
  end AcrossTc;

  model PumpDissolvedGas "Propane and n-hexane with 5 mol% dissolved methane (far above its critical temperature), pumped from 30 to 60 bar at 300 K: the density must agree with the Rackett densities of DensityRacket, another correlation, within 3 %. With the ideal gas density for methane it was 24 % lower and the power 32 % higher"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    model MS "Material stream with Peng-Robinson"
      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.PengRobinson;
    end MS;
    parameter data.Methane c1;
    parameter data.Propane c3;
    parameter data.Nhexane c6;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c1, c3, c6};
    parameter Real T = 300, P = 30e5, z[Nc] = {0.05, 0.3, 0.65};
    Simulator.UnitOperations.CentrifugalPump B1(C = C, Nc = Nc, Eff = 0.75);
    MS S1(C = C, Nc = Nc, Pg = 30e5), S2(C = C, Nc = Nc, Pg = 60e5);
    Simulator.Streams.EnergyStream E1;
    final parameter Real rhoR[Nc] = Simulator.Files.ThermodynamicFunctions.DensityRacket(Nc, T, P, C.Pc, C.Tc, C.Racketparam, C.AF, C.MW, {Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, T) for i in 1:Nc}) "kg/m3";
    final parameter Real vR(unit = "m3/mol") = sum(z .* C.MW ./ rhoR) * 1e-3 "Molar volume from the Rackett densities";
  equation
    connect(E1.Out, B1.En);
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = T;
    S1.P = P;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = z;
    B1.Pdel = 30e5;
    assert(S1.xvap < 1e-9, "The feed should be liquid");
    assert(abs(B1.rho * vR - 1) < 0.03, "Density " + String(B1.rho) + " mol/m3, Rackett " + String(1 / vR));
    assert(abs(B1.Q / (100 * 30e5 * vR / 0.75) - 1) < 0.03, "Power " + String(B1.Q) + " W, from the Rackett density " + String(100 * 30e5 * vR / 0.75));
  end PumpDissolvedGas;
end LiquidDensityChecks;
