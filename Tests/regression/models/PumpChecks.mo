package PumpChecks "Centrifugal pump: energy balance, power and NPSH"
  model Water "Water at 298.15 K and 1 atm pumped by 10 bar with an efficiency of 0.75. NPSH, power and temperature rise against hand calculations from steam-table values (997.05 kg/m3, vapour pressure 3169 Pa, 75.3 J/(mol K)); all the shaft power must reach the liquid. The second pump is given the power of the first and must find its pressure increase"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Water w;
    parameter Integer Nc = 1;
    parameter data.GeneralProperties C[Nc] = {w};
    parameter Real F = 100, T = 298.15, P = 101325, dP = 1e6, Eff = 0.75;
    Simulator.Examples.Pump.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc), S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.UnitOperations.CentrifugalPump B1(C = C, Nc = Nc, Eff = Eff), B2(C = C, Nc = Nc, Eff = Eff);
    Simulator.Streams.EnergyStream E1, E2;
    final parameter Real NPSH(unit = "m") = (P - 3169) / (997.05 * 9.80665) "Hand calculation: 10.04 m";
    final parameter Real W(unit = "W") = F * 18.015e-3 / 997.05 * dP / Eff "Hand calculation: volumetric flow x pressure increase / efficiency";
  equation
    connect(E1.Out, B1.En);
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(E2.Out, B2.En);
    connect(S3.Out, B2.In);
    connect(B2.Out, S4.In);
    S1.T = T;
    S1.P = P;
    S1.F_p[1] = F;
    S1.x_pc[1, :] = {1};
    B1.Pdel = dP;
    S3.T = T;
    S3.P = P;
    S3.F_p[1] = F;
    S3.x_pc[1, :] = {1};
    B2.Q = B1.Q;
    assert(abs(B1.NPSH / NPSH - 1) < 0.01, "NPSH " + String(B1.NPSH) + " m, by hand " + String(NPSH));
    assert(abs(E1.Q / W - 1) < 0.01, "Power " + String(E1.Q) + " W, by hand " + String(W));
    assert(abs((S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1]) / E1.Q - 1) < 1e-6, "The streams gain " + String(S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1]) + " W, but the pump takes " + String(E1.Q));
    assert(abs((S2.T - S1.T) / (W / (F * 75.3)) - 1) < 0.03, "Temperature rise " + String(S2.T - S1.T) + " K, by hand " + String(W / (F * 75.3)));
    assert(abs(B2.Pdel / dP - 1) < 1e-6, "Pressure increase from the power: " + String(B2.Pdel));
  end Water;
end PumpChecks;
