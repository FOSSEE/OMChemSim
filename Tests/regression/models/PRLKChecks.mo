package PRLKChecks "Peng-Robinson / Lee-Kesler material streams: Peng-Robinson phase split, Lee-Kesler departures against an independent Python implementation (methane/ethane/propane/n-butane)"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Material stream with Peng-Robinson / Lee-Kesler"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinsonLeeKesler;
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
    assert(max(err) < 1e-8, "Peng-Robinson / Lee-Kesler stream differs from the reference: errors " + String(err[1]) + " " + String(err[2]) + " " + String(err[3]) + " " + String(err[4]) + " " + String(err[5]) + " " + String(err[6]) + " " + String(err[7]));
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
    extends Light(Tset = 280.0, Pset = 4000000.0, Pbref = 2313058.8864123547, Pdref = 287563.20048520126, xvref = 0.0, xref = {0.1, 0.2, 0.3, 0.4}, yref = {0.0, 0.0, 0.0, 0.0}, HdLref = -16639.87628659204, SdLref = -43.88642363595213, HdVref = 0.0, SdVref = 0.0);
  end Liquid;
  model TwoPhase "T = 280.0 K, P = 15 bar, vapour fraction 0.1139"
    extends Modelica.Icons.Example;
    extends Light(Tset = 280.0, Pset = 1500000.0, Pbref = 2313058.8864123547, Pdref = 287563.20048520126, xvref = 0.11393468474685782, xref = {0.050944052728191955, 0.18585869920593814, 0.3194375992267709, 0.443759648839099}, yref = {0.48150606622567466, 0.30997630944448207, 0.14883459742834784, 0.059683026901495406}, HdLref = -17695.704621019944, SdLref = -53.033307631883645, HdVref = -796.721514755055, SdVref = -1.991610024154524);
  end TwoPhase;
  model Vapour "T = 280.0 K, P = 2 bar, vapour fraction 1.0000"
    extends Modelica.Icons.Example;
    extends Light(Tset = 280.0, Pset = 200000.0, Pbref = 2313058.8864123547, Pdref = 287563.20048520126, xvref = 1.0, xref = {0.0, 0.0, 0.0, 0.0}, yref = {0.1, 0.2, 0.3, 0.4}, HdLref = 0.0, SdLref = 0.0, HdVref = -299.09690457141437, SdVref = -0.7414581187583644);
  end Vapour;
  model TwoPhaseHot "T = 340.0 K, P = 25 bar, vapour fraction 0.4853"
    extends Modelica.Icons.Example;
    extends Light(Tset = 340.0, Pset = 2500000.0, Pbref = 4364780.653919812, Pdref = 1639020.0236609234, xvref = 0.48525691534494186, xref = {0.028502500291388528, 0.1278305401760047, 0.30148273447036494, 0.5421842250622418}, yref = {0.1758419764486482, 0.2765547675735557, 0.2984271685969534, 0.2491760873808427}, HdLref = -16136.640324772203, SdLref = -42.05734029657514, HdVref = -2204.0650081594426, SdVref = -4.727559926045663);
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
end PRLKChecks;
