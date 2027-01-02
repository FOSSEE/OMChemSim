package EOSChecks "PR, SRK and LKP against DWSIM, heat capacity departures of the equations of state, and Chao-Seader data"
  import data = OMChemSim.Files.ChemsepDatabase;
  import Spec = OMChemSim.Types.FlashSpec;

  model MSPR
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;

  model MSSRK "With DWSIM's interaction parameters for methane, ethane and propane, which are from another table than BIPSRK"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong(kij_c = [0, -0.0089, 0.018; -0.0089, 0, -0.0022; 0.018, -0.0022, 0]);
  end MSSRK;

  model MSPRLK
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler;
  end MSPRLK;

  model MSLKP
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker;
  end MSLKP;

  model MSGS
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed;
  end MSGS;

  function idealCp "Ideal gas heat capacity of a mixture"
    input Integer Nc;
    input Real VapCp[Nc, 6], x[Nc], T;
    output Real Cp = sum({x[i] * OMChemSim.Files.ThermodynamicFunctions.VapCpId(VapCp[i], T) for i in 1:Nc});
  end idealCp;

  partial model TwoPhase "Two-phase stream: vapour fraction and compositions from DWSIM, heat capacity departures from the numerical derivative of the enthalpy calculated outside the library"
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc];
    parameter Real T = 250, P = 2e6, z[Nc] = {0.3, 0.3, 0.4};
    parameter Real V "Vapour fraction", x[Nc], y[Nc] "From DWSIM";
    parameter Real CL, CV "Heat capacity departures of liquid and vapour, kJ/(kmol.K)";
    replaceable model MS = MSPR;
    MS S(Nc = Nc, C = C, IsFeed = true, T_feed = T, P_feed = P, F_feed = 10, z_feed = z);
    Real dL = S.Cp_p[2] - idealCp(Nc, C.VapCp, {S.x_pc[2, i] for i in 1:Nc}, T);
    Real dV = S.Cp_p[3] - idealCp(Nc, C.VapCp, {S.x_pc[3, i] for i in 1:Nc}, T);
  equation
    assert(abs(S.xvap - V) < 5e-5 and max(abs({S.x_pc[2, i] - x[i] for i in 1:Nc})) < 5e-5 and max(abs({S.x_pc[3, i] - y[i] for i in 1:Nc})) < 5e-5, "The split differs from DWSIM: vapour fraction " + String(S.xvap, significantDigits = 8) + ", expected " + String(V, significantDigits = 8));
    assert(abs(dL / CL - 1) < 1e-4 and abs(dV / CV - 1) < 1e-4, "Heat capacity departures " + String(dL, significantDigits = 8) + " and " + String(dV, significantDigits = 8) + " kJ/(kmol.K), expected " + String(CL, significantDigits = 8) + " and " + String(CV, significantDigits = 8));
  end TwoPhase;

  model TwoPhasePR "DWSIM shows lower heat capacities (departures 36.04 and 7.00): its formula leaves out a part of the second derivative of a(T)"
    extends TwoPhase(C = {c1, c2, c3}, V = 0.3172471, x = {0.1291556, 0.3286773, 0.5421671}, y = {0.6676775, 0.2382829, 0.0940396}, CL = 39.563029, CV = 7.177127);
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
  end TwoPhasePR;

  model TwoPhaseSRK "DWSIM shows lower heat capacities (departures 36.54 and 6.65), also because it uses volume terms of Peng-Robinson"
    extends TwoPhase(redeclare model MS = MSSRK, C = {c1, c2, c3}, V = 0.3212893, x = {0.1247322, 0.3298187, 0.5454492}, y = {0.6702467, 0.2370092, 0.0927442}, CL = 42.695406, CV = 7.276995);
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
  end TwoPhaseSRK;

  model TwoPhasePRLK "Peng-Robinson K-values with Lee-Kesler departures"
    extends TwoPhase(redeclare model MS = MSPRLK, C = {c1, c2, c3}, V = 0.3172471, x = {0.1291556, 0.3286773, 0.5421671}, y = {0.6676775, 0.2382829, 0.0940396}, CL = 38.164397, CV = 8.448993);
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
  end TwoPhasePRLK;

  model TwoPhaseLKP
    extends TwoPhase(redeclare model MS = MSLKP, C = {c1, c2, c3}, V = 0.3112521, x = {0.1309915, 0.3290101, 0.5399984}, y = {0.6739875, 0.2358055, 0.090207}, CL = 38.152108, CV = 8.307474);
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
  end TwoPhaseLKP;

  model HydrogenLKP "The critical constants of hydrogen depend on temperature, which is a part of the heat capacity. DWSIM leaves it out (departures 51.22 and 0.92)"
    extends TwoPhase(redeclare model MS = MSLKP, Nc = 2, C = {c1, c2}, T = 400, P = 5e6, z = {0.6, 0.4}, V = 0.6579907, x = {0.0493286, 0.9506714}, y = {0.8862266, 0.1137734}, CL = 51.142743, CV = 0.907787);
    extends Modelica.Icons.Example;
    parameter data.Hydrogen c1;
    parameter data.Nhexane c2;
  end HydrogenLKP;

  model CarbonTetrachlorideGS "The Chao-Seader acentric factor in ChemSep (1.695) gave a vapour pressure 200 times too low"
    extends Modelica.Icons.Example;
    parameter data.Carbontetrachloride c1;
    MSGS S(Nc = 1, C = {c1}, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 349.79, xvap_feed = 0, F_feed = 10, z_feed = {1});
  equation
    assert(abs(S.P / 101325 - 1) < 0.05, "Vapour pressure of carbon tetrachloride at its boiling point " + String(S.P) + " Pa, expected about 101325 Pa");
    assert(S.NoData == "", "Carbon tetrachloride has Chao-Seader data");
  end CarbonTetrachlorideGS;

  model MissingDataGS "Components without Chao-Seader data give a warning, unless values are entered"
    extends Modelica.Icons.Example;
    parameter data.Nhexane c1;
    parameter data.Methylmercaptan c2;
    parameter data.Cyclobutane c3;
    parameter data.GeneralProperties C[3] = {c1, c2, c3};
    MSGS S(Nc = 3, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 10, z_feed = {0.4, 0.3, 0.3});
    MSGS S2(Nc = 3, C = C, W_c = {c1.ChaoSeadAF, c2.AF, c3.AF}, SP_c = {c1.ChaoSeadSP, 18000, 16000}, V_c = {1000 * c1.ChaoSeadLV, 55, 81}, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 10, z_feed = {0.4, 0.3, 0.3});
  equation
    assert(S.NoData == "Methylmercaptan, Cyclobutane", "Components without Chao-Seader data: \"" + S.NoData + "\", expected \"Methylmercaptan, Cyclobutane\"");
    assert(S2.NoData == "", "All data are given, reported as missing: " + S2.NoData);
  end MissingDataGS;
end EOSChecks;
