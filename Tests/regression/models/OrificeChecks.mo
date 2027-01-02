package OrificeChecks "Orifice plate. The reference values in the checks come from the Python package fluids 1.3.1 (ISO 5167-2)"
  import Simulator.Types.OrificeTaps;

  model Coefficient "Discharge coefficient for small, medium and large pipes, all tap positions and three Reynolds numbers"
    extends Modelica.Icons.Example;
    constant Real D[3] = {0.06, 0.2, 0.4}, beta[3] = {0.5, 0.5, 0.7}, Re[3] = {5e3, 1e5, 1e7};
    constant OrificeTaps Taps[3] = {OrificeTaps.Corner, OrificeTaps.Flange, OrificeTaps.Radius};
    constant Real ref[3, 3, 3] = {{{0.62877743, 0.6080771, 0.60388307}, {0.6275735, 0.60687316, 0.60267913}, {0.65882451, 0.6099542, 0.59922651}}, {{0.62749322, 0.60721403, 0.60306111}, {0.62677033, 0.60623603, 0.60205821}, {0.65819757, 0.60977876, 0.59909515}}, {{0.6276113, 0.60738874, 0.60324135}, {0.62640736, 0.6061848, 0.60203742}, {0.66281048, 0.616904, 0.60646567}}};
    Real Cd[3, 3, 3];
  equation
    for t in 1:3 loop
      for i in 1:3 loop
        for j in 1:3 loop
          Cd[t, i, j] = Simulator.Files.OtherFunctions.OrificeCoefficient(Re[j], beta[i], D[i], Taps[t]);
          assert(abs(Cd[t, i, j] - ref[t, i, j]) < 2e-8, "Discharge coefficient " + String(Cd[t, i, j]) + " instead of " + String(ref[t, i, j]));
        end for;
      end for;
    end for;
  end Coefficient;

  partial model Water "Water at 298.15 K and 5 bar"
    parameter Simulator.Files.ChemsepDatabase.Water wat;
    parameter Integer Nc = 1;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {wat};
    parameter Real F = 2500 "Molar flow, mol/s";
    Simulator.Examples.OrificePlate.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 298.15, P_feed = 500000, F_feed = F, z_feed = {1}), S2(Nc = Nc, C = C);
  end Water;

  model CornerTaps "Pressure difference and pressure drop, compared with the reference"
    extends Modelica.Icons.Example;
    extends Water;
    Simulator.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1, Taps = OrificeTaps.Corner);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    assert(abs(B1.Pdel_tap / 42285.3399 - 1) < 1e-6 and abs(B1.Pdel / 30979.8583 - 1) < 1e-6, "Pressure difference " + String(B1.Pdel_tap) + " Pa, pressure drop " + String(B1.Pdel) + " Pa");
  end CornerTaps;

  partial model Alcohols "Methanol, ethanol and water at 2 atm: two phases at 372 K, with the flow not given"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    Simulator.Examples.OrificePlate.MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C);
  equation
    S1.P = 202650;
    S1.x_pc[1, :] = {0.33, 0.33, 0.34};
  end Alcohols;

  model TwoPhases "Inlet in two phases: the density and the viscosity combine both"
    extends Modelica.Icons.Example;
    extends Alcohols;
    Simulator.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1);
    Simulator.Examples.OrificePlate.MS L(Nc = Nc, C = C), G(Nc = Nc, C = C), L2(Nc = Nc, C = C), G2(Nc = Nc, C = C);
    Simulator.UnitOperations.OrificePlate BL(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1), BG(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1);
    Real vmix "Volume of the liquid and the vapour, calculated from both phases alone";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = 372;
    S1.F_p[1] = 50;
//The liquid and the vapour of S1, each alone: slightly cooler and hotter, so that each is in one phase
    L.P = S1.P;
    L.T = S1.T - 0.01;
    L.F_p[1] = S1.F_p[2];
    L.x_pc[1, :] = S1.x_pc[2, :];
    G.P = S1.P;
    G.T = S1.T + 0.01;
    G.F_p[1] = S1.F_p[3];
    G.x_pc[1, :] = S1.x_pc[3, :];
    connect(L.Out, BL.In);
    connect(BL.Out, L2.In);
    connect(G.Out, BG.In);
    connect(BG.Out, G2.In);
    vmix = (1 - S1.xvap) * BL.v + S1.xvap * BG.v;
    assert(S1.xvap > 0.1 and S1.xvap < 0.9, "The inlet is not in two phases");
    assert(abs(vmix / B1.v - 1) < 1e-4 and abs(((1 - S1.xvap) / BL.mu + S1.xvap / BG.mu) * B1.mu - 1) < 1e-3, "The density or the viscosity of the mixture does not follow from its phases");
  end TwoPhases;

  model FlowFromOutletPressure "The flow follows from the pressure behind the plate"
    extends Modelica.Icons.Example;
    extends Alcohols;
    Simulator.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.1, Dori = 0.05);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = 350;
    S2.P = 190000;
  end FlowFromOutletPressure;

  model OrificeTooLarge "Expected to stop: orifice larger than the pipe"
    extends Water;
    Simulator.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.1, Dori = 0.2);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end OrificeTooLarge;

  model NoSize "Expected to stop: the diameters were not entered"
    extends Water;
    Simulator.UnitOperations.OrificePlate B1(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end NoSize;

  model OrificeTooSmall "Expected to stop: the pressure drop is larger than the inlet pressure"
    extends Water(F = 12000);
    Simulator.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end OrificeTooSmall;
end OrificeChecks;
