within OMChemSim.Examples;

package Heater "Example of Simulating a Heater"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Heater to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Heater.HeaterSimulation\">HeaterSimulation</a>&nbsp;model to create the required number of instances of the material stream model.</div><!--EndFragment--></body></html>"));
  end MS;

  model HeaterSimulation "Heating a three component system by specifying amount of heat added"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.Examples.Heater.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-80, 4}, extent = {{-12, -12}, {12, 12}}, rotation = 0)));
    OMChemSim.Examples.Heater.MS S2( C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {20, 8}, extent = {{-12, -12}, {12, 12}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-75, -35}, extent = {{-13, -13}, {13, 13}}, rotation = 0)));
    OMChemSim.UnitOperations.Heater B1(C = C, Eff = 1, Nc = Nc, Pdel = 101325)  annotation(
      Placement(visible = true, transformation(origin = {-30, 6}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(E1.Out, B1.En) annotation(
        Line(points = {{-62, -34}, {-40, -34}, {-40, -4}, {-40, -4}}, color = {255, 0, 0}));
    connect(B1.Out, S2.In) annotation(
        Line(points = {{-20, 6}, {8, 6}, {8, 8}, {8, 8}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
        Line(points = {{-68, 4}, {-40, 4}, {-40, 6}, {-40, 6}}, color = {0, 70, 70}));
    equation
    S1.x_pc[1, :] = {0.33, 0.33, 0.34};
    S1.P = 202650;
    S1.T = 320;
    S1.F_p[1] = 100;
    B1.Q = 2000000;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Heater example where all the components are defined, material stream &amp; heater specifications are declared, model instances are connected.&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.Heater\" style=\"font-size: 12px;\">Heater</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0.34</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;202650 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;320 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Heater Specification:</b> Heat added: 2000000 W</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp;Efficiency: 100%</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp;Pressure Drop: 101325 Pa</span></div></body></html>"));
      end HeaterSimulation;

  model HeaterFromDialog "Heating until 40 mol% is vapour, with all the values entered in the dialogs"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    OMChemSim.Examples.Heater.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 202650, F_feed = 100, z_feed = {0.33, 0.33, 0.34}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Heater.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-70, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.Heater B1(Nc = Nc, C = C, Pdel = 101325, Eff = 1, Spec = OMChemSim.Types.ThermalSpec.VapourFraction, xvapout_spec = 0.4) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-10, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{10, 0}, {60, 0}}, color = {0, 70, 70}));
    connect(E1.Out, B1.En) annotation(
      Line(points = {{-60, -40}, {-10, -40}, {-10, -10}}, color = {255, 0, 0}));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>The feed is given in the tab <b>Feed</b> of S1 and the outlet of the <a href=\"modelica://OMChemSim.UnitOperations.Heater\">Heater</a> in its group <b>Outlet Specification</b>, so the model has no equations besides the connections.</p>
<p><b>Component system:</b> methanol, ethanol, water (Raoult's law)<br><b>Feed:</b> 100 mol/s at 320 K and 202650 Pa, mole fractions 0.33, 0.33, 0.34<br><b>Heater:</b> pressure drop 101325 Pa, efficiency 1, <code>Spec = VapourFraction</code>, <code>xvapout_spec = 0.4</code></p>
<p><b>Result:</b> outlet temperature 353.6 K, heat added 1.867 MW.</p>
<p>To give another value, choose it in <code>Spec</code>: the outlet temperature, the temperature increase or the heat added.</p></body></html>"));
  end HeaterFromDialog;
  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this&nbsp;<b>Heater</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methanol, Ethanol, Water</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b> 100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.33</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0.34</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;202650 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;320 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a heater to add 2000000 W of heat to the above material stream.&nbsp;</span><span style=\"font-size: 12px;\">Assume the heater efficiency to be 100% and pressure drop of 101325 Pa.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of a Heater. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Heater.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package</li><li><a href=\"modelica://OMChemSim.Examples.Heater.HeaterSimulation\">HeaterSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; heater specifications are declared, model instances are connected to make the file executable.</li></ol></div></div></body></html>"));
end Heater;
