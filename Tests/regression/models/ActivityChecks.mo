package ActivityChecks "NRTL, UNIQUAC and Wilson packages: bubble and dew points, vapour feeds, heating through the dew point, parameters and the Poynting correction"
  import Spec = Simulator.Types.FlashSpec;
  import Given = Simulator.Types.ThermalSpec;

  model MSNRTL
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.NRTL;
  end MSNRTL;

  model MSUNIQUAC
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC;
  end MSUNIQUAC;

  model StateNRTL
    extends Simulator.Files.Models.MixtureState;
    extends Simulator.Files.ThermodynamicPackages.NRTL;
  end StateNRTL;

  model StateUNIQUAC
    extends Simulator.Files.Models.MixtureState;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC;
  end StateUNIQUAC;

  partial model Alcohols "Methanol, ethanol and water"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    parameter Real z[Nc] = {0.3, 0.3, 0.4};
    replaceable model MS = MSNRTL;
  end Alcohols;

  partial model Feeds "Bubble point, half vaporised and dew point at 1 atm and at 350 K, against values calculated outside the library"
    extends Alcohols;
    parameter Real TB, TH, TD "Bubble point, half vaporised and dew point at 1 atm, K";
    parameter Real PB, PD "Bubble and dew point at 350 K, Pa";
    parameter Real GB[Nc] "Activity coefficients of the liquid z at 350 K";
    MS B(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0, F_feed = 10, z_feed = z), H(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0.5, F_feed = 10, z_feed = z), D(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 1, F_feed = 10, z_feed = z);
    MS B1(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 350, xvap_feed = 0, F_feed = 10, z_feed = z), D1(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 350, xvap_feed = 1, F_feed = 10, z_feed = z);
    MS V(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 101325, F_feed = 10, z_feed = z), L(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 10, z_feed = z) "Superheated vapour and subcooled liquid";
  equation
    assert(max(abs({B.T - TB, H.T - TH, D.T - TD})) < 1e-5, "Temperatures at 1 atm " + String(B.T, significantDigits = 10) + ", " + String(H.T, significantDigits = 10) + ", " + String(D.T, significantDigits = 10) + " K, expected " + String(TB, significantDigits = 10) + ", " + String(TH, significantDigits = 10) + ", " + String(TD, significantDigits = 10));
    assert(max(abs({B1.P / PB, D1.P / PD} .- 1)) < 1e-6, "Pressures at 350 K " + String(B1.P, significantDigits = 9) + ", " + String(D1.P, significantDigits = 9) + " Pa, expected " + String(PB, significantDigits = 9) + ", " + String(PD, significantDigits = 9));
    assert(max(abs({B1.gmabubl_c[i] / GB[i] - 1 for i in 1:Nc})) < 1e-6, "Activity coefficients differ from the reference");
    assert(V.xvap > 1 - 1e-9 and L.xvap < 1e-9, "Vapour fractions " + String(V.xvap) + " and " + String(L.xvap) + ", expected 1 and 0");
  end Feeds;

  model FeedsNRTL "Vapour feeds with NRTL: PVF at 1 did not solve before"
    extends Feeds(TB = 348.6649944, TH = 350.4323472, TD = 354.1517614, PB = 106670.41, PD = 86021.978, GB = {0.9856064, 1.2235631, 1.4653212});
    extends Modelica.Icons.Example;
  end FeedsNRTL;

  model FeedsUNIQUAC "Vapour feeds with UNIQUAC"
    extends Feeds(redeclare model MS = MSUNIQUAC, TB = 348.5801871, TH = 350.2521656, TD = 354.0616949, PB = 107085.34, PD = 86194.901, GB = {0.9770767, 1.2476951, 1.4739197});
    extends Modelica.Icons.Example;
  end FeedsUNIQUAC;

  partial model Heating "Heated to the dew point by the vapour fraction, then with 95 %, 100 % and 100.1 % of that duty"
    extends Alcohols;
    replaceable model State = StateNRTL constrainedby Simulator.Files.Models.MixtureState;
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 3e5, F_feed = 100, z_feed = z);
    Simulator.UnitOperations.Heater V(C = C, Nc = Nc, Eff = 1, Pdel = 1e5, Spec = Given.VapourFraction, xvapout_spec = 1, redeclare model State = State), Q1(C = C, Nc = Nc, Eff = 1, Pdel = 1e5), Q2(C = C, Nc = Nc, Eff = 1, Pdel = 1e5), Q3(C = C, Nc = Nc, Eff = 1, Pdel = 1e5);
    MS SV(Nc = Nc, C = C), SQ1(Nc = Nc, C = C), SQ2(Nc = Nc, C = C), SQ3(Nc = Nc, C = C);
    parameter Real TDEW "Dew point at 2e5 Pa, K";
  equation
    connect(S1.Out, V.In);
    connect(S1.Out, Q1.In);
    connect(S1.Out, Q2.In);
    connect(S1.Out, Q3.In);
    connect(V.Out, SV.In);
    connect(Q1.Out, SQ1.In);
    connect(Q2.Out, SQ2.In);
    connect(Q3.Out, SQ3.In);
    Q1.Q = 0.95 * V.Q;
    Q2.Q = V.Q;
    Q3.Q = 1.001 * V.Q;
    assert(abs(V.Tout - TDEW) < 1e-4 and abs(Q2.Tout - TDEW) < 1e-4, "Dew point " + String(V.Tout, significantDigits = 9) + " K from the vapour fraction and " + String(Q2.Tout, significantDigits = 9) + " K from the duty, expected " + String(TDEW, significantDigits = 9));
    assert(SQ1.xvap > 0.9 and SQ1.xvap < 0.99 and Q1.Tout < TDEW, "95 % of the duty must leave some liquid, vapour fraction " + String(SQ1.xvap));
    assert(SQ3.xvap > 1 - 1e-9 and Q3.Tout > TDEW + 0.5, "100.1 % of the duty must give superheated vapour, T " + String(Q3.Tout) + " K, vapour fraction " + String(SQ3.xvap));
  end Heating;

  model HeatingNRTL
    extends Heating(TDEW = 372.7182818);
    extends Modelica.Icons.Example;
  end HeatingNRTL;

  model HeatingUNIQUAC "The duties close to the dew point did not solve before"
    extends Heating(redeclare model MS = MSUNIQUAC, redeclare model State = StateUNIQUAC, TDEW = 372.4259220);
    extends Modelica.Icons.Example;
  end HeatingUNIQUAC;

  partial model Butanol "Water and 1-butanol, strongly non-ideal: dew point of a vapour"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Water wat;
    parameter data.Onebutanol but;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {wat, but};
    replaceable model MS = MSNRTL;
    parameter Real PD "Dew point at 360 K, Pa";
    MS S(Nc = Nc, C = C, IsFeed = true, T_feed = 360, P_feed = 5e4, F_feed = 10, z_feed = {0.75, 0.25});
  equation
    assert(abs(S.Pdew / PD - 1) < 1e-6, "Dew point " + String(S.Pdew, significantDigits = 9) + " Pa, expected " + String(PD, significantDigits = 9));
    assert(S.xvap > 1 - 1e-9, "Vapour fraction " + String(S.xvap) + ", expected 1");
  end Butanol;

  model ButanolNRTL
    extends Butanol(PD = 77327.1058);
    extends Modelica.Icons.Example;
  end ButanolNRTL;

  model ButanolUNIQUAC
    extends Butanol(redeclare model MS = MSUNIQUAC, PD = 77999.2491);
    extends Modelica.Icons.Example;
  end ButanolUNIQUAC;

  model ParametersNRTL "NRTL parameters of pairs that nrtl.ipd lists twice: the same set as in DWSIM, in both orders of the components"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Benzene ben;
    parameter data.Chloroform chl;
    parameter data.Methanol meth;
    parameter data.GeneralProperties EB[2] = {eth, ben}, BE[2] = {ben, eth}, CM[2] = {chl, meth};
    parameter Real AEB[2, 2, 2] = Simulator.Files.ThermodynamicFunctions.BIPNRTL(2, {eth.CAS, ben.CAS});
    parameter Real ABE[2, 2, 2] = Simulator.Files.ThermodynamicFunctions.BIPNRTL(2, {ben.CAS, eth.CAS});
    parameter Real ACM[2, 2, 2] = Simulator.Files.ThermodynamicFunctions.BIPNRTL(2, {chl.CAS, meth.CAS});
    parameter Real AEC[2, 2, 2] = Simulator.Files.ThermodynamicFunctions.BIPNRTL(2, {eth.CAS, "0-00-0"}) "Pair that is not in the table";
    MSNRTL S1(Nc = 2, C = EB, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0, F_feed = 10, z_feed = {0.446, 0.554});
    MSNRTL S2(Nc = 2, C = BE, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0, F_feed = 10, z_feed = {0.554, 0.446});
    MSNRTL S3(Nc = 2, C = CM, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0, F_feed = 10, z_feed = {0.65, 0.35});
  equation
    assert(max(abs({AEB[1, 2, 1] - 516.1410, AEB[2, 1, 1] - 1065.9086, AEB[1, 2, 2] - 0.4774, AEB[2, 1, 2] - 0.4774, AEB[1, 1, 1], AEB[2, 2, 2]})) < 1e-6, "Ethanol/benzene: not the first set of nrtl.ipd");
    assert(max(abs({ABE[2, 1, 1] - 516.1410, ABE[1, 2, 1] - 1065.9086, ABE[1, 2, 2] - 0.4774, ABE[2, 1, 2] - 0.4774})) < 1e-6, "Benzene/ethanol: not the first set of nrtl.ipd");
    assert(max(abs({ACM[2, 1, 1] + 105.4657, ACM[1, 2, 1] - 1335.3416, ACM[1, 2, 2] - 0.2873, ACM[2, 1, 2] - 0.2873})) < 1e-6, "Chloroform/methanol: not the second set of nrtl.ipd");
    assert(max(abs(AEC)) < 1e-12, "A pair that is not in the table must get zeros");
//Boiling points from DWSIM with its own parameters, without the Poynting correction (the vapour pressures differ slightly)
    assert(abs(S1.T - 341.1195) < 0.01 and abs(S2.T - 341.1195) < 0.01, "Ethanol/benzene boils at " + String(S1.T) + " and " + String(S2.T) + " K, expected 341.1195 K as in DWSIM");
    assert(abs(S3.T - 326.4486) < 0.01, "Chloroform/methanol boils at " + String(S3.T) + " K, expected 326.4486 K as in DWSIM");
  end ParametersNRTL;

  model MSNRTLPoynting
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.NRTL(Poynting = true);
  end MSNRTLPoynting;

  model MSUNIQUACPoynting
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC(Poynting = true);
  end MSUNIQUACPoynting;

  model MSWilson
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.Wilson;
  end MSWilson;

  model MSWilsonPoynting
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.Wilson(Poynting = true);
  end MSWilsonPoynting;

  partial model PoyntingFeeds "Bubble and dew pressure at 420 K with the Poynting correction, against values calculated outside the library"
    extends Alcohols;
    parameter Real PB, PD "Bubble and dew point pressure, Pa";
    MS B(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 420, xvap_feed = 0, F_feed = 10, z_feed = z), D(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 420, xvap_feed = 1, F_feed = 10, z_feed = z);
    MS H(Nc = Nc, C = C, IsFeed = true, T_feed = 420, P_feed = 0.5 * (PB + PD), F_feed = 10, z_feed = z) "Between the two";
    Real f[Nc] = {exp((P - H.Pvap_c[i]) / (Simulator.Files.ThermodynamicFunctions.LiquidDensity(C[i].LiqDen, C[i].Tc, 420) * 8.314462618 * 420)) for i in 1:Nc} "Poynting factors of H";
    parameter Real P = 0.5 * (PB + PD);
  equation
    assert(abs(B.P / PB - 1) < 1e-6 and abs(D.P / PD - 1) < 1e-6, "Bubble and dew pressure " + String(B.P, significantDigits = 9) + " and " + String(D.P, significantDigits = 9) + " Pa, expected " + String(PB, significantDigits = 9) + " and " + String(PD, significantDigits = 9));
    assert(max(abs({H.x_pc[3, i] * P / (H.x_pc[2, i] * H.gma_c[i] * H.Pvap_c[i] * f[i]) - 1 for i in 1:Nc})) < 1e-6, "The phases are not in equilibrium with the Poynting correction");
  end PoyntingFeeds;

  model PoyntingNRTL "Without the correction: 946529 and 826888 Pa"
    extends PoyntingFeeds(redeclare model MS = MSNRTLPoynting, PB = 945815.16, PD = 827025.63);
    extends Modelica.Icons.Example;
  end PoyntingNRTL;

  model PoyntingUNIQUAC "Without the correction: 971458 and 848119 Pa"
    extends PoyntingFeeds(redeclare model MS = MSUNIQUACPoynting, PB = 971075.54, PD = 848498.02);
    extends Modelica.Icons.Example;
  end PoyntingUNIQUAC;

  model PoyntingWilson "Without the correction: 931222 and 822864 Pa"
    extends PoyntingFeeds(redeclare model MS = MSWilsonPoynting, PB = 930305.49, PD = 822871.95);
    extends Modelica.Icons.Example;
  end PoyntingWilson;

  model DewPointWilson "Dew point of a water-rich mixture near room temperature with Wilson, which sometimes failed when it was an equation"
    extends Alcohols(z = {0.021, 0.372, 0.607}, redeclare model MS = MSWilson);
    extends Modelica.Icons.Example;
    MS S(Nc = Nc, C = C, IsFeed = true, T_feed = 298.15, P_feed = 101325, F_feed = 10, z_feed = z), D(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 298.15, xvap_feed = 1, F_feed = 10, z_feed = z);
  equation
    assert(abs(S.Pdew / 5045.8102 - 1) < 1e-6 and abs(D.P / 5045.8102 - 1) < 1e-6, "Dew point " + String(S.Pdew, significantDigits = 9) + " and " + String(D.P, significantDigits = 9) + " Pa, expected 5045.8102");
    assert(abs(S.Pbubl / 7670.0369 - 1) < 1e-6, "Bubble point " + String(S.Pbubl, significantDigits = 9) + " Pa, expected 7670.0369");
  end DewPointWilson;

  model MissingParameters "Pairs without parameters give a warning, once for an array of components, and the simulation goes on"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import Simulator.Files.OtherFunctions.FirstOfArray;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter data.Ethane c2;
    parameter data.GeneralProperties C[3] = {eth, wat, c2};
    MSNRTL S(Nc = 3, C = C, IsFeed = true, T_feed = 350, P_feed = 101325, F_feed = 10, z_feed = {0.3, 0.3, 0.4});
    MSNRTL S2(Nc = 2, C = {eth, wat}, IsFeed = true, T_feed = 350, P_feed = 101325, F_feed = 10, z_feed = {0.5, 0.5});
  equation
    assert(S.NoParameters == "Ethanol/Ethane, Water/Ethane", "Pairs without parameters: \"" + S.NoParameters + "\", expected \"Ethanol/Ethane, Water/Ethane\"");
    assert(S2.NoParameters == "", "Ethanol/water has parameters, reported as missing: " + S2.NoParameters);
    assert(FirstOfArray("A.S1") and FirstOfArray("A.B.tray[1]") and FirstOfArray("A.x[1,1].b") and not FirstOfArray("A.B.tray[13]") and not FirstOfArray("A.x[1,2].b") and not FirstOfArray("A.x[2].y[1]"), "FirstOfArray gives a wrong result");
  end MissingParameters;

  model NoUniquacData "Deliberate mistake: a component without UNIQUAC R and Q"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Air air;
    parameter data.GeneralProperties C[2] = {eth, air};
    MSUNIQUAC S(Nc = 2, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 10, z_feed = {0.5, 0.5});
  end NoUniquacData;
end ActivityChecks;
