package WaterChecks "Water with hydrocarbons and gases: PR and SRK against DWSIM and an independent calculation"
  import data = Simulator.Files.ChemsepDatabase;
  import Spec = Simulator.Types.FlashSpec;

  model MSPR
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;

  model MSSRK
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end MSSRK;

  partial model DewPoint "Nearly pure water condenses first: dew pressure, dew temperature, and the split between water and vapour at a higher pressure"
    parameter data.GeneralProperties C[2];
    parameter Real z[2], T "Feed", Pd "Dew pressure at T, calculated outside the library";
    parameter Real P2, V2, y2 "Pressure above the dew point; vapour fraction and water in the vapour there, from DWSIM";
    replaceable model MS = MSPR;
    MS S1(Nc = 2, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = T, xvap_feed = 1, F_feed = 10, z_feed = z);
    MS S2(Nc = 2, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = Pd, xvap_feed = 1, F_feed = 10, z_feed = z);
    MS S3(Nc = 2, C = C, IsFeed = true, T_feed = T, P_feed = P2, F_feed = 10, z_feed = z);
    MS S4(Nc = 2, C = C, IsFeed = true, T_feed = T, P_feed = 0.98 * Pd, F_feed = 10, z_feed = z);
  equation
    assert(abs(S1.P / Pd - 1) < 1e-6, "Dew pressure " + String(S1.P, significantDigits = 9) + " Pa, expected " + String(Pd, significantDigits = 9));
    assert(abs(S2.T - T) < 1e-4, "Dew temperature " + String(S2.T, significantDigits = 9) + " K, expected " + String(T, significantDigits = 9));
    assert(abs(S3.xvap - V2) < 1e-4 and abs(S3.x_pc[3, 1] - y2) < 1e-4 and S3.x_pc[2, 1] > 0.9999, "The split above the dew point differs from DWSIM: vapour fraction " + String(S3.xvap) + ", expected " + String(V2));
    assert(S4.xvap == 1, "Below the dew pressure the stream must be vapour; vapour fraction " + String(S4.xvap));
  end DewPoint;

  model BenzenePR "The dew point was reported at 0.216 bar, where a benzene liquid would form"
    extends DewPoint(C = {c1, c2}, z = {1 / 3, 2 / 3}, T = 302, Pd = 10193.83765, P2 = 15000, V2 = 0.8620176, y2 = 0.2266208);
    extends Modelica.Icons.Example;
    parameter data.Water c1;
    parameter data.Benzene c2;
  end BenzenePR;

  model BenzeneSRK
    extends DewPoint(redeclare model MS = MSSRK, C = {c1, c2}, z = {1 / 3, 2 / 3}, T = 302, Pd = 9020.351264, P2 = 15000, V2 = 0.8339095, y2 = 0.2005531);
    extends Modelica.Icons.Example;
    parameter data.Water c1;
    parameter data.Benzene c2;
  end BenzeneSRK;

  model PentanePR "No dew point was found, and the stream was vapour at every pressure"
    extends DewPoint(C = {c1, c2}, z = {0.4, 0.6}, T = 430, Pd = 1386972.104, P2 = 16e5, V2 = 0.9105412, y2 = 0.3410512);
    extends Modelica.Icons.Example;
    parameter data.Water c1;
    parameter data.Npentane c2;
  end PentanePR;

  model PentaneSRK
    extends DewPoint(redeclare model MS = MSSRK, C = {c1, c2}, z = {0.4, 0.6}, T = 430, Pd = 1381653.521, P2 = 16e5, V2 = 0.9091428, y2 = 0.3400377);
    extends Modelica.Icons.Example;
    parameter data.Water c1;
    parameter data.Npentane c2;
  end PentaneSRK;
end WaterChecks;
