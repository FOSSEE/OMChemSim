package Cavett_Problem "Cavett's problem: four flash drums with three recycle loops"

  model MS "Extension of Material Stream with Peng-Robinson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end MS;

  model Separator "Extension of Flash with Peng-Robinson and an energy connector for the heat duty"
    extends Simulator.UnitOperations.Flash;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
    Real Q(unit = "W") "Heat duty, positive when heat is added";
    Simulator.Files.Interfaces.enConn En annotation(
      Placement(transformation(origin = {0, -130}, extent = {{-10, -10}, {10, 10}}), iconTransformation(origin = {0, -130}, extent = {{-10, -10}, {10, 10}})));
  equation
    Q = F_p[1] * (H_p[1] - In.H);
    En.Q = Q;
  end Separator;

  model Compressor "Extension of Adiabatic Compressor with Peng-Robinson"
    extends Simulator.UnitOperations.AdiabaticCompressor;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end Compressor;

  model Flowsheet "Cavett's problem: four flash drums with three recycle loops"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    //=====================================================================
    //Compounds
    parameter data.Ndecane nC10;
    parameter data.Nnonane nC9;
    parameter data.Noctane nC8;
    parameter data.Nheptane nC7;
    parameter data.Nhexane nC6;
    parameter data.Npentane nC5;
    parameter data.Isopentane iC5;
    parameter data.Nbutane nC4;
    parameter data.Isobutane iC4;
    parameter data.Propane C3;
    parameter data.Hydrogensulfide H2S;
    parameter data.Ethane C2;
    parameter data.Methane C1;
    parameter data.Nitrogen N2;
    parameter data.Carbondioxide CO2;
    parameter Integer Nc = 15;
    parameter data.GeneralProperties C[Nc] = {nC10, nC9, nC8, nC7, nC6, nC5, iC5, nC4, iC4, C3, H2S, C2, C1, N2, CO2};
    //=====================================================================
    //Material streams
    //Start values: only the pressure level is given for each stream and unit; temperature, flow and
    //composition start from those of the feed S2
    MS S2(Nc = Nc, C = C, IsFeed = true, T_feed = 322.03889, P_feed = 1962938.2, F_feed = 5908.212, z_feed = {0.074109, 0.06119, 0.067499, 0.09514, 0.064094, 0.041361, 0.028943, 0.056383, 0.022133, 0.083931, 0.012419, 0.087919, 0.109772, 0.01312, 0.181987}) "Feed" annotation(
    Placement(transformation(origin = {-237, 66}, extent = {{-10, -10}, {10, 10}})));
    MS S4(Nc = Nc, C = C, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Mixed feed to SEP_000" annotation(
    Placement(transformation(origin = {97, 66}, extent = {{-10, -10}, {10, 10}})));
    MS S5(Nc = Nc, C = C, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Vapour of SEP_000" annotation(
    Placement(transformation(origin = {241, 90}, extent = {{-10, -10}, {10, 10}})));
    MS S6(Nc = Nc, C = C, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Liquid of SEP_000" annotation(
    Placement(transformation(origin = {241, 42}, extent = {{-10, -10}, {10, 10}})));
    MS S7(Nc = Nc, C = C, Pg = 5620000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Compressed vapour to SEP_001" annotation(
    Placement(transformation(origin = {1, 185}, extent = {{10, -10}, {-10, 10}})));
    MS S8(Nc = Nc, C = C, Pg = 5620000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Vapour product" annotation(
    Placement(transformation(origin = {241, 249}, extent = {{-10, -10}, {10, 10}})));
    MS S9(Nc = Nc, C = C, Pg = 5620000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Liquid of SEP_001" annotation(
    Placement(transformation(origin = {-239, 114}, extent = {{-10, -10}, {10, 10}})));
    MS S10(Nc = Nc, C = C, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Recycle from SEP_001 to MIST_000" annotation(
    Placement(transformation(origin = {-95, 114}, extent = {{-10, -10}, {10, 10}})));
    MS S11(Nc = Nc, C = C, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Liquid of SEP_000 after VALV_001" annotation(
    Placement(transformation(origin = {97, -30}, extent = {{10, -10}, {-10, 10}})));
    MS S12(Nc = Nc, C = C, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Mixed feed to SEP_002" annotation(
    Placement(transformation(origin = {-95, -54}, extent = {{10, -10}, {-10, 10}})));
    MS S13(Nc = Nc, C = C, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Vapour of SEP_002" annotation(
    Placement(transformation(origin = {-239, 42}, extent = {{-10, -10}, {10, 10}})));
    MS S14(Nc = Nc, C = C, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Liquid of SEP_002" annotation(
    Placement(transformation(origin = {-239, -150}, extent = {{-10, -10}, {10, 10}})));
    MS S15(Nc = Nc, C = C, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Recycle from SEP_002 to MIST_000" annotation(
    Placement(transformation(origin = {-95, 18}, extent = {{-10, -10}, {10, 10}})));
    MS S16(Nc = Nc, C = C, Pg = 190000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Feed to SEP_003" annotation(
    Placement(transformation(origin = {-95, -150}, extent = {{-10, -10}, {10, 10}})));
    MS S17(Nc = Nc, C = C, Pg = 190000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Vapour of SEP_003" annotation(
    Placement(transformation(origin = {97, -142}, extent = {{-10, -10}, {10, 10}})));
    MS S18(Nc = Nc, C = C, Pg = 190000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Liquid product" annotation(
    Placement(transformation(origin = {237, -245}, extent = {{-10, -10}, {10, 10}})));
    MS S19(Nc = Nc, C = C, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) "Recycle from SEP_003 to MIST_001" annotation(
    Placement(transformation(origin = {241, -142}, extent = {{-10, -10}, {10, 10}})));
    //=====================================================================
    //Unit operations
    //The last unit of each recycle loop (VALV_000, COMP_001, COMP_002) is given its outlet pressure, not a
    //pressure change: with pressure changes only, the pressure level of the loops would not be fixed
    Simulator.UnitOperations.Mixer MIST_000(Nc = Nc, C = C, NI = 3, PressureCalc = Simulator.Types.OutletPressure.InletMinimum, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {49, 66}, extent = {{-10, -10}, {10, 10}})));
    Simulator.UnitOperations.Mixer MIST_001(Nc = Nc, C = C, NI = 2, PressureCalc = Simulator.Types.OutletPressure.InletMinimum, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {49, -54}, extent = {{10, -10}, {-10, 10}})));
    Separator SEP_000(Nc = Nc, C = C, BTdef = true, Tdef = 322.03, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {169, 66}, extent = {{-10, -20}, {10, 20}})));
    Separator SEP_001(Nc = Nc, C = C, BTdef = true, Tdef = 310.92, Pg = 5620000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {-167, 185}, extent = {{10, -20}, {-10, 20}})));
    Separator SEP_002(Nc = Nc, C = C, BTdef = true, Tdef = 308.7, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {-171, -54}, extent = {{10, -20}, {-10, 20}})));
    Separator SEP_003(Nc = Nc, C = C, BTdef = true, Tdef = 302.6, Pg = 190000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {-47, -150}, extent = {{-10, -20}, {10, 20}})));
    Compressor COMP_000(Nc = Nc, C = C, Eff = 0.75, Spec = Simulator.Types.PressureChangerSpec.PressureChange, Pdel_spec = 3654222.8, Pg = 5620000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {169, 185}, extent = {{10, -10}, {-10, 10}})));
    Compressor COMP_001(Nc = Nc, C = C, Eff = 0.75, Spec = Simulator.Types.PressureChangerSpec.OutletPressure, Pout_spec = S2.P_feed, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {-167, 42}, extent = {{-10, -10}, {10, 10}})));
    Compressor COMP_002(Nc = Nc, C = C, Eff = 0.75, Spec = Simulator.Types.PressureChangerSpec.OutletPressure, Pout_spec = S2.P_feed - VALV_001.Pdel_spec, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {169, -142}, extent = {{-10, -10}, {10, 10}})));
    Simulator.UnitOperations.Valve VALV_000(Nc = Nc, C = C, Spec = Simulator.Types.ValveSpec.OutletPressure, Pout_spec = S2.P_feed, Pg = 1960000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {-167, 114}, extent = {{-10, -10}, {10, 10}})));
    Simulator.UnitOperations.Valve VALV_001(Nc = Nc, C = C, Spec = Simulator.Types.ValveSpec.PressureDrop, Pdel_spec = 1523741.96, Pg = 440000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {241, -30}, extent = {{10, -10}, {-10, 10}})));
    Simulator.UnitOperations.Valve VALV_002(Nc = Nc, C = C, Spec = Simulator.Types.ValveSpec.PressureDrop, Pdel_spec = 248211.36, Pg = 190000, Tguess = S2.T_feed, Fg = S2.F_feed, zguess = S2.z_feed) annotation(
    Placement(transformation(origin = {-167, -150}, extent = {{-10, -10}, {10, 10}})));
    //=====================================================================
    //Energy streams
    Simulator.Streams.EnergyStream E1 "Power of COMP_000" annotation(
    Placement(transformation(origin = {97, 138}, extent = {{-10, -10}, {10, 10}})));
    Simulator.Streams.EnergyStream E2 "Power of COMP_001" annotation(
    Placement(transformation(origin = {-215, -6}, extent = {{-10, -10}, {10, 10}})));
    Simulator.Streams.EnergyStream E3 "Power of COMP_002" annotation(
    Placement(transformation(origin = {130, -197}, extent = {{-10, -10}, {10, 10}})));
    Simulator.Streams.EnergyStream ESTR_003 "Heat duty of SEP_000" annotation(
    Placement(transformation(origin = {97, 18}, extent = {{-10, -10}, {10, 10}})));
    Simulator.Streams.EnergyStream ESTR_004 "Heat duty of SEP_003" annotation(
    Placement(transformation(origin = {-95, -198}, extent = {{-10, -10}, {10, 10}})));
    Simulator.Streams.EnergyStream ESTR_005 "Heat duty of SEP_001" annotation(
    Placement(transformation(origin = {-215, 146}, extent = {{-10, -10}, {10, 10}})));
    Simulator.Streams.EnergyStream ESTR_006 "Heat duty of SEP_002" annotation(
    Placement(transformation(origin = {-219, -109}, extent = {{-10, -10}, {10, 10}})));
  equation
    //=====================================================================
    //Connections
    connect(S10.Out, MIST_000.In[1]) annotation(
      Line(points = {{-85, 114}, {24, 114}, {24, 66}, {39, 66}}, color = {0, 70, 70}));
    connect(S2.Out, MIST_000.In[2]) annotation(
      Line(points = {{-227, 66}, {39, 66}}, color = {0, 70, 70}));
    connect(S15.Out, MIST_000.In[3]) annotation(
      Line(points = {{-85, 18}, {24, 18}, {24, 66}, {39, 66}}, color = {0, 70, 70}));
    connect(MIST_000.Out, S4.In) annotation(
      Line(points = {{59, 66}, {87, 66}}, color = {0, 70, 70}));
    connect(S4.Out, SEP_000.In) annotation(
      Line(points = {{107, 66}, {159, 66}}, color = {0, 70, 70}));
    connect(SEP_000.Out1, S5.In) annotation(
      Line(points = {{179, 74}, {204, 74}, {204, 90}, {231, 90}}, color = {0, 70, 70}));
    connect(SEP_000.Out2, S6.In) annotation(
      Line(points = {{179, 58}, {204, 58}, {204, 42}, {231, 42}}, color = {0, 70, 70}));
    connect(S5.Out, COMP_000.In) annotation(
      Line(points = {{251, 90}, {269, 90}, {269, 185}, {179, 185}}, color = {0, 70, 70}));
    connect(COMP_000.Out, S7.In) annotation(
      Line(points = {{159, 185}, {11, 185}}, color = {0, 70, 70}));
    connect(S7.Out, SEP_001.In) annotation(
      Line(points = {{-9, 185}, {-157, 185}}, color = {0, 70, 70}));
    connect(SEP_001.Out1, S8.In) annotation(
      Line(points = {{-177, 193}, {-196, 193}, {-196, 249}, {231, 249}}, color = {0, 70, 70}));
    connect(SEP_001.Out2, S9.In) annotation(
      Line(points = {{-177, 177}, {-261, 177}, {-261, 114}, {-249, 114}}, color = {0, 70, 70}));
    connect(S9.Out, VALV_000.In) annotation(
      Line(points = {{-229, 114}, {-177, 114}}, color = {0, 70, 70}));
    connect(VALV_000.Out, S10.In) annotation(
      Line(points = {{-157, 114}, {-105, 114}}, color = {0, 70, 70}));
    connect(S6.Out, VALV_001.In) annotation(
      Line(points = {{251, 42}, {269, 42}, {269, -30}, {251, -30}}, color = {0, 70, 70}));
    connect(VALV_001.Out, S11.In) annotation(
      Line(points = {{231, -30}, {107, -30}}, color = {0, 70, 70}));
    connect(S11.Out, MIST_001.In[1]) annotation(
      Line(points = {{87, -30}, {72, -30}, {72, -54}, {59, -54}}, color = {0, 70, 70}));
    connect(S19.Out, MIST_001.In[2]) annotation(
      Line(points = {{251, -142}, {269, -142}, {269, -78}, {72, -78}, {72, -54}, {59, -54}}, color = {0, 70, 70}));
    connect(MIST_001.Out, S12.In) annotation(
      Line(points = {{39, -54}, {-85, -54}}, color = {0, 70, 70}));
    connect(S12.Out, SEP_002.In) annotation(
      Line(points = {{-105, -54}, {-161, -54}}, color = {0, 70, 70}));
    connect(SEP_002.Out1, S13.In) annotation(
      Line(points = {{-181, -46}, {-261, -46}, {-261, 42}, {-249, 42}}, color = {0, 70, 70}));
    connect(SEP_002.Out2, S14.In) annotation(
      Line(points = {{-181, -62}, {-261, -62}, {-261, -150}, {-249, -150}}, color = {0, 70, 70}));
    connect(S13.Out, COMP_001.In) annotation(
      Line(points = {{-229, 42}, {-177, 42}}, color = {0, 70, 70}));
    connect(COMP_001.Out, S15.In) annotation(
      Line(points = {{-157, 42}, {-131, 42}, {-131, 18}, {-105, 18}}, color = {0, 70, 70}));
    connect(S14.Out, VALV_002.In) annotation(
      Line(points = {{-229, -150}, {-177, -150}}, color = {0, 70, 70}));
    connect(VALV_002.Out, S16.In) annotation(
      Line(points = {{-157, -150}, {-105, -150}}, color = {0, 70, 70}));
    connect(S16.Out, SEP_003.In) annotation(
      Line(points = {{-85, -150}, {-57, -150}}, color = {0, 70, 70}));
    connect(SEP_003.Out1, S17.In) annotation(
      Line(points = {{-37, -142}, {87, -142}}, color = {0, 70, 70}));
    connect(SEP_003.Out2, S18.In) annotation(
      Line(points = {{-37, -158}, {-6, -158}, {-6, -245}, {227, -245}}, color = {0, 70, 70}));
    connect(S17.Out, COMP_002.In) annotation(
      Line(points = {{107, -142}, {159, -142}}, color = {0, 70, 70}));
    connect(COMP_002.Out, S19.In) annotation(
      Line(points = {{179, -142}, {231, -142}}, color = {0, 70, 70}));
    connect(E1.Out, COMP_000.En) annotation(
      Line(points = {{107, 138}, {169, 138}, {169, 178}}, color = {255, 0, 0}));
    connect(E2.Out, COMP_001.En) annotation(
      Line(points = {{-205, -6}, {-167, -6}, {-167, 35}}, color = {255, 0, 0}));
    connect(E3.Out, COMP_002.En) annotation(
      Line(points = {{140, -197}, {169, -197}, {169, -149}}, color = {255, 0, 0}));
    connect(ESTR_003.Out, SEP_000.En) annotation(
      Line(points = {{107, 18}, {169, 18}, {169, 53}}, color = {255, 0, 0}));
    connect(ESTR_004.Out, SEP_003.En) annotation(
      Line(points = {{-85, -198}, {-47, -198}, {-47, -163}}, color = {255, 0, 0}));
    connect(ESTR_005.Out, SEP_001.En) annotation(
      Line(points = {{-205, 146}, {-167, 146}, {-167, 172}}, color = {255, 0, 0}));
    connect(ESTR_006.Out, SEP_002.En) annotation(
      Line(points = {{-209, -109}, {-171, -109}, {-171, -67}}, color = {255, 0, 0}));
    annotation(
      Diagram(coordinateSystem(extent = {{-280, -280}, {300, 280}})),
experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 1),
      Documentation(info = "<html>
<p><b>Cavett's problem</b> (R. H. Cavett, 1963) is a standard test for flowsheets with recycles. A feed of 15 compounds, from nitrogen to n-decane, is separated in four flash drums at 56.2, 19.6, 4.39 and 1.91 bar. The vapour of each drum is compressed to the next higher pressure and the liquid is let down through a valve to the next lower one, which gives three recycle loops.</p>
<p><b>Property package:</b> Peng-Robinson<br><b>Feed (S2):</b> 5908.2 mol/s at 322.04 K and 19.63 bar<br><b>Products:</b> vapour S8 and liquid S18<br><b>Compressors:</b> adiabatic, efficiency 0.75</p>
<p>The recycles are closed by direct connections and all equations are solved together: no recycle block is needed. The drum SEP_001 works above the critical temperature of its feed, in the retrograde region.</p>
<p><b>Result, compared with the same flowsheet in DWSIM:</b></p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"4\">
<tr><th></th><th>OMChemSim</th><th>DWSIM</th></tr>
<tr><td>Vapour product S8, mol/s</td><td>2731.2</td><td>2731.9</td></tr>
<tr><td>Liquid product S18, mol/s</td><td>3177.0</td><td>3176.3</td></tr>
<tr><td>Power of COMP_000, COMP_001, COMP_002, kW</td><td>10920, 7277, 921</td><td>10937, 7298, 925</td></tr>
</table>
<p>The small differences come from the interaction parameters of three pairs: hydrogen sulfide with methane and with carbon dioxide, and isopentane with n-pentane.</p>
<p>Building the model takes a few minutes, and solving it less than a minute.</p>
</html>"));
  end Flowsheet;

end Cavett_Problem;
