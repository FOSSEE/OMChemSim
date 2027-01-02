package WaterChecks "Water with hydrocarbons and gases: PR and SRK against DWSIM and an independent calculation"
  import data = OMChemSim.Files.ChemsepDatabase;
  import Spec = OMChemSim.Types.FlashSpec;

  model MSPR
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;

  model MSSRK
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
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

  model GasSolubilityPR "CO2 and H2S dissolved in water: values calculated outside the library, and measured solubilities (IAPWS G7-04)"
    extends Modelica.Icons.Example;
    import OMChemSim.Files.ThermodynamicFunctions.BIPPR;
    parameter data.Water w;
    parameter data.Carbondioxide c;
    parameter data.Hydrogensulfide h;
    parameter Real k[3, 3] = BIPPR(3, {w.CAS, c.CAS, h.CAS});
    parameter Real T[3] = {298.15, 320, 370}, P[3] = {1e6, 2e6, 2e6};
    parameter Real V[3] = {0.3981818, 0.3969907, 0.4149711}, x[3] = {0.0051176, 0.0090643, 0.0100754}, xm[3] = {0.00561, 0.00662, 0.0113} "x: calculated, xm: measured";
    MSPR S1(Nc = 2, C = {w, c}, IsFeed = true, T_feed = T[1], P_feed = P[1], F_feed = 10, z_feed = {0.6, 0.4});
    MSPR S2(Nc = 2, C = {w, c}, IsFeed = true, T_feed = T[2], P_feed = P[2], F_feed = 10, z_feed = {0.6, 0.4});
    MSPR S3(Nc = 2, C = {w, h}, IsFeed = true, T_feed = T[3], P_feed = P[3], F_feed = 10, z_feed = {0.6, 0.4});
    Real xs[3] = {S1.x_pc[2, 2], S2.x_pc[2, 2], S3.x_pc[2, 2]}, Vs[3] = {S1.xvap, S2.xvap, S3.xvap};
  equation
    assert(k[1, 2] == (-0.12155) and k[2, 1] == (-0.12155) and k[1, 3] == 0.0394 and k[3, 1] == 0.0394, "Interaction parameters of water with CO2 and H2S");
    for i in 1:3 loop
      assert(abs(xs[i] / x[i] - 1) < 1e-4 and abs(Vs[i] - V[i]) < 1e-5, "Gas dissolved in water " + String(xs[i]) + ", expected " + String(x[i]));
      assert(xs[i] / xm[i] > 0.7 and xs[i] / xm[i] < 1.5, "Gas dissolved in water " + String(xs[i]) + ", measured " + String(xm[i]));
    end for;
  end GasSolubilityPR;
end WaterChecks;
