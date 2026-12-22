package SRKChecks "Soave-Redlich-Kwong material streams against an independent Python implementation (methane/ethane/propane/n-butane, BIPs from BIPSRK)"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Material stream with Soave-Redlich-Kwong"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end MS;
  partial model Case
    import data = Simulator.Files.ChemsepDatabase;
    import TF = Simulator.Files.ThermodynamicFunctions;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    parameter Real Tset, Pset;
    parameter Real Pbref, Pdref, xvref, xref[Nc], yref[Nc], HdLref, SdLref, HdVref, SdVref;
    MS S1(Nc = Nc, C = C);
    Real HdepL "Liquid enthalpy minus ideal-gas enthalpy (J/mol)";
    Real HdepV, SdepL, SdepV;
    Real SigL[Nc], SigV[Nc];
    function Sig "Ideal-gas partial molar entropy at T, P and mole fraction y (the vapour output of SId)"
      input Simulator.Files.ChemsepDatabase.GeneralProperties c;
      input Real T, P, y;
      output Real s;
    protected
      Real d;
    algorithm
      (d, s) := Simulator.Files.ThermodynamicFunctions.SId(c.VapCp, c.HOV, c.Tb, c.Tc, T, P, 0, y, c.VP);
    end Sig;
    Real err[8] "Relative or absolute errors against the reference";
  equation
    S1.T = Tset; S1.P = Pset; S1.x_pc[1, :] = {0.1, 0.2, 0.3, 0.4}; S1.F_p[1] = 100;
    for i in 1:Nc loop
      SigL[i] = Sig(C[i], S1.T, S1.P, S1.x_pc[2, i]);
      SigV[i] = Sig(C[i], S1.T, S1.P, S1.x_pc[3, i]);
    end for;
    HdepL = S1.H_p[2] - sum(S1.x_pc[2, i] * TF.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, S1.T) for i in 1:Nc);
    HdepV = S1.H_p[3] - sum(S1.x_pc[3, i] * TF.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, S1.T) for i in 1:Nc);
    SdepL = S1.S_p[2] - sum(S1.x_pc[2, :] .* SigL);
    SdepV = S1.S_p[3] - sum(S1.x_pc[3, :] .* SigV);
    err[1] = abs(S1.Pbubl / Pbref - 1);
    err[2] = abs(S1.Pdew / Pdref - 1);
    err[3] = abs(S1.xvap - xvref);
    err[4] = max(abs(S1.x_pc[2, :] - xref));
    err[5] = max(abs(S1.x_pc[3, :] - yref));
    err[6] = abs(HdepL - HdLref) / 1e4 + abs(HdepV - HdVref) / 1e4;
    err[7] = abs(SdepL - SdLref) / 10 + abs(SdepV - SdVref) / 10;
    err[8] = 0;
    assert(max(err) < 1e-8, "Soave-Redlich-Kwong stream differs from the reference: errors " + String(err[1]) + " " + String(err[2]) + " " + String(err[3]) + " " + String(err[4]) + " " + String(err[5]) + " " + String(err[6]) + " " + String(err[7]));
  end Case;
  model Liquid "T = 280.0 K, P = 40 bar, vapour fraction 0.0000"
    extends Modelica.Icons.Example;
    extends Case(Tset = 280.0, Pset = 4000000.0, Pbref = 2324427.6714886148, Pdref = 285309.94471775496, xvref = 0.0, xref = {0.1, 0.2, 0.3, 0.4}, yref = {0.0, 0.0, 0.0, 0.0}, HdLref = -16799.735363388587, SdLref = -44.65324011238016, HdVref = 0.0, SdVref = 0.0);
  end Liquid;
  model TwoPhase "T = 280.0 K, P = 15 bar, vapour fraction 0.1140"
    extends Modelica.Icons.Example;
    extends Case(Tset = 280.0, Pset = 1500000.0, Pbref = 2324427.6714886148, Pdref = 285309.94471775496, xvref = 0.1140256286103266, xref = {0.05053635636306623, 0.1858737309612543, 0.3196243653309328, 0.4439655473447467}, yref = {0.48433044493566074, 0.30976052036910834, 0.14751950109907225, 0.058389533596158685}, HdLref = -17853.758742606697, SdLref = -53.7639612294844, HdVref = -793.8762020477301, SdVref = -1.953519575481395);
  end TwoPhase;
  model Vapour "T = 280.0 K, P = 2 bar, vapour fraction 1.0000"
    extends Modelica.Icons.Example;
    extends Case(Tset = 280.0, Pset = 200000.0, Pbref = 2324427.6714886148, Pdref = 285309.94471775496, xvref = 1.0, xref = {0.0, 0.0, 0.0, 0.0}, yref = {0.1, 0.2, 0.3, 0.4}, HdLref = 0.0, SdLref = 0.0, HdVref = -244.16234125682988, SdVref = -0.5668415746444664);
  end Vapour;
  model TwoPhaseHot "T = 340.0 K, P = 25 bar, vapour fraction 0.4814"
    extends Modelica.Icons.Example;
    extends Case(Tset = 340.0, Pset = 2500000.0, Pbref = 4340011.375291427, Pdref = 1643310.3911266986, xvref = 0.48138139336770724, xref = {0.028653837706963496, 0.12836050880232444, 0.30180065235409526, 0.5411850011366168}, yref = {0.17686513809376123, 0.2771811574287517, 0.29806005834920857, 0.24789364612827844}, HdLref = -15880.198537157681, SdLref = -41.55388083472471, HdVref = -2141.186904954215, SdVref = -4.527465664727743);
  end TwoPhaseHot;
  model PHInversion "Two streams: the second has the first one's enthalpy at the same pressure, so it must come back at 340 K"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C, T(start = 320));
  equation
    S1.T = 340; S1.P = 2500000; S1.x_pc[1, :] = {0.1, 0.2, 0.3, 0.4}; S1.F_p[1] = 100;
    S2.H_p[1] = S1.H_p[1]; S2.P = 2500000; S2.x_pc[1, :] = {0.1, 0.2, 0.3, 0.4}; S2.F_p[1] = 100;
    assert(abs(S2.T - 340) < 1e-8, "Enthalpy does not invert to the same temperature: T = " + String(S2.T));
  end PHInversion;

  model ValveExpansion "Liquid at 280 K, 40 bar throttled to 15 bar: isenthalpic flash into the two-phase region (cools)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    Simulator.UnitOperations.Valve B1(Nc = Nc, C = C);
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C, T(start = 270));
  equation
    connect(S1.Out, B1.In); connect(B1.Out, S2.In);
    S1.T = 280; S1.P = 4000000; S1.x_pc[1, :] = {0.1, 0.2, 0.3, 0.4}; S1.F_p[1] = 100;
    B1.Pdel = 2500000;
    assert(S1.xvap < 1e-12 and S2.xvap > 0.01 and S2.T < 280, "Throttling should give a colder two-phase stream");
  end ValveExpansion;
end SRKChecks;
