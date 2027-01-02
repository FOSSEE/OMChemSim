package GraysonStreedChecks "Bubble and dew points and flash with Grayson-Streed against an independent Python implementation, in streams, a flash and a column"
  extends Modelica.Icons.ExamplesPackage;
  import data = OMChemSim.Files.ChemsepDatabase;
  model MSGS "Material stream with Grayson-Streed"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed;
  end MSGS;

  model FlashGS "Flash with Grayson-Streed"
    extends OMChemSim.UnitOperations.Flash;
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed;
  end FlashGS;

  model CondenserGS
    extends OMChemSim.UnitOperations.DistillationColumn.Cond;
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed;
  end CondenserGS;

  model TrayGS
    extends OMChemSim.UnitOperations.DistillationColumn.DistTray;
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed;
  end TrayGS;

  model ReboilerGS
    extends OMChemSim.UnitOperations.DistillationColumn.Reb;
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed;
  end ReboilerGS;

  model ColumnGS "Distillation column with Grayson-Streed"
    extends OMChemSim.UnitOperations.DistillationColumn.DistCol(redeclare CondenserGS condenser(Nc = Nc, C = C), redeclare ReboilerGS reboiler(Nc = Nc, C = C), redeclare TrayGS tray[Nt - 2](each Nc = Nc, each C = C));
  end ColumnGS;

  partial model Refinery "Hydrogen and hydrocarbons"
    extends Modelica.Icons.Example;
    parameter data.Hydrogen h2;
    parameter data.Methane c1;
    parameter data.Propane c3;
    parameter data.Nhexane c6;
    parameter data.Benzene bz;
    parameter data.Ndecane c10;
    parameter Integer Nc = 6;
    parameter data.GeneralProperties C[Nc] = {h2, c1, c3, c6, bz, c10};
  end Refinery;

  model Streams "High-pressure separator (no bubble point), low-pressure separator, hot reactor effluent (gas) and wet natural gas"
    extends Refinery;
    MSGS HP(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 50e5, F_feed = 100, z_feed = {0.45, 0.15, 0.05, 0.1, 0.05, 0.2});
    MSGS LP(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 5e5, F_feed = 100, z_feed = {0.02, 0.05, 0.2, 0.3, 0, 0.43});
    MSGS Hot(Nc = Nc, C = C, IsFeed = true, T_feed = 560, P_feed = 80e5, F_feed = 100, z_feed = {0.5, 0.1, 0, 0.1, 0.1, 0.2});
    MSGS Gas(Nc = Nc, C = C, IsFeed = true, T_feed = 350, P_feed = 45e5, F_feed = 100, z_feed = {0, 0.62, 0.377, 0, 0, 0.003});
  equation
    assert(abs(HP.xvap - 0.5893617066) < 1e-7 and abs(HP.Pdew / 5198.632486 - 1) < 1e-7 and HP.Pbubl > 1e11, "Wrong high-pressure separator");
    assert(abs(LP.xvap - 0.1277348451) < 1e-7 and abs(LP.Pdew / 2419.012316 - 1) < 1e-7 and abs(LP.Pbubl / 3815139.404 - 1) < 1e-7, "Wrong low-pressure separator");
    assert(Hot.xvap == 1 and abs(Hot.Pdew / 17860438.82 - 1) < 1e-7, "Wrong hot effluent");
    assert(abs(Gas.xvap - 0.9979454106) < 1e-7 and abs(Gas.Pdew / 1868166.868 - 1) < 1e-7 and abs(Gas.Pbubl / 7953609.171 - 1) < 1e-7 and Gas.retrograde, "Wrong natural gas: its upper limit is a second dew point");
  end Streams;

  model GivenVapourFraction "30 % vapour at 5 bar and at 320 K, and the dew point at 5 bar"
    extends Refinery;
    parameter Real z[Nc] = {0.02, 0.05, 0.2, 0.3, 0, 0.43};
    MSGS S1(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 5e5, xvap_feed = 0.3, F_feed = 100, z_feed = z);
    MSGS S2(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.TVF, T_feed = 320, xvap_feed = 0.3, F_feed = 100, z_feed = z);
    MSGS S3(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 5e5, xvap_feed = 1, F_feed = 100, z_feed = z);
  equation
    assert(abs(S1.T - 389.11777) < 1e-4, "Temperature " + String(S1.T) + " instead of 389.1178");
    assert(abs(S2.P / 96367.819 - 1) < 1e-6, "Pressure " + String(S2.P) + " instead of 96367.8");
    assert(abs(S3.T - 481.26046) < 1e-4, "Dew temperature " + String(S3.T) + " instead of 481.2605");
  end GivenVapourFraction;

  model PureComponent "Propane at 340 K: boils at 25.6 bar (25.0 bar in reality)"
    extends Modelica.Icons.Example;
    parameter data.Propane c3;
    MSGS L(Nc = 1, C = {c3}, IsFeed = true, T_feed = 340, P_feed = 30e5, F_feed = 1, z_feed = {1});
    MSGS V(Nc = 1, C = {c3}, IsFeed = true, T_feed = 340, P_feed = 20e5, F_feed = 1, z_feed = {1});
  equation
    assert(abs(L.Pbubl / 2556346.019 - 1) < 1e-7 and abs(L.Pdew / 2556346.019 - 1) < 1e-7, "Wrong vapour pressure");
    assert(L.xvap == 0 and V.xvap == 1, "Wrong phase");
  end PureComponent;

  model Separator "Flash of the high-pressure separator feed: the same split as in the stream"
    extends Refinery;
    MSGS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 50e5, F_feed = 100, z_feed = {0.45, 0.15, 0.05, 0.1, 0.05, 0.2});
    MSGS S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    FlashGS B1(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out1, S3.In);
    connect(B1.Out2, S2.In);
    assert(abs(S3.F_p[1] - 58.93617066) < 1e-4 and abs(S2.F_p[1] - 41.06382934) < 1e-4, "Wrong flows of the phases");
  end Separator;

  model Energies "Enthalpy, entropy and heat capacity of the high-pressure separator feed: Lee-Kesler departures against an independent Python implementation"
    extends Refinery;
    MSGS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 50e5, F_feed = 100, z_feed = {0.45, 0.15, 0.05, 0.1, 0.05, 0.2});
    Real Hig[2] "Ideal gas enthalpy with the composition of the liquid and the vapour", Cpig[2] "Ideal gas heat capacity";
    MSGS A(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 20e5, F_feed = 1, z_feed = {0, 0, 0.2, 0.3, 0, 0.5}) "Subcooled liquid";
    MSGS B(Nc = Nc, C = C, IsFeed = true, T_feed = 400.01, P_feed = 20e5, F_feed = 1, z_feed = {0, 0, 0.2, 0.3, 0, 0.5}) "The same, 0.01 K hotter";
  equation
    for p in 1:2 loop
      Hig[p] = sum(S1.x_pc[p + 1, i] * OMChemSim.Files.ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, S1.T) for i in 1:Nc);
      Cpig[p] = sum(S1.x_pc[p + 1, i] * OMChemSim.Files.ThermodynamicFunctions.VapCpId(C[i].VapCp, S1.T) for i in 1:Nc);
    end for;
    assert(abs(S1.H_p[2] - Hig[1] + 35227.4367) < 0.05 and abs(S1.H_p[3] - Hig[2] + 62.8456) < 0.001, "Wrong enthalpy departure");
    assert(abs(S1.SdepL + 64.208654) < 1e-4 and abs(S1.SdepV + 0.287995) < 1e-5, "Wrong entropy departure");
    assert(abs(S1.Cp_p[2] - Cpig[1] - 60.1646) < 1e-3 and abs(S1.Cp_p[3] - Cpig[2] - 0.657409) < 1e-5, "Wrong heat capacity departure");
    assert(abs((B.H_p[1] - A.H_p[1]) / 0.01 / A.Cp_p[1] - 1) < 1e-3, "The heat capacity is not the temperature derivative of the enthalpy");
  end Energies;

  model RealFluids "Heat to take n-hexane from the liquid at 300 K, 30 bar to the vapour at 480 K, 5 bar, and methane at 100 bar from 250 to 400 K, against reference equations of state (CoolProp)"
    extends Modelica.Icons.Example;
    parameter data.Nhexane c6;
    parameter data.Methane c1;
    MSGS L(Nc = 1, C = {c6}, IsFeed = true, T_feed = 300, P_feed = 30e5, F_feed = 1, z_feed = {1});
    MSGS V(Nc = 1, C = {c6}, IsFeed = true, T_feed = 480, P_feed = 5e5, F_feed = 1, z_feed = {1});
    MSGS G1(Nc = 1, C = {c1}, IsFeed = true, T_feed = 250, P_feed = 100e5, F_feed = 1, z_feed = {1});
    MSGS G2(Nc = 1, C = {c1}, IsFeed = true, T_feed = 400, P_feed = 100e5, F_feed = 1, z_feed = {1});
  equation
    assert(abs((V.H_p[1] - L.H_p[1]) / 62500 - 1) < 0.01, "Hexane: " + String(V.H_p[1] - L.H_p[1]) + " J/mol instead of about 62500");
    assert(abs((G2.H_p[1] - G1.H_p[1]) / 7290 - 1) < 0.02 and abs(G1.Cp_p[1] / 66.9 - 1) < 0.02, "Methane: " + String(G2.H_p[1] - G1.H_p[1]) + " J/mol instead of about 7290");
  end RealFluids;

  model Depropaniser "Propane and butane at 15 bar"
    extends Modelica.Icons.Example;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {prop, but};
    parameter Real Pcol = 15e5;
    MSGS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = Pcol, F_feed = 100, z_feed = {0.5, 0.5});
    MSGS S2(Nc = Nc, C = C, Pg = Pcol), S3(Nc = Nc, C = C, Pg = Pcol);
    ColumnGS B1(Nc = Nc, C = C, Nt = 10, Ni = 1, InT_s = {5}, CondType = OMChemSim.Types.CondenserType.Total, Pg = Pcol);
    OMChemSim.Streams.EnergyStream E1, E2;
  equation
    connect(B1.Cduty, E1.In);
    connect(B1.Dist, S2.In);
    connect(B1.Rduty, E2.In);
    connect(B1.Bot, S3.In);
    connect(S1.Out, B1.In_s[1]);
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 50;
    assert(abs(S2.Pbubl / Pcol - 1) < 1e-6 and abs(S3.Pbubl / Pcol - 1) < 1e-6, "The products are not at their bubble points");
    assert(S2.x_pc[1, 1] > 0.9, "No separation");
  end Depropaniser;
end GraysonStreedChecks;
