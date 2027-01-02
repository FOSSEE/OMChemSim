package HeatExchangerChecks "Checks for the shell and tube heat exchanger"
  model TriangleLayout "Shell and tube example with a triangular tube layout: the triangle correlations must be used (pitch factor Cx = 1.154; before the fix a triangular layout silently fell through to the rotated-square ones, Cx = 1.414)"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(TubePattern = OMChemSim.Types.TubeLayout.Triangle));
  equation
    assert(abs(B1.Cx - 1.154) < 1e-12, "Triangular layout uses Cx = " + String(B1.Cx) + ", expected 1.154");
  end TriangleLayout;
  model OldTextOptions "Shell and tube example with FlowDirection = CoCurrent, TubeFluid = Hot and TubePattern = RotatedSquare but the deprecated Mode = \"CounterCurrent\", Case = \"Cold in Tube\" and Layout = \"Triangle\": the text options must win, giving exactly the results of TriangleLayout"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(FlowDirection = OMChemSim.Types.FlowArrangement.CoCurrent, TubeFluid = OMChemSim.Types.TubeSideFluid.Hot, TubePattern = OMChemSim.Types.TubeLayout.RotatedSquare, Mode = "CounterCurrent", Case = "Cold in Tube", Layout = "Triangle"));
  equation
    assert(abs(B1.Cx - 1.154) < 1e-12, "Layout = \"Triangle\" did not select the triangular layout: Cx = " + String(B1.Cx));
  end OldTextOptions;

  model HotInTubes "Shell and tube example with the hot fluid in the tubes: the tube-side pressure drop must be friction factor x length / diameter x passes x dynamic pressure, with the velocity from the stream's flow (before the fix the dynamic pressure divided instead: 0.09 Pa)"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(TubeFluid = OMChemSim.Types.TubeSideFluid.Hot));
    Real Fm(unit = "kg/s") = S1.F_p[1] * sum(S1.x_pc[1, :] .* C.MW) * 1e-3 "Hot stream";
    Real v(unit = "m/s") = Fm / B1.rho_h / (B1.Nts / B1.n * Modelica.Constants.pi / 4 * (B1.Di * 1e-3) ^ 2) "Velocity in the tubes of one pass";
    Real dP(unit = "Pa") = B1.f * B1.L / (B1.Di * 1e-3) * B1.n * B1.rho_h * v ^ 2 / 2;
  equation
    assert(abs(B1.Pdelt / dP - 1) < 5e-3, "Tube-side pressure drop " + String(B1.Pdelt) + " Pa, by hand " + String(dP));
    assert(dP > 1e3 and dP < 1e5, "Hand calculation out of the expected range");
  end HotInTubes;

  function BookF "Correction factor F from the outlet temperatures, for N shell passes with 2, 4, ... tube passes each (textbook formula of Bowman, Mueller and Nagle)"
    input Real Thi, Tho, Tci, Tco, N;
    output Real F;
  protected
    Real R = (Thi - Tho) / (Tco - Tci), P = (Tco - Tci) / (Thi - Tci);
    Real S = sqrt(R ^ 2 + 1) / (R - 1), W = ((1 - P * R) / (1 - P)) ^ (1 / N);
  algorithm
    F := S * log(W) / log((1 + W - S + S * W) / (1 + W + S - S * W));
  end BookF;

  model MeanDT "ShellTubeMeanDT against a numerical integration of the exchanger's differential equations (one shell pass, two tube passes), the textbook factor F (several shells) and the limits of one tube pass"
    extends Modelica.Icons.Example;
    import OMChemSim.Files.OtherFunctions.ShellTubeMeanDT;
    //Cold fluid: heat capacity flow 1, UA = NTU, inlet difference 1: NTU x mean difference = relative temperature rise P
    final parameter Real NTU[4] = {0.5, 1, 2, 3}, R[4] = {0.5, 1, 0.3, 0.6};
    final parameter Real Pnum[4] = {0.35691162, 0.46267099, 0.75774717, 0.70449268} "By numerical integration";
    final parameter Real P[4] = {NTU[i] * ShellTubeMeanDT(1, NTU[i], 1 / R[i], 1, 1, 2, true) for i in 1:4};
    final parameter Real P3 = 4 * ShellTubeMeanDT(1, 4, 1 / 0.9, 1, 3, 2, true) "Three shells, R = 0.9";
    final parameter Real F3 = P3 / 4 / (((1 - P3) - (1 - 0.9 * P3)) / log((1 - P3) / (1 - 0.9 * P3)));
  equation
    assert(max(abs(P - Pnum)) < 1e-7, "Differs from the numerical integration");
    assert(abs(F3 / BookF(1, 1 - 0.9 * P3, 0, P3, 3) - 1) < 1e-9, "Three shells: F = " + String(F3));
    assert(abs(2 * ShellTubeMeanDT(1, 2, 2, 1, 1, 1, true) - (1 - exp(-1)) / (1 - 0.5 * exp(-1))) < 1e-12, "One tube pass, counter-current");
    assert(abs(2 * ShellTubeMeanDT(1, 2, 2, 1, 1, 1, false) - (1 - exp(-3)) / 1.5) < 1e-12, "One tube pass, co-current");
    assert(abs(2 * ShellTubeMeanDT(1, 2, 1, 1, 1, 1, true) - 2 / 3) < 1e-9, "One tube pass, equal heat capacity flows");
    assert(abs(ShellTubeMeanDT(1, 2, 1 + 1e-9, 1, 2, 2, true) / ShellTubeMeanDT(1, 2, 1 + 1e-3, 1, 2, 2, true) - 1) < 1e-3, "Jump near equal heat capacity flows");
    assert(abs(ShellTubeMeanDT(1, 2, 3, 1, 1, 2, true) - ShellTubeMeanDT(1, 2, 3, 1, 1, 2, false)) < 1e-15, "With two tube passes the flow direction must not matter");
  end MeanDT;

  partial model Rated "Shell and tube example: heat and correction factor recalculated from the streams"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation;
    parameter Boolean co = false "Co-current, one tube pass";
    Real Qh = S1.F_p[1] * S1.H_p[1] - S3.F_p[1] * S3.H_p[1] "Heat given off by the hot stream";
    Real LMTD = if co then ((S1.T - S2.T) - (S3.T - S4.T)) / log((S1.T - S2.T) / (S3.T - S4.T)) else ((S1.T - S4.T) - (S3.T - S2.T)) / log((S1.T - S4.T) / (S3.T - S2.T));
    Real Area = B1.Shells * B1.Nts * Modelica.Constants.pi * B1.Do * 1e-3 * (B1.L - 2 * B1.Do * 1e-3) "Tube area of all shells";
  equation
    assert(abs(Qh / (B1.Uf * Area * LMTD * B1.F) - 1) < 1e-3, "The heat does not follow from U, the area, LMTD and F");
  end Rated;

  model TwoShells "Shell and tube example with two shells in series: twice the area, and F for two shell passes"
    extends Rated(B1(Shells = 2));
  equation
    assert(abs(B1.F / BookF(S1.T, S3.T, S2.T, S4.T, 2) - 1) < 1e-3, "F = " + String(B1.F) + ", textbook " + String(BookF(S1.T, S3.T, S2.T, S4.T, 2)));
  end TwoShells;

  model OneTubePassCoCurrent "Shell and tube example with one tube pass and co-current flow: no correction factor"
    extends Rated(co = true, B1(n = 1, FlowDirection = OMChemSim.Types.FlowArrangement.CoCurrent));
  equation
    assert(abs(B1.F - 1) < 1e-3, "F = " + String(B1.F));
  end OneTubePassCoCurrent;

  partial model GasCooler "Nitrogen with 20 mol% carbon dioxide at 420 K and 20 bar cooled by water at 300 K"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Nitrogen n2;
    parameter data.Carbondioxide co2;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {n2, co2, wat};
    parameter Real Fg = 300, Fw = 1000, Tg = 420, Tw = 300, Pg = 20e5, Pw = 5e5;
    OMChemSim.Examples.HeatExchanger.MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C), S4(Nc = Nc, C = C);
    replaceable OMChemSim.UnitOperations.HeatExchanger B1(C = C, Nc = Nc);
    Real Qh = S1.F_p[1] * S1.H_p[1] - S3.F_p[1] * S3.H_p[1] "Heat given off by the gas", Qc = S4.F_p[1] * S4.H_p[1] - S2.F_p[1] * S2.H_p[1] "Heat taken up by the water";
    Real Tm = (S1.T + S3.T) / 2 "Mean gas temperature";
    Real LMTD = ((S1.T - S4.T) - (S3.T - S2.T)) / log((S1.T - S4.T) / (S3.T - S2.T));
  equation
    connect(S1.Out, B1.In_Hot);
    connect(B1.Out_Hot, S3.In);
    connect(S2.Out, B1.In_Cold);
    connect(B1.Out_Cold, S4.In);
    S1.T = Tg;
    S1.P = Pg;
    S1.F_p[1] = Fg;
    S1.x_pc[1, :] = {0.8, 0.2, 0};
    S2.T = Tw;
    S2.P = Pw;
    S2.F_p[1] = Fw;
    S2.x_pc[1, :] = {0, 0, 1};
    assert(abs(Qh / Qc - 1) < 1e-6 and Qh > 0, "Heat given off " + String(Qh) + " W, taken up " + String(Qc) + " W");
    //Handbook values at 360 K and low pressure: nitrogen 2.04e-5 Pa.s and 0.0299 W/(m K), carbon dioxide 1.78e-5 and 0.0216;
    //they rise with about T^0.7 and T^0.9
    assert(abs(B1.mu_h / (1.99e-5 * (Tm / 360) ^ 0.7) - 1) < 0.05, "Gas viscosity " + String(B1.mu_h) + " Pa.s");
    assert(abs(B1.k_h / (0.0282 * (Tm / 360) ^ 0.9) - 1) < 0.05, "Gas thermal conductivity " + String(B1.k_h) + " W/(m K)");
    assert(abs(B1.rho_h / (Pg / (8.314 * Tm) * (0.8 * 28.0134 + 0.2 * 44.0095) * 1e-3) - 1) < 1e-3, "Gas density " + String(B1.rho_h) + " kg/m3");
    assert(abs(B1.Cphin / 31.8 - 1) < 0.02, "Gas heat capacity " + String(B1.Cphin) + " J/(mol K)");
  end GasCooler;

  model GasInShell "Design mode with a gas on the shell side: before, the vapour heat capacity was multiplied by the liquid composition (zero), so the gas passed through without giving off any heat"
    extends GasCooler(Fg = 600, redeclare OMChemSim.UnitOperations.HeatExchanger B1(CalcMode = OMChemSim.Types.ExchangerCalc.Design));
  equation
    assert(abs(Qh / (B1.Uf * B1.Af * LMTD * BookF(S1.T, S3.T, S2.T, S4.T, 1)) - 1) < 1e-3, "The heat does not follow from U, A, the temperatures and the factor F for one shell pass and two tube passes");
    assert(B1.he > 50 and B1.he < 0.2 * B1.hi, "The gas side should control the heat transfer: he = " + String(B1.he) + ", hi = " + String(B1.hi));
  end GasInShell;

  model GasInTubes "Design mode with the gas in the tubes: velocity and pressure drop from the ideal gas volume flow"
    extends GasCooler(Fg = 800, redeclare OMChemSim.UnitOperations.HeatExchanger B1(CalcMode = OMChemSim.Types.ExchangerCalc.Design, TubeFluid = OMChemSim.Types.TubeSideFluid.Hot));
    Real v(unit = "m/s") = Fg * 8.314 * Tm / Pg / (B1.Nts / B1.n * Modelica.Constants.pi / 4 * (B1.Di * 1e-3) ^ 2) "Velocity in the tubes of one pass";
  equation
    assert(abs(B1.vt / v - 1) < 2e-3, "Velocity " + String(B1.vt) + " m/s, by hand " + String(v));
    assert(abs(B1.Pdelt / (B1.f * B1.L / (B1.Di * 1e-3) * B1.n * B1.rho_h * v ^ 2 / 2) - 1) < 5e-3, "Pressure drop " + String(B1.Pdelt) + " Pa");
  end GasInTubes;

  model GasUA "U and A given: effectiveness of a counter-current exchanger, eps = (1 - exp(-NTU (1 - r)))/(1 - r exp(-NTU (1 - r))), from the heat capacity flows of the streams. This mode failed for any gas before (division by zero in the unused rating equations)"
    extends GasCooler(Fg = 100, redeclare OMChemSim.UnitOperations.HeatExchanger B1(CalcMode = OMChemSim.Types.ExchangerCalc.TwoValues));
    Real Ch = Qh / (S1.T - S3.T), Cc = Qc / (S4.T - S2.T), r = Ch / Cc, NTU = 60 * 50 / Ch;
    Real eps = (1 - exp(-NTU * (1 - r))) / (1 - r * exp(-NTU * (1 - r))) "The gas has the smaller heat capacity flow";
  equation
    B1.U = 60;
    B1.A = 50;
    assert(abs((S1.T - S3.T) / (S1.T - S2.T) - eps) < 1e-6, "Effectiveness " + String((S1.T - S3.T) / (S1.T - S2.T)) + ", by hand " + String(eps));
    //Equal end temperature differences (balanced exchanger): the usual formula is 0/0 there
    assert(abs(OMChemSim.Files.OtherFunctions.LogMean(10, 10) - 10) < 1e-12 and abs(OMChemSim.Files.OtherFunctions.LogMean(10, 10.021) / ((10 - 10.021) / log(10 / 10.021)) - 1) < 1e-10 and abs(OMChemSim.Files.OtherFunctions.LogMean(40, 10) - 30 / log(4)) < 1e-12, "Logarithmic mean");
    assert(abs(B1.Eff / (100 * Qh / (Ch * (S1.T - S2.T))) - 1) < 0.01, "Reported efficiency " + String(B1.Eff) + " %");
  end GasUA;

  model PartialCondenser "n-Hexane/n-decane vapour partly condensed by water with U and A given: the energy balance of the streams closes and the heat follows from U, A and the end temperatures"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Nhexane c6;
    parameter data.Ndecane c10;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c6, c10, wat};
    OMChemSim.Examples.HeatExchanger.MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C), S4(Nc = Nc, C = C);
    OMChemSim.UnitOperations.HeatExchanger B1(C = C, Nc = Nc);
    Real Qh = S1.F_p[1] * S1.H_p[1] - S3.F_p[1] * S3.H_p[1], Qc = S4.F_p[1] * S4.H_p[1] - S2.F_p[1] * S2.H_p[1];
    Real LMTD = ((S1.T - S4.T) - (S3.T - S2.T)) / log((S1.T - S4.T) / (S3.T - S2.T));
  equation
    connect(S1.Out, B1.In_Hot);
    connect(B1.Out_Hot, S3.In);
    connect(S2.Out, B1.In_Cold);
    connect(B1.Out_Cold, S4.In);
    S1.T = 440;
    S1.P = 1.5e5;
    S1.F_p[1] = 50;
    S1.x_pc[1, :] = {0.7, 0.3, 0};
    S2.T = 300;
    S2.P = 5e5;
    S2.F_p[1] = 1500;
    S2.x_pc[1, :] = {0, 0, 1};
    B1.U = 500;
    B1.A = 30;
    assert(S1.xvap > 1 - 1e-6 and S3.xvap > 0.3 and S3.xvap < 0.7, "The vapour should condense partly: vapour fraction " + String(S3.xvap));
    assert(abs(Qh / Qc - 1) < 1e-6 and abs(Qh / (500 * 30 * LMTD) - 1) < 1e-6, "Heat balance not closed");
  end PartialCondenser;

  model MixtureDensity "Equimolar n-hexane/n-hexadecane at 298.15 K, molecules of very different size: density from the literature densities 654.8 and 770.2 kg/m3 with additive volumes, 734.5 kg/m3 (the mean of the molar densities, used before, gives 860). The exchanger is so small that the temperature hardly changes"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Nhexane c6;
    parameter data.Nhexadecane c16;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c6, c16, wat};
    OMChemSim.Examples.HeatExchanger.MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C), S4(Nc = Nc, C = C);
    OMChemSim.UnitOperations.HeatExchanger B1(C = C, Nc = Nc);
    final parameter Real rhoRef(unit = "kg/m3") = (0.5 * 86.177 + 0.5 * 226.446) / (0.5 * 86.177 / 654.8 + 0.5 * 226.446 / 770.2) "Hand calculation: 734.5";
  equation
    connect(S1.Out, B1.In_Hot);
    connect(B1.Out_Hot, S3.In);
    connect(S2.Out, B1.In_Cold);
    connect(B1.Out_Cold, S4.In);
    S1.T = 298.15;
    S1.P = 5e5;
    S1.F_p[1] = 50;
    S1.x_pc[1, :] = {0.5, 0.5, 0};
    S2.T = 290;
    S2.P = 5e5;
    S2.F_p[1] = 100;
    S2.x_pc[1, :] = {0, 0, 1};
    B1.U = 500;
    B1.A = 0.1;
    assert(abs(B1.rho_h / rhoRef - 1) < 0.01, "Density " + String(B1.rho_h) + " kg/m3, by hand " + String(rhoRef));
    assert(abs(B1.rho_c / 998.8 - 1) < 0.01, "Water density " + String(B1.rho_c) + " kg/m3");
  end MixtureDensity;

  model DissolvedGas "Liquid n-hexane with 5 mol% dissolved methane (T > Tc) in the tubes: heat capacity as in the streams, 199 kJ/(kmol.K) (methane counted 827 instead of 36 before)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Nhexane c6;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c1, c6, wat};
    OMChemSim.Examples.HeatExchanger.MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C), S4(Nc = Nc, C = C);
    OMChemSim.UnitOperations.HeatExchanger B1(C = C, Nc = Nc, CalcMode = OMChemSim.Types.ExchangerCalc.Design, TubeFluid = OMChemSim.Types.TubeSideFluid.Hot);
    Real CpRef(unit = "kJ/(kmol.K)") "Methane as an ideal gas, n-hexane as a liquid";
  equation
    connect(S1.Out, B1.In_Hot);
    connect(B1.Out_Hot, S3.In);
    connect(S2.Out, B1.In_Cold);
    connect(B1.Out_Cold, S4.In);
    S1.T = 330;
    S1.P = 120e5;
    S1.F_p[1] = 300;
    S1.x_pc[1, :] = {0.05, 0.95, 0};
    S2.T = 295;
    S2.P = 5e5;
    S2.F_p[1] = 1500;
    S2.x_pc[1, :] = {0, 0, 1};
    CpRef = 0.05 * OMChemSim.Files.ThermodynamicFunctions.VapCpId(c1.VapCp, 330) + 0.95 * OMChemSim.Files.ThermodynamicFunctions.Correlation(c6.LiqCp, 330) / 1000;
    assert(S1.xvap < 1e-6 and S3.xvap < 1e-6, "The hot stream must be liquid");
    assert(abs(B1.Cphin / CpRef - 1) < 1e-6, "Heat capacity " + String(B1.Cphin) + " kJ/(kmol.K), expected " + String(CpRef));
    assert(abs(B1.Cphin / S1.Cp_p[2] - 1) < 1e-6, "Heat capacity " + String(B1.Cphin) + " kJ/(kmol.K), in the stream " + String(S1.Cp_p[2]));
  end DissolvedGas;

  model MisspeltMode "Heat exchanger with Mode = \"Counter Current\": was silently co-current (or short of equations) before; must now be rejected"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Mode = "Counter Current"));
  end MisspeltMode;

  model MisspeltCase "Heat exchanger with Case = \"Cold in tube\": was silently hot fluid in the tubes before; must now be rejected"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Case = "Cold in tube"));
  end MisspeltCase;

  model MisspeltLayout "Heat exchanger with Layout = \"Rotated triangle\": was silently a rotated square layout before; must now be rejected"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Layout = "Rotated triangle"));
  end MisspeltLayout;

  model OldTextDesign "Shell and tube example with the deprecated text option Cmode = \"Design\" and CalcMode = TwoValues: the text option must win"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(CalcMode = OMChemSim.Types.ExchangerCalc.TwoValues, Cmode = "Design"));
  equation
    assert(B1.Uf > 100 and abs(B1.F - 1) > 0.01, "Cmode = \"Design\" did not select the design calculation");
  end OldTextDesign;

  model OldTextTwoValues "First example with the deprecated Cmode in the spelling that the example had up to version 2.1, and CalcMode = Design: the text option must win"
    extends OMChemSim.Examples.HeatExchanger.HXSimulation(B1(CalcMode = OMChemSim.Types.ExchangerCalc.Design, Cmode = "Outlet Temparature"));
  equation
    assert(abs(B1.A * 300 * B1.LMTD / 2700e3 - 1) < 1e-6, "The area does not follow from the heat given");
  end OldTextTwoValues;

  model MisspeltCmode "Heat exchanger with Cmode = \"design\": must be rejected"
    extends OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Cmode = "design"));
  end MisspeltCmode;

  partial model StyreneToluene "The streams of the first example, without the two given values"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Styrene sty;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {sty, tol};
    parameter Real Th = 422.03889, Tc = 310.92778;
    OMChemSim.Examples.HeatExchanger.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = Th, P_feed = 344737.24128, F_feed = 181.46776, z_feed = {1, 0});
    OMChemSim.Examples.HeatExchanger.MS S2(Nc = Nc, C = C, IsFeed = true, T_feed = Tc, P_feed = 620527.03429, F_feed = 170.93083, z_feed = {0, 1});
    OMChemSim.Examples.HeatExchanger.MS S3(Nc = Nc, C = C), S4(Nc = Nc, C = C);
    OMChemSim.UnitOperations.HeatExchanger B1(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In_Hot);
    connect(B1.Out_Hot, S3.In);
    connect(S2.Out, B1.In_Cold);
    connect(B1.Out_Cold, S4.In);
  end StyreneToluene;

  model GivenEfficiency "Efficiency and U given, instead of the heat and U: must give the results of the first example"
    extends StyreneToluene;
  equation
    B1.U = 300;
    B1.Eff = 75.5445442204;
    assert(abs(B1.Qact / 2700e3 - 1) < 1e-6 and abs(B1.A / 274.7928109 - 1) < 1e-5, "Q = " + String(B1.Qact) + " W, A = " + String(B1.A) + " m2");
  end GivenEfficiency;

  model MSSRK "Material stream with Soave-Redlich-Kwong"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end MSSRK;

  model StateSRK "Soave-Redlich-Kwong for the heat exchanger"
    extends OMChemSim.Files.Models.MixtureState;
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end StateSRK;

  partial model MethaneRegenerators "The two regenerators of a Claude cycle for methane at 60.8 bar, with the streams of a DWSIM flowsheet. In R2 the hot stream would condense at the inlet temperature of the cold one"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane met;
    parameter Integer Nc = 1;
    parameter data.GeneralProperties C[Nc] = {met};
    parameter Real Ph = 6079500, Pc = 101325, Eff_DWSIM[2] = {50.0834, 91.6557}, Q_DWSIM[2] = {3074.105, 42695.027};
    MSSRK H1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = Ph, F_feed = 8.89119, z_feed = {1}), H2(Nc = Nc, C = C, IsFeed = true, T_feed = 292.0113, P_feed = Ph, F_feed = 6.66839, z_feed = {1});
    MSSRK C1(Nc = Nc, C = C, IsFeed = true, T_feed = 278.1004, P_feed = Pc, F_feed = 7.87273, z_feed = {1}), C2(Nc = Nc, C = C, IsFeed = true, T_feed = 118.757, P_feed = Pc, F_feed = 7.87273, z_feed = {1});
    MSSRK H1out(Nc = Nc, C = C, Pg = Ph, Tguess = 290), H2out(Nc = Nc, C = C, Pg = Ph, Tguess = 200), C1out(Nc = Nc, C = C, Tguess = 290), C2out(Nc = Nc, C = C, Tguess = 280);
    OMChemSim.UnitOperations.HeatExchanger R1(Nc = Nc, C = C, redeclare model State = StateSRK), R2(Nc = Nc, C = C, redeclare model State = StateSRK);
  equation
    connect(H1.Out, R1.In_Hot);
    connect(R1.Out_Hot, H1out.In);
    connect(C1.Out, R1.In_Cold);
    connect(R1.Out_Cold, C1out.In);
    connect(H2.Out, R2.In_Hot);
    connect(R2.Out_Hot, H2out.In);
    connect(C2.Out, R2.In_Cold);
    connect(R2.Out_Cold, C2out.In);
    R1.A = 5;
    R2.A = 10;
  end MethaneRegenerators;

  model EfficiencySRK "Efficiency with an equation of state against DWSIM: -149 % instead of 50 % for R1 before, because the residual enthalpy was left out"
    extends MethaneRegenerators;
  equation
    R1.U = 50;
    R2.Thout = 198.5;
    assert(abs(R1.Eff / Eff_DWSIM[1] - 1) < 2e-3 and abs(R2.Eff / Eff_DWSIM[2] - 1) < 2e-3, "Efficiencies " + String(R1.Eff) + " and " + String(R2.Eff) + " %, DWSIM " + String(Eff_DWSIM[1]) + " and " + String(Eff_DWSIM[2]) + " %");
  end EfficiencySRK;

  model GivenEfficiencySRK "Efficiency given with an equation of state: the heat must be that of DWSIM"
    extends MethaneRegenerators;
  equation
    R1.Eff = Eff_DWSIM[1];
    R2.Eff = Eff_DWSIM[2];
    assert(abs(R1.Qact / Q_DWSIM[1] - 1) < 2e-3 and abs(R2.Qact / Q_DWSIM[2] - 1) < 2e-3, "Heat " + String(R1.Qact) + " and " + String(R2.Qact) + " W, DWSIM " + String(Q_DWSIM[1]) + " and " + String(Q_DWSIM[2]) + " W");
  end GivenEfficiencySRK;

  model EfficiencyPhaseChange "Propane/n-butane/n-hexane that condenses partly and the same mixture that evaporates partly, with pressure drops: Qmax from material streams at the limiting conditions. Before, a change of phase was not included"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter data.Nhexane c6;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c3, c4, c6};
    parameter Real z[Nc] = {0.4, 0.35, 0.25};
    MSSRK S1(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 12e5, F_feed = 50, z_feed = z), S2(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 7e5, F_feed = 80, z_feed = z);
    MSSRK S3(Nc = Nc, C = C, Pg = 11e5, Tguess = 360), S4(Nc = Nc, C = C, Pg = 6e5, Tguess = 340);
    MSSRK L1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 11e5, F_feed = 50, z_feed = z) "Hot stream at the cold inlet temperature", L2(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 6e5, F_feed = 80, z_feed = z) "Cold stream at the hot inlet temperature";
    OMChemSim.UnitOperations.HeatExchanger B1(Nc = Nc, C = C, Pdelh = 1e5, Pdelc = 1e5, redeclare model State = StateSRK);
    Real Qh = 50 * (S1.H_p[1] - L1.H_p[1]), Qc = 80 * (L2.H_p[1] - S2.H_p[1]);
  equation
    connect(S1.Out, B1.In_Hot);
    connect(B1.Out_Hot, S3.In);
    connect(S2.Out, B1.In_Cold);
    connect(B1.Out_Cold, S4.In);
    B1.U = 500;
    B1.A = 20;
    assert(abs(B1.Qmaxh / Qh - 1) < 1e-6 and abs(B1.Qmaxc / Qc - 1) < 1e-6, "Qmaxh = " + String(B1.Qmaxh) + ", Qmaxc = " + String(B1.Qmaxc) + " W; from streams " + String(Qh) + " and " + String(Qc) + " W");
    assert(abs(B1.hotLimit.xvap - L1.xvap) < 1e-6 and S3.xvap > 0.01 and S3.xvap < 0.99, "The hot stream should condense partly: vapour fraction " + String(S3.xvap));
    assert(B1.Eff > 0 and B1.Eff < 100, "Efficiency " + String(B1.Eff) + " %");
  end EfficiencyPhaseChange;

  model TemperatureCross "Expected to stop: 4.5 MW is more than the streams can exchange. Before, the mean temperature difference was set to 1 K without a message"
    extends StyreneToluene;
  equation
    B1.U = 300;
    B1.Qact = 4500e3;
  end TemperatureCross;

  model ColdStreamHotter "Expected to stop: the stream at In_Hot is colder than the one at In_Cold"
    extends StyreneToluene(Th = 310, Tc = 400);
  equation
    B1.U = 300;
    B1.Qact = 500e3;
  end ColdStreamHotter;
end HeatExchangerChecks;
