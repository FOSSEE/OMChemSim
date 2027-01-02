within OMChemSim.Examples;

package Cooler "Example of Simulating a Cooler"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Cooler to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><br><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Cooler.CoolerSimulation\">CoolerSimulation</a>&nbsp;model to create the required number of instances of the material stream model.</div></div></body></html>"));
  end MS;

  model CoolerSimulation "Cooling a three component system by specifying the amount of heat removed"
    extends Modelica.Icons.Example;
    //use non linear solver hybrid to simulate this model
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.UnitOperations.Cooler B1(Pdel = 0, Eff = 1, Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-8, 18}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
     OMChemSim.Examples.Cooler.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-72, 18}, extent = {{-12, -12}, {12, 12}}, rotation = 0)));
    OMChemSim.Examples.Cooler.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {60, 12}, extent = {{-12, -12}, {12, 12}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {47, -27}, extent = {{-13, -13}, {13, 13}}, rotation = 0)));
  equation
  connect(B1.En, E1.In) annotation(
      Line(points = {{6, 4}, {6, -27}, {34, -27}}, color = {255, 0, 0}));
  connect(B1.Out, S2.In) annotation(
      Line(points = {{6, 18}, {26, 18}, {26, 12}, {48, 12}}));
  connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 18}, {-22, 18}}));
  equation
    S1.x_pc[1, :] = {0.33, 0.33, 0.34};
    S1.P = 101325;
    S1.T = 353;
    S1.F_p[1] = 100;
    B1.Q = 200000;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Cooler example where all the components are defined, material stream &amp; cooler specifications are declared, model instances are connected.&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.Cooler\" style=\"font-size: 12px;\">Cooler</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><b>Material Stream Information</b></div><div><br></div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Methanol):</b>&nbsp;0.33</div><div><b>Mole Fraction (Ethanol):</b>&nbsp;0.33</div><div><b>Mole Fraction (Water):</b>&nbsp;0.34</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;353 K</div><div><br></div><b>Cooler Specification:</b>&nbsp;Heat removed: 2000000 W</div><div style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;Efficiency: 100%</div><div style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;Pressure Drop: 0 Pa</div></body></html>"));
      end CoolerSimulation;

  model CoolerFromDialog "Condensing a vapour to saturated liquid, with all the values entered in the dialogs"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.Examples.Cooler.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 101325, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Cooler.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {70, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.Cooler B1(Nc = Nc, C = C, Pdel = 0, Eff = 1, Spec = OMChemSim.Types.ThermalSpec.VapourFraction, xvapout_spec = 0) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-10, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{10, 0}, {60, 0}}, color = {0, 70, 70}));
    connect(B1.En, E1.In) annotation(
      Line(points = {{10, -10}, {10, -40}, {60, -40}}, color = {255, 0, 0}));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>The feed is given in the tab <b>Feed</b> of S1 and the outlet of the <a href=\"modelica://OMChemSim.UnitOperations.Cooler\">Cooler</a> in its group <b>Outlet Specification</b>, so the model has no equations besides the connections.</p>
<p><b>Component system:</b> methanol, ethanol, water (Raoult's law)<br><b>Feed:</b> 100 mol/s at 400 K and 101325 Pa (vapour), mole fractions 0.33, 0.33, 0.34<br><b>Cooler:</b> no pressure drop, efficiency 1, <code>Spec = VapourFraction</code>, <code>xvapout_spec = 0</code> (bubble point)</p>
<p><b>Result:</b> outlet temperature 350.8 K, heat removed 4.108 MW.</p>
<p>To give another value, choose it in <code>Spec</code>: the outlet temperature, the temperature drop or the heat removed.</p></body></html>"));
  end CoolerFromDialog;

  model MSPR78 "Extension of MaterialStream with Peng-Robinson (1978)"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson1978;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson1978\">PengRobinson1978</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Cooler.HeavyGasCooler\">HeavyGasCooler</a>.</span></body></html>"));
  end MSPR78;

  model HeavyGasCooler "Cooling a gas with heavy hydrocarbons until part of it condenses (Peng-Robinson 1978)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Propane prop;
    parameter data.Ndecane dec;
    parameter data.Nhexadecane hex;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {meth, prop, dec, hex};
    OMChemSim.Examples.Cooler.MSPR78 S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Cooler.MSPR78 S2(Nc = Nc, C = C, Tguess = 400, Pg = 2000000, zguess = {0.5, 0.3, 0.1, 0.1}) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.Cooler B1(Nc = Nc, C = C, Pdel = 0, Eff = 1) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {30, -50}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    connect(B1.En, E1.In) annotation(
      Line(points = {{14, -14}, {14, -50}, {20, -50}}, color = {255, 0, 0}));
    S1.P = 2000000;
    S1.T = 600;
    S1.x_pc[1, :] = {0.5, 0.3, 0.1, 0.1};
    S1.F_p[1] = 100;
    B1.Tout = 400;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Heavy gas cooler</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Methane, Propane, n-Decane, n-Hexadecane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Peng-Robinson (1978)</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.5, 0.3, 0.1, 0.1</div><div><b>Pressure:</b>&nbsp;20 bar</div><div><b>Temperature:</b>&nbsp;600 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;outlet temperature 400 K, no pressure drop</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">n-Hexadecane has an acentric factor above 0.491, where the 1978 alpha function of Peng-Robinson differs from the 1976 one. Cooling to 400 K condenses about 24% of the stream and removes about 4.0 MW.</div></body></html>"));
  end HeavyGasCooler;

  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this&nbsp;<b>Cooler</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methanol, Ethanol, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b> 100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0.34</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;353 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a cooler to remove 2000000 W of heat from the above material stream. Assume the cooler efficiency to be 100% and zero pressure drop.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of a Cooler. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Cooler.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package</li><li><a href=\"modelica://OMChemSim.Examples.Cooler.CoolerSimulation\">CoolerSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; cooler specifications are declared, models are connected to make the file executable.</li></ol></div></div><hr><div style=\"font-size: 12px;\"><b>Examples with non-ideal thermodynamics</b> (each with its own material stream models extended with the property package):</div><div style=\"font-size: 12px;\"><ul><li><a href=\"modelica://OMChemSim.Examples.Cooler.HeavyGasCooler\">HeavyGasCooler</a>: gas with heavy hydrocarbons partly condensed, Peng-Robinson (1978)</li></ul></div></body></html>"));
end Cooler;
