package SaturationChecks "Bubble and dew points of a pure component, and dew points at very low pressure, with the equations of state against an independent Python implementation"
  extends Modelica.Icons.ExamplesPackage;
  import data = OMChemSim.Files.ChemsepDatabase;
  model MSPR "Material stream with Peng-Robinson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;
  model MSSRK "Material stream with Soave-Redlich-Kwong"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
  end MSSRK;
  model MSLKP "Material stream with Lee-Kesler-Plocker"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker;
  end MSLKP;

  partial model Water "Pure water at 10 bar: liquid at 440 K, vapour at 460 K (steam tables: boils at 453 K), one phase above the critical temperature"
    extends Modelica.Icons.Example;
    replaceable model MS = MSPR;
    parameter data.Water wat;
    parameter data.GeneralProperties C[1] = {wat};
    parameter Real Pref[2] "Saturation pressure at 440 and 460 K";
    MS L(Nc = 1, C = C, IsFeed = true, T_feed = 440, P_feed = 10e5, F_feed = 1, z_feed = {1});
    MS V(Nc = 1, C = C, IsFeed = true, T_feed = 460, P_feed = 10e5, F_feed = 1, z_feed = {1});
    MS S(Nc = 1, C = C, IsFeed = true, T_feed = 700, P_feed = 10e5, F_feed = 1, z_feed = {1});
  equation
    assert(abs(L.Pbubl / Pref[1] - 1) < 1e-7 and abs(L.Pdew / Pref[1] - 1) < 1e-7, "Saturation pressure at 440 K: " + String(L.Pbubl) + " instead of " + String(Pref[1]));
    assert(abs(V.Pbubl / Pref[2] - 1) < 1e-7 and abs(V.Pdew / Pref[2] - 1) < 1e-7, "Saturation pressure at 460 K: " + String(V.Pbubl) + " instead of " + String(Pref[2]));
    assert(L.xvap == 0 and V.xvap == 1 and S.xvap == 1, "Wrong phase");
    assert(V.H_p[1] - L.H_p[1] > 30000, "No heat of vaporisation between the liquid and the vapour");
  end Water;

  model WaterPR
    extends Water(redeclare model MS = MSPR, Pref = {728496.771, 1170801.8});
  end WaterPR;

  model WaterSRK
    extends Water(redeclare model MS = MSSRK, Pref = {726582.323, 1174841.89});
  end WaterSRK;

  model WaterLKP
    extends Water(redeclare model MS = MSLKP, Pref = {832653.468, 1337218.5});
  end WaterLKP;

  model ColdDewPoint "Natural gas with 0.1 % n-decane at 120 K and 1.2 bar, where the dew pressure is below 1e-9 Pa. The stream is in two phases"
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Ndecane c10;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c10};
    parameter Real z[Nc] = {0.93, 0.05, 0.019, 0.001};
    MSPR S1(Nc = Nc, C = C, IsFeed = true, T_feed = 120, P_feed = 1.2e5, F_feed = 100, z_feed = z);
    MSSRK S2(Nc = Nc, C = C, IsFeed = true, T_feed = 120, P_feed = 1.2e5, F_feed = 100, z_feed = z);
    MSLKP S3(Nc = Nc, C = C, IsFeed = true, T_feed = 120, P_feed = 1.2e5, F_feed = 100, z_feed = z);
  equation
    assert(max(abs({S1.Pdew, S2.Pdew, S3.Pdew} ./ {2.649972e-10, 5.239489e-11, 6.322685e-11} .- 1)) < 1e-6, "Wrong dew pressure");
    assert(max(abs({S1.xvap, S2.xvap, S3.xvap} - {0.842382095, 0.833602767, 0.849240821})) < 1e-7, "Wrong vapour fraction");
  end ColdDewPoint;
end SaturationChecks;
