package LKPChecks "Lee-Kesler-Plocker material streams against an independent Python implementation (methane/ethane/propane/n-butane and hydrogen/propane/n-hexane, k_ij from BIPLKP)"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Material stream with Lee-Kesler-Plocker"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker;
  end MS;
  partial model Case
    import data = Simulator.Files.ChemsepDatabase;
    import TF = Simulator.Files.ThermodynamicFunctions;
    parameter Integer Nc;
    parameter data.GeneralProperties C[Nc];
    parameter Real z[Nc] "Feed mole fractions";
    parameter Real Tset, Pset;
    parameter Real Pbref, Pdref, xvref, xref[Nc], yref[Nc], HdLref, SdLref, HdVref, SdVref;
    MS S1(Nc = Nc, C = C);
    Real HdepL "Liquid enthalpy minus ideal-gas enthalpy (kJ/kmol)";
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
    Real err[7] "Relative or absolute errors against the reference";
  equation
    S1.T = Tset; S1.P = Pset; S1.x_pc[1, :] = z; S1.F_p[1] = 100;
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
    assert(max(err) < 1e-8, "Lee-Kesler-Plocker stream differs from the reference: errors " + String(err[1]) + " " + String(err[2]) + " " + String(err[3]) + " " + String(err[4]) + " " + String(err[5]) + " " + String(err[6]) + " " + String(err[7]));
  end Case;
  partial model Light "Methane/ethane/propane/n-butane 10/20/30/40"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    extends Case(Nc = 4, C = {c1, c2, c3, c4}, z = {0.1, 0.2, 0.3, 0.4});
  end Light;
  model Liquid "T = 280.0 K, P = 40 bar, vapour fraction 0.0000"
    extends Modelica.Icons.Example;
    extends Light(Tset = 280.0, Pset = 4000000.0, Pbref = 2290433.166717993, Pdref = 287520.59402177396, xvref = 0.0, xref = {0.1, 0.2, 0.3, 0.4}, yref = {0.0, 0.0, 0.0, 0.0}, HdLref = -16578.51742886612, SdLref = -43.80662708842149, HdVref = 0.0, SdVref = 0.0);
  end Liquid;
  model TwoPhase "T = 280.0 K, P = 15 bar, vapour fraction 0.1121"
    extends Modelica.Icons.Example;
    extends Light(Tset = 280.0, Pset = 1500000.0, Pbref = 2290433.166717993, Pdref = 287520.59402177396, xvref = 0.11212541792249804, xref = {0.0514004426684655, 0.18595651139289512, 0.31944925600579327, 0.44319378993284614}, yref = {0.48483969517699915, 0.31120454941413883, 0.1459894253433405, 0.05796633006552158}, HdLref = -17601.061747898715, SdLref = -52.897380771698366, HdVref = -787.5292737758116, SdVref = -1.9675825534617357);
  end TwoPhase;
  model Vapour "T = 280.0 K, P = 2 bar, vapour fraction 1.0000"
    extends Modelica.Icons.Example;
    extends Light(Tset = 280.0, Pset = 200000.0, Pbref = 2290433.166717993, Pdref = 287520.59402177396, xvref = 1.0, xref = {0.0, 0.0, 0.0, 0.0}, yref = {0.1, 0.2, 0.3, 0.4}, HdLref = 0.0, SdLref = 0.0, HdVref = -296.5597443894276, SdVref = -0.7351207136162798);
  end Vapour;
  model TwoPhaseHot "T = 340.0 K, P = 25 bar, vapour fraction 0.4713"
    extends Modelica.Icons.Example;
    extends Light(Tset = 340.0, Pset = 2500000.0, Pbref = 4467773.5278967405, Pdref = 1617604.9153967944, xvref = 0.47134751166553657, xref = {0.028001851693959506, 0.1267617116274445, 0.30269850302972356, 0.5425379336488725}, yref = {0.1807514611098031, 0.2821423735805824, 0.2969734212950429, 0.24013274401457158}, HdLref = -16057.115057232582, SdLref = -41.927875360597206, HdVref = -2128.434356009061, SdVref = -4.5567683128220935);
  end TwoPhaseHot;
  partial model HydrogenSystem "Hydrogen/propane/n-hexane 15/25/60 (effective hydrogen constants)"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Hydrogen c1;
    parameter data.Propane c2;
    parameter data.Nhexane c3;
    extends Case(Nc = 3, C = {c1, c2, c3}, z = {0.15, 0.25, 0.6});
  end HydrogenSystem;
  model Hydrogen "T = 350.0 K, P = 30 bar, vapour fraction 0.1807"
    extends Modelica.Icons.Example;
    extends HydrogenSystem(Tset = 350.0, Pset = 3000000.0, Pbref = 19401895.15434197, Pdref = 218858.13728920312, xvref = 0.1806832607140769, xref = {0.01845654699952042, 0.2586711179854984, 0.7228723350149812}, yref = {0.7464899712393075, 0.21068040788192066, 0.04282962087877183}, HdLref = -24291.02973187184, SdLref = -50.99165661472995, HdVref = -196.60451979385272, SdVref = -0.5001491362853477);
  end Hydrogen;
  model PHInversion "Two streams: the second has the first one's enthalpy at the same pressure, so it must come back at 340 K"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C, Tguess = 338, Pg = 2500000, zguess = {0.1, 0.2, 0.3, 0.4});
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
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C, Tguess = 275, Pg = 1500000, zguess = {0.1, 0.2, 0.3, 0.4});
  equation
    connect(S1.Out, B1.In); connect(B1.Out, S2.In);
    S1.T = 280; S1.P = 4000000; S1.x_pc[1, :] = {0.1, 0.2, 0.3, 0.4}; S1.F_p[1] = 100;
    B1.Pdel = 2500000;
    assert(S1.xvap < 1e-12 and S2.xvap > 0.01 and S2.T < 280, "Throttling should give a colder two-phase stream");
  end ValveExpansion;
end LKPChecks;
