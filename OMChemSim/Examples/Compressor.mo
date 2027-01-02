within OMChemSim.Examples;

package Compressor "Example of Simulating an Adiabatic Compressor"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Compressor to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Compressor.CompressorSimulation\">CompressorSimulation</a>&nbsp;model to create the required number of instances of the material stream model.</div></body></html>"));
  end MS;

  model AdiabComp "Extension of Adiabatic Compressor with Raoult's Law"
    extends UnitOperations.AdiabaticCompressor;
    extends Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Compressor to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.AdiabaticCompressor\">AdiabaticCompressor</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Compressor.CompressorSimulation\">CompressorSimulation</a>&nbsp;model to create the required number of instances of the adiabatic compressor model.</div></body></html>"));
  end AdiabComp;

  model CompressorSimulation "Increasing the pressure of a two component vapor stream by specifying the pressure increase"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene ben;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {ben, tol};
    OMChemSim.Examples.Compressor.AdiabComp B1(Nc = Nc, C = C, Eff = 0.75) annotation(
      Placement(visible = true, transformation(origin = {-15, 13}, extent = {{-15, -15}, {15, 15}}, rotation = 0)));
    OMChemSim.Examples.Compressor.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-78, 8}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Compressor.MS  S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {58, 6}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-50, -56}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
        Line(points = {{-68, 8}, {-50, 8}, {-50, 13}, {-30, 13}}));
    connect(B1.Out, S2.In) annotation(
        Line(points = {{0, 13}, {31, 13}, {31, 6}, {48, 6}}));
    connect(E1.Out, B1.En) annotation(
        Line(points = {{-40, -56}, {-15, -56}, {-15, 3}}));
    S1.x_pc[1, :] = {0.5, 0.5};
    S1.P = 202650;
    S1.T = 410;
    S1.F_p[1] = 100;
    B1.Pdel = 10000;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Compressor example where all the components are defined, material stream &amp; compressor specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;202650 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;410 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Compressor Specification:&nbsp;</b></span><span style=\"font-size: 12px;\">Efficiency: 75%</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;<span class=\"Apple-tab-span\" style=\"white-space:pre\">	</span>&nbsp;Pressure Increase: 10000 Pa</span></div></body></html>"));
      end CompressorSimulation;

  model CompressorFromDialog "Compressing a vapour with a given power of 200 kW, with all the values entered in the dialogs"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene ben;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {ben, tol};
    OMChemSim.Examples.Compressor.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 410, P_feed = 131325, F_feed = 100, z_feed = {0.5, 0.5}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Compressor.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Compressor.AdiabComp B1(Nc = Nc, C = C, Eff = 0.75, Spec = OMChemSim.Types.PressureChangerSpec.Power, Q_spec = 200000) annotation(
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
      Documentation(info = "<html><head></head><body><p>The feed is given in the tab <b>Feed</b> of S1 and the outlet of the <a href=\"modelica://OMChemSim.UnitOperations.AdiabaticCompressor\">AdiabaticCompressor</a> in its group <b>Outlet Specification</b>, so the model has no equations besides the connections.</p>
<p><b>Component system:</b> benzene, toluene (Raoult's law)<br><b>Feed:</b> 100 mol/s at 410 K and 131325 Pa (vapour), mole fractions 0.5, 0.5<br><b>Compressor:</b> efficiency 0.75, <code>Spec = Power</code>, <code>Q_spec = 200000</code> W</p>
<p><b>Result:</b> outlet pressure 202.7 kPa, outlet temperature 425.2 K.</p>
<p>To give another value, choose it in <code>Spec</code>.</p></body></html>"));
  end CompressorFromDialog;

  model MSPRLK "Extension of MaterialStream with Peng-Robinson / Lee-Kesler"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler\">PengRobinsonLeeKesler</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Compressor.NaturalGasCompression\">NaturalGasCompression</a>.</span></body></html>"));
  end MSPRLK;

  model AdiabCompPRLK "Extension of AdiabaticCompressor with Peng-Robinson / Lee-Kesler"
    extends OMChemSim.UnitOperations.AdiabaticCompressor;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.AdiabaticCompressor\">AdiabaticCompressor</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler\">PengRobinsonLeeKesler</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Compressor.NaturalGasCompression\">NaturalGasCompression</a>.</span></body></html>"));
  end AdiabCompPRLK;

  model NaturalGasCompression "Compressing natural gas from 10 to 30 bar (Peng-Robinson / Lee-Kesler)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, prop};
    OMChemSim.Examples.Compressor.MSPRLK S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Compressor.MSPRLK S2(Nc = Nc, C = C, Tguess = 390, Pg = 3000000, zguess = {0.85, 0.1, 0.05}) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Compressor.AdiabCompPRLK B1(Nc = Nc, C = C, Eff = 0.75) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {-30, -50}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    connect(E1.Out, B1.En) annotation(
      Line(points = {{-20, -50}, {0, -50}, {0, -9}}, color = {255, 0, 0}));
    S1.P = 1000000;
    S1.T = 300;
    S1.x_pc[1, :] = {0.85, 0.1, 0.05};
    S1.F_p[1] = 100;
    B1.Pdel = 2000000;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Natural gas compression</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Methane, Ethane, Propane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Peng-Robinson / Lee-Kesler</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.85, 0.1, 0.05</div><div><b>Pressure:</b>&nbsp;10 bar</div><div><b>Temperature:</b>&nbsp;300 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;pressure increase 20 bar, efficiency 75%</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">Peng-Robinson / Lee-Kesler takes phase equilibrium from Peng-Robinson and enthalpy and entropy from Lee-Kesler, which is the usual choice for compressor calculations on light hydrocarbon gases. The gas leaves at about 398 K and the compressor takes about 400 kW.</div></body></html>"));
  end NaturalGasCompression;

  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this&nbsp;<b>Adiabatic Compressor</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toulene</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b> 100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;202650 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;410 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate an adiabatic compressor to increase the pressure of a vapor material stream such that the pressure increase is 10000 Pa. Assume the compressor to be operated at efficiency of 75%.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of an Adiabatic Compressor. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Compressor.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package</li><li><a href=\"modelica://OMChemSim.Examples.Compressor.AdiabComp\">AdiabComp</a>&nbsp;(Non-executable model):&nbsp;created to extend the adiabatic compressor along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Compressor.CompressorSimulation\">CompressorSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; compressor specifications are declared, model instances are connected to make the file executable.</li></ol></div></div><hr><div style=\"font-size: 12px;\"><b>Examples with non-ideal thermodynamics</b> (each with its own material stream and unit models extended with the property package):</div><div style=\"font-size: 12px;\"><ul><li><a href=\"modelica://OMChemSim.Examples.Compressor.NaturalGasCompression\">NaturalGasCompression</a>: natural gas from 10 to 30 bar, Peng-Robinson / Lee-Kesler</li></ul></div></body></html>"));
end Compressor;
