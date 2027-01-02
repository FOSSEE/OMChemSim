within OMChemSim.Examples;

package Valve "Example of Simulating a Valve"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Valve to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">It will be instantiated in the&nbsp;</span><a href=\"modelica://OMChemSim.Examples.Valve.ValveSimulation\" style=\"font-size: 12px;\">ValveSimulation</a><span style=\"font-size: 12px;\">&nbsp;model to create the required number of instances of the material stream model.</span></div></body></html>"));
  end MS;

  model ValveSimulation "Reducing the pressure of a two component liquid stream by specifying the pressure drop"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.UnitOperations.Valve B1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {0, 4}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
    OMChemSim.Examples.Valve.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-74, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Valve.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {71, 3}, extent = {{-11, -11}, {11, 11}}, rotation = 0)));
  equation
  connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 4}, {35, 4}, {35, 3}, {60, 3}}, color = {0, 70, 70}));
  connect(S1.Out, B1.In) annotation(
      Line(points = {{-64, 4}, {-14, 4}}, color = {0, 70, 70}));
  S1.x_pc[1, :] = {0.33, 0.33, 0.34};
  S1.P = 202650;
  B1.Pdel = 101325;
  S1.T = 372;
  S1.F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Valve example where all the components are defined, material stream &amp; valve specifications are declared, model instances are connected.&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.Valve\" style=\"font-size: 12px;\">Valve</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><b>Material Stream Information</b></div><div><br></div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Methanol):</b>&nbsp;0.33</div><div><b>Mole Fraction (Ethanol):</b>&nbsp;0.33</div><div><b>Mole Fraction (Water):</b>&nbsp;0.34</div><div><b>Pressure:</b>&nbsp;202650 Pa</div><div><b>Temperature:</b>&nbsp;372 K</div><div><br></div><b>Valve Specification:</b>&nbsp;Pressure Drop: 101325 Pa</div><div style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;</div></body></html>"));
      end ValveSimulation;

  model ValveFromDialog "Reducing the pressure of a hot liquid to 1 atm, with all the values entered in the dialogs"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.Examples.Valve.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 365, P_feed = 202650, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Valve.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.Valve B1(Nc = Nc, C = C, Spec = OMChemSim.Types.ValveSpec.OutletPressure, Pout_spec = 101325) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>The feed is given in the tab <b>Feed</b> of S1 and the outlet pressure of the <a href=\"modelica://OMChemSim.UnitOperations.Valve\">Valve</a> in its group <b>Outlet Specification</b>, so the model has no equations besides the connections.</p>
<p><b>Component system:</b> methanol, ethanol, water (Raoult's law)<br><b>Feed:</b> 100 mol/s at 365 K and 202650 Pa (liquid), mole fractions 0.33, 0.33, 0.34<br><b>Valve:</b> <code>Spec = OutletPressure</code>, <code>Pout_spec = 101325</code> Pa</p>
<p><b>Result:</b> 4.5 % of the liquid evaporates and the stream cools to 351.1 K.</p>
<p>To give the pressure drop instead, choose <code>PressureDrop</code> in <code>Spec</code>.</p></body></html>"));
  end ValveFromDialog;

  model MSSRK "Extension of MaterialStream with Soave-Redlich-Kwong"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong\">SoaveRedlichKwong</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Valve.LPGLetdown\">LPGLetdown</a>.</span></body></html>"));
  end MSSRK;

  model LPGLetdown "Pressure letdown of liquefied petroleum gas: the liquid flashes and cools (Soave-Redlich-Kwong)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Propane prop;
    parameter data.Isobutane ibut;
    parameter data.Nbutane nbut;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {prop, ibut, nbut};
    OMChemSim.Examples.Valve.MSSRK S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-74, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Valve.MSSRK S2(Nc = Nc, C = C, Tguess = 270, Pg = 300000, zguess = {0.6, 0.15, 0.25}) annotation(
      Placement(visible = true, transformation(origin = {71, 3}, extent = {{-11, -11}, {11, 11}}, rotation = 0)));
    OMChemSim.UnitOperations.Valve B1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {0, 4}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-64, 4}, {-14, 4}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 4}, {60, 4}, {60, 3}}, color = {0, 70, 70}));
    S1.P = 2000000;
    S1.T = 300;
    S1.x_pc[1, :] = {0.6, 0.15, 0.25};
    S1.F_p[1] = 100;
    B1.Pout = 300000;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>LPG letdown</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Propane, Isobutane, n-Butane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Soave-Redlich-Kwong</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.6, 0.15, 0.25</div><div><b>Pressure:</b>&nbsp;20 bar</div><div><b>Temperature:</b>&nbsp;300 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;outlet pressure 3 bar (isenthalpic)</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The subcooled liquid flashes across the valve: about 20% vaporises and the stream cools to about 272 K (auto-refrigeration).</div></body></html>"));
  end LPGLetdown;

  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this <b>Valve</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methanol, Ethanol, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b> 100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0.34</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;202650 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;372 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a valve to reduce the pressure of the above material stream such that the pressure drop is 101325 Pa.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of a Valve. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Valve.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package</li><li><a href=\"modelica://OMChemSim.Examples.Valve.ValveSimulation\">ValveSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; valve specifications are declared, models are connected to make the file executable.</li></ol></div></div><hr><div style=\"font-size: 12px;\"><b>Examples with non-ideal thermodynamics</b> (each with its own material stream models extended with the property package):</div><div style=\"font-size: 12px;\"><ul><li><a href=\"modelica://OMChemSim.Examples.Valve.LPGLetdown\">LPGLetdown</a>: LPG flashing from 20 to 3 bar, Soave-Redlich-Kwong</li></ul></div></body></html>"));
end Valve;
