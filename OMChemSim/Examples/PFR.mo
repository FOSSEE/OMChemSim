within OMChemSim.Examples;

package PFR "Example of Simulating a PFR"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package PFR to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.PFR.PFRSimulation\">PFRSimulation</a>&nbsp;model to create the required number of instances of the material stream model.</div><!--EndFragment--></body></html>"));
  end MS;

  model PFRSimulation "Calculation of reactor volume from given kinetics during production of Ethylene Glycol by reacting Ethylene Oxide and Water in a PFR"
  extends Modelica.Icons.Example;
    //*****Advicable to Select the First Component as the Base Component*****\\
    //========================================================================
    //Header Files and Packages
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    //========================================================================
    //Instantiation of Streams and Blocks
    OMChemSim.Examples.PFR.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.PFR.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {90, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.PFR.PFR B1(C = C, OperatingMode = OMChemSim.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 90.56, ReactingPhase = OMChemSim.Types.ReactionPhase.Mixture, Tdef = 360, RateBasis = OMChemSim.Types.KineticBasis.MolarConcentration) annotation(
      Placement(visible = true, transformation(origin = {3, -1}, extent = {{-33, -33}, {33, 33}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream Energy annotation(
      Placement(visible = true, transformation(origin = {-14, -54}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
  //========================================================================
  //Connections
    connect(Energy.Out, B1.En) annotation(
      Line(points = {{-4, -54}, {2, -54}, {2, 0}, {4, 0}}, color = {255, 0, 0}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{36, 0}, {80, 0}, {80, 0}, {80, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-30, 0}, {-30, 0}, {-30, 0}}, color = {0, 70, 70}));
  //========================================================================
  //Inputs and Specifications
    S1.x_pc[1, :] = {0.2, 0.8, 0};
    B1.X_r[1] = 0.0991;
    S1.P = 100000;
    S1.T = 360;
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the PFR example where all the components are defined, material stream, plug flow reactor &amp; kinetic reaction specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.PFR.PFR\" style=\"font-size: 12px;\">PFR</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Ethylene Oxide):</b>&nbsp;0.2</div><div><b>Mole Fraction (Water):</b>&nbsp;0.8</div><div><b>Mole Fraction (Ethylene Glycol):</b>&nbsp;0</div><div><b>Pressure:</b>&nbsp;100000 Pa</div><div><b>Temperature:</b>&nbsp;360 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Reaction</b></div><div style=\"font-size: 12px;\">Ethylene Oxide + Water ----&gt; Ethylene Glycol</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Compressor Specification: </b>Conversion of Ethylene Oxide: 9.91%</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;<span class=\"Apple-tab-span\" style=\"white-space: pre;\">	</span>&nbsp;Operation Mode: isothermal</span></div></div></body></html>"));
      end PFRSimulation;
  model DiscretisedPFRSimulation "Adiabatic production of ethylene glycol from ethylene oxide and water in a PFR solved along its length (20 cells): the volume is given, the conversion and the temperature profile are calculated"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    OMChemSim.Examples.PFR.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.PFR.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {90, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.PFR.DiscretisedPFR B1(C = C, Nc = Nc, N = 20, Scheme = OMChemSim.Types.AxialScheme.Trapezoidal, OperatingMode = OMChemSim.Types.ReactorMode.Adiabatic, ReactingPhase = OMChemSim.Types.ReactionPhase.Liquid, RateBasis = OMChemSim.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {167}, Ef_r = {30000}) annotation(
      Placement(visible = true, transformation(origin = {3, -1}, extent = {{-33, -33}, {33, 33}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream Energy annotation(
      Placement(visible = true, transformation(origin = {-14, -54}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(Energy.Out, B1.En) annotation(
      Line(points = {{-4, -54}, {2, -54}, {2, 0}, {4, 0}}, color = {255, 0, 0}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{36, 0}, {80, 0}, {80, 0}, {80, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-30, 0}, {-30, 0}, {-30, 0}}, color = {0, 70, 70}));
//Feed: liquid at 300 K and 20 bar (it stays liquid as it heats up)
    S1.x_pc[1, :] = {0.2, 0.8, 0};
    S1.P = 20e5;
    S1.T = 300;
    S1.F_p[1] = 100;
//Reactor volume (rating); specify B1.X instead to calculate the volume for a given conversion
    B1.V = 0.3;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>This is an executable model to simulate the adiabatic production of ethylene glycol from ethylene oxide and water in a <a href=\"modelica://OMChemSim.UnitOperations.PFR.DiscretisedPFR\">discretised PFR</a>, solved along its length with 20 cells and the trapezoidal scheme.</p>
<p>The reaction is first order in ethylene oxide, with k = 167 exp(-30000/(R T)) 1/s (about 1e-3 1/s at 300 K), and strongly exothermic: in the adiabatic reactor the temperature rises along the length and the rate with it. The feed is a liquid at 300 K and 20 bar, 100 mol/s with 20 % ethylene oxide, and the reactor volume is 0.3 m<sup>3</sup>: the conversion is about 0.28 and the outlet leaves at about 365 K.</p>
<p>The temperature profile is <b>B1.T_z</b> (face 1 is the inlet), the conversion along the reactor <b>B1.X_z</b> and the outlet conversion <b>B1.X</b>. Replacing <i>B1.V = 0.3</i> by <i>B1.X = 0.5</i> calculates the volume for that conversion instead.</p></body></html>"));
  end DiscretisedPFRSimulation;
  model DiscretisedPFRBoiling "Adiabatic liquid-phase production of ethylene glycol at 1 atm in a PFR solved along its length: the stream heats up until it boils, and the reaction slows as the liquid holdup falls"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    OMChemSim.Examples.PFR.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.PFR.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {90, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.PFR.DiscretisedPFR B1(C = C, Nc = Nc, N = 20, OperatingMode = OMChemSim.Types.ReactorMode.Adiabatic, ReactingPhase = OMChemSim.Types.ReactionPhase.Liquid, RateBasis = OMChemSim.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {5e5}, Ef_r = {50000}) annotation(
      Placement(visible = true, transformation(origin = {3, -1}, extent = {{-33, -33}, {33, 33}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream Energy annotation(
      Placement(visible = true, transformation(origin = {-14, -54}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(Energy.Out, B1.En) annotation(
      Line(points = {{-4, -54}, {2, -54}, {2, 0}, {4, 0}}, color = {255, 0, 0}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{36, 0}, {80, 0}, {80, 0}, {80, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-30, 0}, {-30, 0}, {-30, 0}}, color = {0, 70, 70}));
//Feed: liquid at 300 K and 1 atm
    S1.x_pc[1, :] = {0.2, 0.8, 0};
    S1.P = 101325;
    S1.T = 300;
    S1.F_p[1] = 100;
//Reactor volume (rating)
    B1.V = 0.3;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>This is an executable model of an adiabatic liquid-phase reactor that boils, in a <a href=\"modelica://OMChemSim.UnitOperations.PFR.DiscretisedPFR\">discretised PFR</a> with 20 cells and phase equilibrium in each of them (Raoult's law).</p>
<p>The feed is a liquid at 300 K and 1 atm, 100 mol/s with 20 % ethylene oxide; the reaction with water to ethylene glycol is first order in ethylene oxide in the liquid, with k = 5e5 exp(-50000/(R T)) 1/s, and strongly exothermic. Along the reactor the liquid heats up until it reaches its bubble point (about 332 K); from there the stream boils, the vapour takes most of the volume, and the reaction, which runs only in the liquid, slows down, so the temperature levels off.</p>
<p>See <b>B1.T_z</b> (temperature), <b>B1.S_z[:].xvap</b> (vapour fraction at the cell outlets), <b>B1.eps_z</b> (liquid share of the volume) and <b>B1.X_z</b> (conversion) along the reactor.</p></body></html>"));
  end DiscretisedPFRBoiling;
  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this <b>Plug Flow&nbsp;Reactor</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Ethylene Oxide, Water, Ethylene Glycol</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethylene Oxide):</b>&nbsp;0.2</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0.8</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethylene Glycol):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;100000 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;360 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a plug flow reactor where Ethylene Oxide reacts with Water to form Ethylene Glycol. The conversion of ethylene oxide is 9.91%. Assume the reactor to be operated isothermally. Pressure drop across the PFR is 90.56 Pa.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of a Plug Flow Reactor. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.PFR.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.PFR.PFRSimulation\">PFRSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; plug flow reactor specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.PFR.DiscretisedPFRSimulation\">DiscretisedPFRSimulation</a>&nbsp;(Executable model): an adiabatic PFR solved along its length, with the volume given.</li><li><a href=\"modelica://OMChemSim.Examples.PFR.DiscretisedPFRBoiling\">DiscretisedPFRBoiling</a>&nbsp;(Executable model): an adiabatic liquid-phase reactor that boils, with phase equilibrium in each cell.</li></ol></div></div></body></html>"));
end PFR;