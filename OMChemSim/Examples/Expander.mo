within OMChemSim.Examples;

package Expander "Example of Simulating an Adiabatic Expander"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Expander to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Expander.ExpanderSimulation\">ExpanderSimulation</a>&nbsp;model to create the required number of instances of the material stream model.</div><!--EndFragment--></body></html>"));
  end MS;

  model AdiabExp "Extension of Adiabatic Expander with Raoult's Law"
    extends OMChemSim.UnitOperations.AdiabaticExpander;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Expander to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.AdiabaticExpander\">AdiabaticExpander</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Expander.ExpanderSimulation\">ExpanderSimulation</a>&nbsp;model to create the required number of instances of the adiabatic expander model.</div></body></html>"));
  end AdiabExp;

  model ExpanderSimulation "Reducing the pressure of a two component vapor stream by specifying the pressure drop"
    extends Modelica.Icons.Example;
    //================================================================
    //Header files and Parameters
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene ben;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {ben, tol};
    //================================================================
    //Instantiation of Streams and Blocks
    OMChemSim.Examples.Compressor.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-82, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Expander.MS S2(Nc = Nc, C = C, T(start = 395)) annotation(
      Placement(visible = true, transformation(origin = {62, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Expander.AdiabExp B1(Nc = Nc, C = C, Eff = 0.75) annotation(
      Placement(visible = true, transformation(origin = {-3, -1}, extent = {{-23, -23}, {23, 23}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-30, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
//================================================================
//Connections
    connect(E1.Out, B1.En) annotation(
      Line(points = {{-20, -60}, {-2, -60}, {-2, -16}, {-2, -16}}, color = {255, 0, 0}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{20, 0}, {52, 0}, {52, 0}, {52, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-72, 0}, {-26, 0}, {-26, 0}, {-26, 0}}, color = {0, 70, 70}));
//================================================================
//Inputs and Specifications
    S1.x_pc[1, :] = {0.5, 0.5};
    S1.P = 131325;
    S1.T = 400;
    S1.F_p[1] = 100;
    B1.Pdel = 10000;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Expander example where all the components are defined, material stream &amp; expander specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;131325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;400 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Expander Specification:&nbsp;</b></span><span style=\"font-size: 12px;\">Efficiency: 75%</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp; &nbsp; &nbsp;Pressure Drop: 10000 Pa</span></div><!--EndFragment--></body></html>"));
      end ExpanderSimulation;

  model ExpanderFromDialog "Expanding a vapour to 1 atm, with all the values entered in the dialogs"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene ben;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {ben, tol};
    OMChemSim.Examples.Expander.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 131325, F_feed = 100, z_feed = {0.5, 0.5}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Expander.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Expander.AdiabExp B1(Nc = Nc, C = C, Eff = 0.75, Spec = OMChemSim.Types.PressureChangerSpec.OutletPressure, Pout_spec = 101325) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    connect(E1.Out, B1.En) annotation(
      Line(points = {{-40, -40}, {0, -40}, {0, -10}}, color = {255, 0, 0}));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>The feed is given in the tab <b>Feed</b> of S1 and the outlet of the <a href=\"modelica://OMChemSim.UnitOperations.AdiabaticExpander\">AdiabaticExpander</a> in its group <b>Outlet Specification</b>, so the model has no equations besides the connections.</p>
<p><b>Component system:</b> benzene, toluene (Raoult's law)<br><b>Feed:</b> 100 mol/s at 400 K and 131325 Pa (vapour), mole fractions 0.5, 0.5<br><b>Expander:</b> efficiency 0.75, <code>Spec = OutletPressure</code>, <code>Pout_spec = 101325</code> Pa</p>
<p><b>Result:</b> power generated 64.1 kW (the result Q is negative), outlet temperature 394.9 K.</p>
<p>To give another value, choose it in <code>Spec</code>.</p></body></html>"));
  end ExpanderFromDialog;
  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this&nbsp;<b>Adiabatic Expander</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toulene</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b> 100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;131325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;400 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate an adiabatic expander to reduce the pressure of a vapor material stream such that the pressure drop is 10000 Pa. Assume the expander to be operated at efficiency of 75%.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of an Adiabatic Expander. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Expander.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Expander.AdiabExp\">AdiabExp</a>&nbsp;(Non-executable model):&nbsp;created to extend the adiabatic expander along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Expander.ExpanderSimulation\">ExpanderSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; expander specifications are declared, model instances are connected to make the file executable.</li></ol></div></div></body></html>"));
end Expander;
