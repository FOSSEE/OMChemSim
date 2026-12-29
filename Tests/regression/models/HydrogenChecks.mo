package HydrogenChecks "Streams with hydrogen, many of which are in two phases at any pressure above the dew point, against an independent Python implementation"
  extends Modelica.Icons.ExamplesPackage;
  import data = Simulator.Files.ChemsepDatabase;
  model MSPR "Material stream with Peng-Robinson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;
  model MSSRK "Material stream with Soave-Redlich-Kwong"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end MSSRK;
  model MSLKP "Material stream with Lee-Kesler-Plocker"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker;
  end MSLKP;

  partial model Base
    extends Modelica.Icons.Example;
    replaceable model MS = MSLKP;
    parameter data.Hydrogen h2;
    parameter data.Methane c1;
    parameter data.Propane c3;
    parameter data.Nhexane c6;
    parameter data.Benzene bz;
    parameter data.Ndecane c10;
    parameter Integer Nc = 6;
    parameter data.GeneralProperties C[Nc] = {h2, c1, c3, c6, bz, c10};
    parameter Real v "Vapour fraction of the separator feed", xh "Hydrogen in its liquid", yb "Benzene in its vapour";
    parameter Real vr "Vapour fraction of the hydrogen-rich gas";
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 50e5, F_feed = 100, z_feed = {0.5, 0.1, 0.1, 0.1, 0.1, 0.1}) "Feed of a high-pressure separator";
    MS S2(Nc = Nc, C = C, IsFeed = true, T_feed = 290, P_feed = 150e5, F_feed = 100, z_feed = {0.94, 0.05, 0, 0.01, 0, 0}) "Hydrogen-rich gas with 1 % hexane at 150 bar";
    MS S3(Nc = Nc, C = C, IsFeed = true, T_feed = 281.35712457951934, P_feed = 3.5e5, F_feed = 100, z_feed = {0.9994738793584976, 0, 0, 0.0005261206415023287, 0, 0}) "Nearly pure hydrogen: a gas";
  equation
    assert(abs(S1.xvap - v) < 1e-6, "Separator feed: vapour fraction " + String(S1.xvap) + " instead of " + String(v));
    assert(abs(S1.x_pc[2, 1] / xh - 1) < 2e-3 and abs(S1.x_pc[3, 5] / yb - 1) < 2e-5, "Separator feed: wrong composition of the phases");
    assert(abs(S2.xvap - vr) < 1e-6, "Hydrogen-rich gas: vapour fraction " + String(S2.xvap) + " instead of " + String(vr));
    assert(S3.xvap == 1, "Nearly pure hydrogen is not a gas");
  end Base;

  model SeparatorPR
    extends Base(redeclare model MS = MSPR, v = 0.618887627, xh = 0.04172432, yb = 0.00397711, vr = 0.992585732);
  end SeparatorPR;

  model SeparatorSRK
    extends Base(redeclare model MS = MSSRK, v = 0.619336177, xh = 0.03850598, yb = 0.00365789, vr = 0.991710263);
  end SeparatorSRK;

  model SeparatorLKP
    extends Base(redeclare model MS = MSLKP, v = 0.638216679, xh = 0.00008138, yb = 0.00242813, vr = 0.992064093);
  end SeparatorLKP;

  model GivenVapourFraction "The separator feed with 65 % vapour at 320 K: the pressure is calculated"
    extends Modelica.Icons.Example;
    parameter data.Hydrogen h2;
    parameter data.Methane c1;
    parameter data.Propane c3;
    parameter data.Nhexane c6;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {h2, c1, c3, c6};
    parameter Real z[Nc] = {0.5, 0.1, 0.1, 0.3};
    MSLKP S1(Nc = Nc, C = C, IsFeed = true, FlashSpec = Simulator.Types.FlashSpec.TVF, T_feed = 320, xvap_feed = 0.65, F_feed = 100, z_feed = z);
    MSLKP S2(Nc = Nc, C = C, Pg = 50e5, Tguess = 320) "The same stream from its temperature and pressure";
  equation
    S2.T = S1.T;
    S2.P = S1.P;
    S2.F_p[1] = 100;
    S2.x_pc[1, :] = z;
    assert(abs(S2.xvap - 0.65) < 1e-6, "Vapour fraction " + String(S2.xvap) + " instead of 0.65");
  end GivenVapourFraction;
end HydrogenChecks;
