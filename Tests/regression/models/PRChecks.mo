package PRChecks "Peng-Robinson material streams against an independent Python implementation (methane/ethane/propane/n-butane, BIPs from BIPPR)"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Material stream with Peng-Robinson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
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
    assert(max(err) < 1e-8, "Peng-Robinson stream differs from the reference: errors " + String(err[1]) + " " + String(err[2]) + " " + String(err[3]) + " " + String(err[4]) + " " + String(err[5]) + " " + String(err[6]) + " " + String(err[7]));
  end Case;
  model Liquid "T = 280.0 K, P = 40 bar, vapour fraction 0.0000"
    extends Modelica.Icons.Example;
    extends Case(Tset = 280.0, Pset = 4000000.0, Pbref = 2313058.8864123463, Pdref = 287563.2004852018, xvref = 0.0, xref = {0.1, 0.2, 0.3, 0.4}, yref = {0.0, 0.0, 0.0, 0.0}, HdLref = -16587.266483116127, SdLref = -43.7522510244501, HdVref = 0.0, SdVref = 0.0);
  end Liquid;
  model TwoPhase "T = 280.0 K, P = 15 bar, vapour fraction 0.1139"
    extends Modelica.Icons.Example;
    extends Case(Tset = 280.0, Pset = 1500000.0, Pbref = 2313058.8864123463, Pdref = 287563.2004852018, xvref = 0.11393468474685789, xref = {0.050944052728192, 0.18585869920593814, 0.3194375992267709, 0.44375964883909896}, yref = {0.48150606622567416, 0.30997630944448207, 0.14883459742834815, 0.059683026901495705}, HdLref = -17604.952603791036, SdLref = -52.84969296684339, HdVref = -822.4186594419077, SdVref = -1.95501060006113);
  end TwoPhase;
  model Vapour "T = 280.0 K, P = 2 bar, vapour fraction 1.0000"
    extends Modelica.Icons.Example;
    extends Case(Tset = 280.0, Pset = 200000.0, Pbref = 2313058.8864123463, Pdref = 287563.2004852018, xvref = 1.0, xref = {0.0, 0.0, 0.0, 0.0}, yref = {0.1, 0.2, 0.3, 0.4}, HdLref = 0.0, SdLref = 0.0, HdVref = -246.62235241711022, SdVref = -0.5577190337284121);
  end Vapour;
  model TwoPhaseHot "T = 340.0 K, P = 25 bar, vapour fraction 0.4853"
    extends Modelica.Icons.Example;
    extends Case(Tset = 340.0, Pset = 2500000.0, Pbref = 4364780.65391982, Pdref = 1639020.0236609264, xvref = 0.4852569153449437, xref = {0.02850250029138844, 0.12783054017600454, 0.3014827344703649, 0.5421842250622423}, yref = {0.17584197644864782, 0.27655476757355535, 0.29842716859695356, 0.24917608738084324}, HdLref = -15812.049574592664, SdLref = -41.15798192387358, HdVref = -2195.1852375702615, SdVref = -4.513605322994872);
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
end PRChecks;
