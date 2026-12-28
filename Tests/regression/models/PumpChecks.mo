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

  model MSPR "Material stream with Peng-Robinson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;

  model StatePR "Peng-Robinson for the pump"
    extends Simulator.Files.Models.MixtureState;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end StatePR;

  model MSW "Material stream with Wilson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.Wilson;
  end MSW;

  model StateWilson "Wilson for the pump"
    extends Simulator.Files.Models.MixtureState;
    extends Simulator.Files.ThermodynamicPackages.Wilson;
  end StateWilson;

  model DissolvedGas "Propane and n-hexane with 5 mol% dissolved methane at 300 K and 30 bar. NPSH with Peng-Robinson: bubble point against an independent calculation in Python, and equal to that of the stream. With Raoult's law (B2) the NPSH is negative although the liquid is far from boiling"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Propane c3;
    parameter data.Nhexane c6;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c1, c3, c6};
    constant Real PbRef(unit = "Pa") = 1294616.4054394353 "Python";
    MSPR S1(C = C, Nc = Nc, Pg = 30e5), S2(C = C, Nc = Nc, Pg = 60e5), S3(C = C, Nc = Nc, Pg = 60e5);
    Simulator.UnitOperations.CentrifugalPump B1(C = C, Nc = Nc, Eff = 0.75, redeclare model State = StatePR), B2(C = C, Nc = Nc, Eff = 0.75);
    Simulator.Streams.EnergyStream E1, E2;
  equation
    connect(E1.Out, B1.En);
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(E2.Out, B2.En);
    connect(S1.Out, B2.In);
    connect(B2.Out, S3.In);
    S1.T = 300;
    S1.P = 30e5;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.05, 0.3, 0.65};
    B1.Pdel = 30e5;
    B2.Pdel = 30e5;
    assert(abs(B1.Pvap / PbRef - 1) < 1e-5, "Bubble point " + String(B1.Pvap) + " Pa, reference " + String(PbRef));
    assert(abs(B1.Pvap / S1.Pbubl - 1) < 1e-9, "Bubble point of the pump " + String(B1.Pvap) + " Pa, of the stream " + String(S1.Pbubl));
    assert(abs(B1.NPSH / ((30e5 - PbRef) / (B1.rho * S1.MW_p[1] * 1e-3 * Modelica.Constants.g_n)) - 1) < 1e-5, "NPSH " + String(B1.NPSH) + " m");
    assert(B2.NPSH < 0, "NPSH with Raoult's law " + String(B2.NPSH) + " m");
    assert(abs(B1.Q / B2.Q - 1) < 1e-9 and abs(S2.T - S3.T) < 1e-6, "The package may change the NPSH only");
  end DissolvedGas;

  model NonIdeal "Methanol/water at 330 K and 1 atm with Wilson: bubble point against an independent calculation in Python; with Raoult's law it would be 26 % lower"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol c1;
    parameter data.Water c2;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {c1, c2};
    constant Real PbRef(unit = "Pa") = 38826.57541732511 "Python";
    MSW S1(C = C, Nc = Nc), S2(C = C, Nc = Nc, Pg = 1e6);
    Simulator.UnitOperations.CentrifugalPump B1(C = C, Nc = Nc, Eff = 0.75, redeclare model State = StateWilson);
    Simulator.Streams.EnergyStream E1;
  equation
    connect(E1.Out, B1.En);
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = 330;
    S1.P = 101325;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.2, 0.8};
    B1.Pout = 1e6;
    assert(abs(B1.Pvap / PbRef - 1) < 1e-6, "Bubble point " + String(B1.Pvap) + " Pa, reference " + String(PbRef));
  end NonIdeal;

  model NoBubblePoint "Methane at 300 K and 100 bar, a dense gas without a bubble point: the vapour pressure counts as 0"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter Integer Nc = 1;
    parameter data.GeneralProperties C[Nc] = {c1};
    MSPR S1(C = C, Nc = Nc, Pg = 1e7), S2(C = C, Nc = Nc, Pg = 1.5e7);
    Simulator.UnitOperations.CentrifugalPump B1(C = C, Nc = Nc, Eff = 0.75, redeclare model State = StatePR);
    Simulator.Streams.EnergyStream E1;
  equation
    connect(E1.Out, B1.En);
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = 300;
    S1.P = 1e7;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {1};
    B1.Pdel = 5e6;
    assert(B1.Pvap == 0 and B1.NPSH > 0, "Vapour pressure " + String(B1.Pvap) + " Pa, NPSH " + String(B1.NPSH) + " m");
  end NoBubblePoint;
end PumpChecks;
