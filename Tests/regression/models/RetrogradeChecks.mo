package RetrogradeChecks "Two-phase region above the mixture critical temperature (retrograde condensation) and just below it, against an independent Python implementation (methane/ethane/propane/n-butane)"
  extends Modelica.Icons.ExamplesPackage;
  model MSSRK "Material stream with Soave-Redlich-Kwong"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end MSSRK;
  model MSPR "Material stream with Peng-Robinson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;
  model MSLKP "Material stream with Lee-Kesler-Plocker"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker;
  end MSLKP;
  partial model Case
    import data = Simulator.Files.ChemsepDatabase;
    replaceable model MS = MSSRK;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    parameter Real z[Nc], Tset, Pset, Pbref "Bubble or upper dew pressure", Pdref "Lower dew pressure", xvref, xref[Nc], yref[Nc], HdLref, HdVref;
    parameter Boolean retro "true: the upper limit is a dew point";
    MS S1(Nc = Nc, C = C);
    Real err[6] "Relative or absolute errors against the reference";
  equation
    S1.T = Tset; S1.P = Pset; S1.x_pc[1, :] = z; S1.F_p[1] = 100;
    err[1] = abs(S1.Pbubl / Pbref - 1);
    err[2] = abs(S1.Pdew / Pdref - 1);
    err[3] = abs(S1.xvap - xvref);
    err[4] = max(abs(S1.x_pc[2, :] - xref));
    err[5] = max(abs(S1.x_pc[3, :] - yref));
    err[6] = (abs(S1.HdepL - HdLref) + abs(S1.HdepV - HdVref)) / 1e4;
    assert(S1.retrograde == retro, "Wrong kind of upper phase boundary");
    assert(max(err) < 1e-8, "Stream differs from the reference: errors " + String(err[1]) + " " + String(err[2]) + " " + String(err[3]) + " " + String(err[4]) + " " + String(err[5]) + " " + String(err[6]));
  end Case;
  model RetrogradeSRK "Lean gas at 252 K, 40 bar with SRK: two-phase between two dew points"
    extends Modelica.Icons.Example;
    extends Case(redeclare model MS = MSSRK, z = {0.85, 0.08, 0.05, 0.02}, Tset = 252.0, Pset = 4000000.0, Pbref = 8840602.793974273, Pdref = 1795622.7764117836, xvref = 0.9611958576656935, xref = {0.28565534738029347, 0.1535401793552845, 0.2952005145111805, 0.2656039587532416}, yref = {0.8727829843951288, 0.07703113203803942, 0.04010108544512027, 0.010084798121711583}, HdLref = -14863.493810210615, HdVref = -1328.883531687069, retro = true);
  end RetrogradeSRK;
  model RetrogradePR "Lean gas at 252 K, 40 bar with PR: two-phase between two dew points"
    extends Modelica.Icons.Example;
    extends Case(redeclare model MS = MSPR, z = {0.85, 0.08, 0.05, 0.02}, Tset = 252.0, Pset = 4000000.0, Pbref = 8621830.026449256, Pdref = 1890908.1019620358, xvref = 0.9647169790375457, xref = {0.2881649404713934, 0.15158749057552093, 0.291701801565503, 0.26854576738758273}, yref = {0.8705482422446491, 0.07738179902965378, 0.041160133058084476, 0.01090982566761267}, HdLref = -14642.888138432667, HdVref = -1391.8417748403574, retro = true);
  end RetrogradePR;
  model RetrogradeLKP "Lean gas at 252 K, 40 bar with LKP: two-phase between two dew points"
    extends Modelica.Icons.Example;
    extends Case(redeclare model MS = MSLKP, z = {0.85, 0.08, 0.05, 0.02}, Tset = 252.0, Pset = 4000000.0, Pbref = 9503499.081518838, Pdref = 1774250.0519404206, xvref = 0.9559429437551534, xref = {0.29668410061170253, 0.15573258121878117, 0.29572616729887763, 0.2518571508706387}, yref = {0.875500967248901, 0.07650967182495584, 0.03867508605587855, 0.009314274870264672}, HdLref = -14450.4349604936, HdVref = -1265.852548915779, retro = true);
  end RetrogradeLKP;
  model DenseFluid "Lean gas at 252 K, 100 bar (SRK): one dense phase above the upper dew point, reported as vapour"
    extends Modelica.Icons.Example;
    extends Case(redeclare model MS = MSSRK, z = {0.85, 0.08, 0.05, 0.02}, Tset = 252.0, Pset = 10000000.0, Pbref = 8840602.793974273, Pdref = 1795622.7764117836, xvref = 1.0, xref = {0.0, 0.0, 0.0, 0.0}, yref = {0.85, 0.08, 0.05, 0.02}, HdLref = 0.0, HdVref = -4516.890049973884, retro = true);
  end DenseFluid;
  model NearCriticalBubble "Mixture just below its critical temperature (SRK), 50 bar: bubble point that successive substitution misses"
    extends Modelica.Icons.Example;
    extends Case(redeclare model MS = MSSRK, z = {0.1, 0.2, 0.3, 0.4}, Tset = 380.0, Pset = 5000000.0, Pbref = 5677752.672549089, Pdref = 4226418.644535947, xvref = 0.6015656316893097, xref = {0.065277709317719, 0.16841257426508716, 0.300177539253456, 0.4661321771637379}, yref = {0.1229975803561862, 0.2209212683641989, 0.29988241060231036, 0.3561987406773046}, HdLref = -11007.766040730587, HdVref = -5574.291812949645, retro = false);
  end NearCriticalBubble;
  model GasLetdown "Natural gas throttled from 100 bar, 300 K to 20 bar (SRK): cools into the retrograde region, almost all vapour with a little condensate"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    MSSRK S1(Nc = Nc, C = C), S2(Nc = Nc, C = C, Tguess = 260, Pg = 2000000, zguess = {0.85, 0.08, 0.05, 0.02});
    Simulator.UnitOperations.Valve B1(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In); connect(B1.Out, S2.In);
    S1.T = 300; S1.P = 10000000; S1.x_pc[1, :] = {0.85, 0.08, 0.05, 0.02}; S1.F_p[1] = 100;
    B1.Pout = 2000000;
    assert(S2.retrograde and S2.xvap > 0.98 and S2.xvap < 0.9999, "The outlet should be vapour with a little condensate, vapour fraction " + String(S2.xvap));
  end GasLetdown;
end RetrogradeChecks;
