package ActivityChecks "NRTL and UNIQUAC packages: bubble and dew points, vapour feeds and heating through the dew point"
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
    extends Feeds(TB = 348.4601211, TH = 350.1938669, TD = 354.0396014, PB = 107508.81, PD = 86398.113, GB = {0.9922139, 1.2331268, 1.4802247});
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
    extends Heating(TDEW = 372.5936879);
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

  model NoUniquacData "Deliberate mistake: a component without UNIQUAC R and Q"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Air air;
    parameter data.GeneralProperties C[2] = {eth, air};
    MSUNIQUAC S(Nc = 2, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 10, z_feed = {0.5, 0.5});
  end NoUniquacData;
end ActivityChecks;
