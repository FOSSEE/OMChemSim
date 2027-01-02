within OMChemSim.Examples;

package MaterialStream "Examples of Simulating Material Stream using Different Methods of Flash Specification"
  extends Modelica.Icons.ExamplesPackage;

  model TPflash "Material Stream simulation with temperature and pressure flash specifications"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends Streams.MaterialStream(Nc = 3, C = {meth, eth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw(Nc = 3, C = {meth, eth, wat});
  equation
    P = 101325;
    T = 351;
    x_pc[1, :] = {0.33, 0.33, 0.34};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methane, Ethane, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using TP flash. In other words, Temperature and Pressure conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.34</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;351 K</div></div></div></body></html>"));
      end TPflash;

  model FeedFromDialog "Material Stream simulation with the feed conditions entered in the parameter dialog instead of equations"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) "Molar flow and mole fractions" annotation(
      Placement(visible = true, transformation(origin = {0, 20}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CompositeMS.MS S2(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = OMChemSim.Types.FlowBasis.Mass, Fm_feed = 3190.16, FractionSpec = OMChemSim.Types.FractionBasis.Mass, z_feed = {0.33145, 0.47655, 0.192}) "The same stream in mass flow and mass fractions" annotation(
      Placement(visible = true, transformation(origin = {0, -20}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CompositeMS.MS S3(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = OMChemSim.Types.FlowBasis.ComponentMolar, Fc_feed = {33, 33, 34}) "The same stream in molar flows of the components" annotation(
      Placement(visible = true, transformation(origin = {0, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Executable model with three feed streams whose conditions are entered in the dialog of the stream, tab <b>Feed</b>, instead of the equation section. S1 is the stream of <a href=\"modelica://OMChemSim.Examples.MaterialStream.TPflash\">TPflash</a>; S2 is the same stream given by its mass flow and mass fractions (rounded), and S3 by the molar flow of each component.</p></body></html>"));
  end FeedFromDialog;

  model FeedVapourFraction "Feed streams given by a vapour fraction and the pressure or the temperature"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 101325, xvap_feed = 0, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) "Saturated liquid at 1 atm" annotation(
      Placement(visible = true, transformation(origin = {0, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CompositeMS.MS S2(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 101325, xvap_feed = 0.5, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) "Half vaporised at 1 atm" annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CompositeMS.MS S3(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.TVF, T_feed = 351, xvap_feed = 1, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) "Saturated vapour at 351 K" annotation(
      Placement(visible = true, transformation(origin = {0, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Executable model with three feed streams whose vapour mole fraction <code>xvap_feed</code> is given in the dialog, tab <b>Feed</b>. With <code>FlashSpec = PVF</code> the pressure is given and the temperature is calculated (S1: bubble point, S2: 50 % vapour); with <code>FlashSpec = TVF</code> the temperature is given and the pressure is calculated (S3: dew point).</p></body></html>"));
  end FeedVapourFraction;

  model TVFflash"Material Stream simulation with temperature and vapor fraction flash specifications"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends Streams.MaterialStream(Nc = 3, C = {meth, eth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw(Nc = 3, C = {meth, eth, wat});
  equation
    xvap = 0.036257;
    T = 351;
    x_pc[1, :] = {0.33, 0.33, 0.34};
    F_p[1] = 31.346262;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methane, Ethane, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using TVF flash. In other words, Temperature and Vapor Phase Mole Fraction conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;31.346262 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.34</div><div style=\"font-size: 12px;\"><b>Vapor Phase Mole Fraction:</b> 0.036257</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;351 K</div></div></div></body></html>"));
      end TVFflash;

  model PVFflash "Material Stream simulation with pressure and vapor fraction flash specifications"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends Streams.MaterialStream(Nc = 3, C = {meth, eth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw(Nc = 3, C = {meth, eth, wat});
  equation
    P = 101325;
    xvap = 0.036257;
    x_pc[1, :] = {0.33, 0.33, 0.34};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methane, Ethane, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using PVF flash. In other words, Pressure and Vapor Phase Mole Fraction conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.34</div><div style=\"font-size: 12px;\"><b>Vapor Phase Mole Fraction:</b> 0.036257</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 K</div></div></div></body></html>"));
      end PVFflash;

  model PHflash "Material Stream simulation with pressure and enthalpy flash specifications"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends Streams.MaterialStream(Nc = 3, C = {meth, eth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw(Nc = 3, C = {meth, eth, wat});
  equation
    P = 101325;
    H_p[1] = -34452;
    x_pc[1, :] = {0.33, 0.33, 0.34};
    F_p[1] = 31.346262;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methane, Ethane, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using PH flash. In other words, Pressure and Enthalpy conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;31.346262 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.34</div></div></div><div style=\"font-size: 12px;\"><b>Pressure:</b> 101325 Pa</div><div style=\"font-size: 12px;\"><b>Enthalpy:</b> -34452 kJ/kmol</div></body></html>"));
      end PHflash;

  model PSflash "Material Stream simulation with pressure and entropy flash specifications"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends Streams.MaterialStream(Nc = 3, C = {meth, eth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw(Nc = 3, C = {meth, eth, wat});
  equation
    P = 101325;
    S_p[1] = -84.39;
    x_pc[1, :] = {0.33, 0.33, 0.34};
    F_p[1] = 31.346262;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methane, Ethane, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using PS flash. In other words, Pressure and Entropy conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;31.346262 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.34</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Entropy:</b>&nbsp;-84.39 kJ/[kmol.K]</div></div></div></body></html>"));
      end PSflash;

  model BelBubl "Material Stream below Bubble Point"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends Streams.MaterialStream(Nc = 3, C = {meth, eth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw(Nc = 3, C = {meth, eth, wat});
  equation
    P = 202650;
    T = 320;
    x_pc[1, :] = {0.33, 0.33, 0.34};
    F_p[1] = 31.346262;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methane, Ethane, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using TP flash. In other words, Temperature and Vapor Phase Mole Fraction conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;31.346262 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethane):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.34</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;320 K</div></div></div><div style=\"font-size: 12px;\"><b>Pressure:</b> 202650 Pa</div></body></html>"));
      end BelBubl;

  model UNIQUAC "Material stream simulated with UNIQUAC property package"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends OMChemSim.Streams.MaterialStream(Nc = 2, C = {eth, wat}, Pbubl(start = 101325), Pdew(start = 101325), xvap(start = 0.68),gmadew_c(each start = 2.2), gmabubl_c(each start = 1));
    extends OMChemSim.Files.ThermodynamicPackages.UNIQUAC(Nc = 2, C = {eth, wat});
  equation
    x_pc[1, :] = {0.5, 0.5};
    F_p[1] = 50;
    P = 101325;
    T = 354;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Ethanol, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;UNIQUAC</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using TP flash and UNIQUAC property package. In other words, Temperature and Pressure conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;50 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b> 0.5</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;354 K</div></div></div><div style=\"font-size: 12px;\"><b>Pressure:</b> 101325 Pa</div></body></html>"));
      end UNIQUAC;

  model NRTL "Material stream simulated with NRTL property package"
  
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Onehexene ohex;
    parameter data.Ethanol eth;
    extends OMChemSim.Streams.MaterialStream(Nc = 2, C = {ohex, eth}, x_pc(each start = 0.33));
    extends OMChemSim.Files.ThermodynamicPackages.NRTL(Nc = 2, C = {ohex, eth});
  equation
    x_pc[1, :] = {0.5, 0.5};
    F_p[1] = 100;
    P = 101325;
    T = 330;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Ethanol, 1-Hexane</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;NRTL</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">This material stream is simulated using TP flash and NRTL property package. In other words, Temperature and Pressure conditions are defined along with molar flow rate and mole fraction of the components.</div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (1-Hexane):</b> 0.5</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;330 K</div></div></div><div style=\"font-size: 12px;\"><b>Pressure:</b> 101325 Pa</div></body></html>"));
      end NRTL;

  model UNIFAC "Material stream simulated with UNIFAC property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    extends OMChemSim.Streams.MaterialStream(Nc = 2, C = {eth, wat}, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 101325, xvap_feed = 0.5, F_feed = 50, z_feed = {0.5, 0.5});
    //Groups: CH3, CH2, OH, H2O. Ethanol is CH3-CH2-OH, water is a group of its own
    extends OMChemSim.Files.ThermodynamicPackages.UNIFAC(Nc = 2, C = {eth, wat}, Ng = 4,
      nu_cg = {{1, 1, 1, 0}, {0, 0, 0, 1}},
      R_g = {0.9011, 0.6744, 1.0, 0.92},
      Q_g = {0.848, 0.54, 1.2, 1.4},
      a_gg = {{0, 0, 986.5, 1318}, {0, 0, 986.5, 1318}, {156.4, 156.4, 0, 353.5}, {300, 300, -229.1, 0}});
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Executable standalone model of a stream of 50 mol/s of ethanol and water in equal molar amounts, half vaporised at 101325 Pa, with the UNIFAC property package. It shows how the groups of the components are entered.</p></body></html>"));
  end UNIFAC;

  model Wilson "Material stream simulated with Wilson property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Water wat;
    extends OMChemSim.Streams.MaterialStream(Nc = 2, C = {meth, wat});
    extends OMChemSim.Files.ThermodynamicPackages.Wilson(Nc = 2, C = {meth, wat});
  equation
    P = 101325;
    T = 350;
    x_pc[1, :] = {0.5, 0.5};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simulate a two-phase material stream of methanol and water at 1 atm and 350 K with the Wilson activity coefficient model, when temperature, pressure, composition and flow are known. The equimolar liquid boils at 346.1 K and the vapour condenses at 357.8 K.</span></body></html>"));
  end Wilson;

  model GraysonStreed "Material stream simulated with Grayson-Streed property package"
    //Acentric factors, solubility parameters and liquid volumes default to the ChemSep Chao-Seader data
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethylene eth;
    parameter data.Acetylene acet;
    parameter data.OneOnedichloroethane dich;
    parameter data.Propadiene prop;
  
    //extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed(Nc = 4, C = {eth, acet, dich, prop}, W_c = {0.0949, 0.1841, 0.244612, 0.3125}, SP_c = {0.00297044, 0.00449341, 0.00437069, 0.00419199}, V_c = {61, 42.1382, 84.7207, 60.4292});
    extends OMChemSim.Streams.MaterialStream(Nc = 4, C = {eth, acet, dich, prop});
    extends OMChemSim.Files.ThermodynamicPackages.GraysonStreed(Nc = 4, C = {eth, acet, dich, prop});
    //Equations
  equation
    P = 101325;
    T = 210.246;
    x_pc[1, :] = {0.4, 0.2, 0.3, 0.1};
    F_p[1] = 50;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simualate the Material Stream example where all the components are defined, material stream specifications are declared.&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\" style=\"font-size: 12px;\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model from the Streams package has been instantiated here.</span><div><br></div><div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Ethylene, Acetylene, 1,1-Dichloroethane, Propadiene</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Grayson Streed</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><div>This material stream is simulated using TP flash and Grayson-Streed property package. In other words, Temperature and Pressure conditions are defined along with molar flow rate and mole fraction of the components. Grayson-Streed parameters are also defined here.</div><div><br></div><div><div><b>Material Stream Information</b></div><div><br></div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Ethylene):</b>&nbsp;0.4</div><div><b>Mole Fraction (Acetylene):</b>&nbsp;0.3</div><div><b>Mole Fraction (1,1-Dichloroethane):</b>&nbsp;0.2</div><div><b>Mole Fraction (Propadiene):</b>&nbsp;0.1</div><div><b>Temperature:</b>&nbsp;210.246 K</div></div></div><div><b>Pressure:</b>&nbsp;101325 Pa</div></div></div></body></html>"));
      end GraysonStreed;

  model PengRobinson "Material stream simulated with Peng-Robinson property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    extends OMChemSim.Streams.MaterialStream(Nc = 4, C = {meth, eth, prop, but});
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson(Nc = 4, C = {meth, eth, prop, but});
  equation
    P = 1500000;
    T = 280;
    x_pc[1, :] = {0.1, 0.2, 0.3, 0.4};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simulate a two-phase material stream of light hydrocarbons with the Peng-Robinson equation of state when temperature, pressure, composition and flow are known.</span></body></html>"));
  end PengRobinson;

  model SoaveRedlichKwong "Material stream simulated with Soave-Redlich-Kwong property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    extends OMChemSim.Streams.MaterialStream(Nc = 4, C = {meth, eth, prop, but});
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong(Nc = 4, C = {meth, eth, prop, but});
  equation
    P = 1500000;
    T = 280;
    x_pc[1, :] = {0.1, 0.2, 0.3, 0.4};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simulate a two-phase material stream of light hydrocarbons with the Soave-Redlich-Kwong equation of state when temperature, pressure, composition and flow are known. The stream is the same as in the PengRobinson example, so the two equations can be compared.</span></body></html>"));
  end SoaveRedlichKwong;

  model PengRobinsonLeeKesler "Material stream simulated with Peng-Robinson / Lee-Kesler property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    extends OMChemSim.Streams.MaterialStream(Nc = 4, C = {meth, eth, prop, but});
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler(Nc = 4, C = {meth, eth, prop, but});
  equation
    P = 1500000;
    T = 280;
    x_pc[1, :] = {0.1, 0.2, 0.3, 0.4};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simulate a two-phase material stream of light hydrocarbons with Peng-Robinson phase equilibrium and Lee-Kesler enthalpy and entropy, when temperature, pressure, composition and flow are known. The stream is the same as in the PengRobinson example: the phase split is identical, the enthalpies differ.</span></body></html>"));
  end PengRobinsonLeeKesler;

  model LeeKeslerPlocker "Material stream simulated with Lee-Kesler-Plocker property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Hydrogen hyd;
    parameter data.Propane prop;
    parameter data.Nhexane hex;
    extends OMChemSim.Streams.MaterialStream(Nc = 3, C = {hyd, prop, hex});
    extends OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker(Nc = 3, C = {hyd, prop, hex});
  equation
    P = 3000000;
    T = 350;
    x_pc[1, :] = {0.15, 0.25, 0.6};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simulate a two-phase material stream of hydrogen, propane and n-hexane at 30 bar and 350 K with the Lee-Kesler-Plocker correlation, when temperature, pressure, composition and flow are known. Hydrogen uses its effective (quantum-corrected) critical constants.</span></body></html>"));
  end LeeKeslerPlocker;

  model PengRobinson1978 "Material stream simulated with Peng-Robinson (1978) property package"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Propane prop;
    parameter data.Ndecane dec;
    parameter data.Nhexadecane hex;
    extends OMChemSim.Streams.MaterialStream(Nc = 4, C = {meth, prop, dec, hex});
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson1978(Nc = 4, C = {meth, prop, dec, hex});
  equation
    P = 2000000;
    T = 450;
    x_pc[1, :] = {0.2, 0.2, 0.3, 0.3};
    F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable standalone model to simulate a two-phase material stream of methane, propane, n-decane and n-hexadecane with the Peng-Robinson (1978) equation of state when temperature, pressure, composition and flow are known. n-Hexadecane has an acentric factor above 0.491, so the 1978 alpha function gives different results from the 1976 one.</span></body></html>"));
  end PengRobinson1978;
  annotation(
    Documentation(info = "<html>
<p>This is a package consisting of examples demonstrating different ways in which a material stream can be defined and simulated. Following are the different examples of material stream simulation which are available in this package:
<ol>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.TPflash\" style=\"font-size: 12px;\">TPflash</a>: Created to simulate a material stream with Raoults Law when temperature and pressure conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.FeedFromDialog\" style=\"font-size: 12px;\">FeedFromDialog</a>: Created to simulate material streams with Raoults Law whose temperature, pressure, flow and composition are entered in the parameter dialog</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.TVFflash\" style=\"font-size: 12px;\">TVFflash</a>: Created to simulate a material stream with Raoults Law when temperature and vapor phase mole fraction conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.PVFflash\" style=\"font-size: 12px;\">PVFflash</a>: Created to simulate a material stream with Raoults Law when pressure and vapor phase mole fraction conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.PHflash\" style=\"font-size: 12px;\">PHflash</a>: Created to simulate a material stream with Raoults Law when pressure and enthalpy conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.PSflash\" style=\"font-size: 12px;\">PSflash</a>: Created to simulate a material stream with Raoults Law when pressure and entropy conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.BelBubl\" style=\"font-size: 12px;\">BelBubl</a>: Created to simulate a material stream with Raoults Law when temperature and vapor phase mole fraction conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.UNIQUAC\" style=\"font-size: 12px;\">UNIQUAC</a>: Created to simulate a material stream with UNIQUAC when temperature and pressure conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.NRTL\" style=\"font-size: 12px;\">NRTL</a>: Created to simulate a material stream with NRTL when temperature and pressure conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.UNIFAC\" style=\"font-size: 12px;\">UNIFAC</a>: Created to simulate a half vaporised stream with UNIFAC. It shows how the groups of the components are entered</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.Wilson\" style=\"font-size: 12px;\">Wilson</a>: Created to simulate a material stream with the Wilson activity coefficient model when temperature and pressure conditions are known</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.GraysonStreed\" style=\"font-size: 12px;\">GraysonStreed</a>: Created to simulate a material stream with Grayson-Streed when temperature and pressure conditions are known. Grayson Streed parameters are also defined.</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.PengRobinson\" style=\"font-size: 12px;\">PengRobinson</a>: Created to simulate a material stream with the Peng-Robinson equation of state when temperature and pressure conditions are known.</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.SoaveRedlichKwong\" style=\"font-size: 12px;\">SoaveRedlichKwong</a>: Created to simulate a material stream with the Soave-Redlich-Kwong equation of state when temperature and pressure conditions are known.</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.PengRobinsonLeeKesler\" style=\"font-size: 12px;\">PengRobinsonLeeKesler</a>: Created to simulate a material stream with Peng-Robinson phase equilibrium and Lee-Kesler enthalpy and entropy when temperature and pressure conditions are known.</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.LeeKeslerPlocker\" style=\"font-size: 12px;\">LeeKeslerPlocker</a>: Created to simulate a material stream containing hydrogen with the Lee-Kesler-Plocker correlation when temperature and pressure conditions are known.</li>
<li><a href=\"modelica://OMChemSim.Examples.MaterialStream.PengRobinson1978\" style=\"font-size: 12px;\">PengRobinson1978</a>: Created to simulate a material stream of light and heavy hydrocarbons with the Peng-Robinson (1978) equation of state when temperature and pressure conditions are known.</li>
</ol>
</p>
<p>&nbsp;</p>
<p>
NOTE: Please note that these examples are standalone examples of material stream. This should be followed only when a material stream is to be simulated separately. For examples on how to instantiate a material stream to be incorporated in a flowsheet, refer to the example 
<a href=\"modelica://OMChemSim.Examples.CompositeMS\" style=\"font-size: 12px;\">CompositeMS</a>.
</p>
</html>"));
end MaterialStream;
