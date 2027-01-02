within OMChemSim.Examples;

package Flash "Example of Simulating a Flash Separator"
  extends Modelica.Icons.ExamplesPackage;

  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Flash to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">It will be instantiated in the&nbsp;</span><a href=\"modelica://OMChemSim.Examples.Flash.FlashSimulation\" style=\"font-size: 12px;\">FlashSimulation</a><span style=\"font-size: 12px;\">&nbsp;model to create the required number of instances of the material stream model.</span></div></body></html>"));
  end MS;

  model FlashSep "Extension of Flash Separator with Raoult's Law"
    extends OMChemSim.UnitOperations.Flash;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Flash to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.Flash\">FlashColumn</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">It will be instantiated in the&nbsp;</span><a href=\"modelica://OMChemSim.Examples.Flash.FlashSimulation\" style=\"font-size: 12px;\">FlashSimulation</a><span style=\"font-size: 12px;\">&nbsp;model to create the required instance of the flash column model.</span></div></body></html>"));
  end FlashSep;

  model FlashSimulation "Flash out a two component system into gas and liquid streams at given T & P conditions"
    extends Modelica.Icons.Example;
    //=====================================================================
    //Header Files and Parameters
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {benz, tol};
    //=====================================================================
    //Instantiation of Streams and Blocks
    OMChemSim.Examples.Flash.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, -16}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {54, 28}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.FlashSep B1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-14, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
//=====================================================================
//Connections
    connect(B1.Out2, S2.In) annotation(
      Line(points = {{-4, -2}, {32, -2}, {32, -16}, {46, -16}, {46, -16}}, color = {0, 70, 70}));
    connect(B1.Out1, S3.In) annotation(
      Line(points = {{-4, 6}, {32, 6}, {32, 28}, {44, 28}, {44, 28}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-66, 4}, {-45, 4}, {-45, 2}, {-24, 2}}, color = {0, 70, 70}));
//=====================================================================
//Inputs and Specifications
    S1.P = 101325;
    S1.T = 368;
    S1.x_pc[1, :] = {0.5, 0.5};
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Flash example where all the components are defined, material stream &amp; flash column specifications are declared, model instances are connected.</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><b>Material Stream Information</b></div><div><br></div><div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;368 K</div><div><br></div><b>Flash Column Specifications:</b>&nbsp;Flash Operated at feed temperature and pressure</div></div></body></html>"));
  end FlashSimulation;

  model MSPR "Extension of MaterialStream with Peng-Robinson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Flash.NaturalGasSeparator\">NaturalGasSeparator</a>.</span></body></html>"));
  end MSPR;

  model FlashSepPR "Extension of Flash with Peng-Robinson"
    extends OMChemSim.UnitOperations.Flash;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.Flash\">Flash</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Flash.NaturalGasSeparator\">NaturalGasSeparator</a>.</span></body></html>"));
  end FlashSepPR;

  model NaturalGasSeparator "High-pressure separator for a natural gas with condensate (Peng-Robinson)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter data.Npentane pent;
    parameter data.Nhexane hex;
    parameter Integer Nc = 6;
    parameter data.GeneralProperties C[Nc] = {meth, eth, prop, but, pent, hex};
    OMChemSim.Examples.Flash.MSPR S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MSPR S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, -16}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MSPR S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {54, 28}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.FlashSepPR B1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-14, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Out2, S2.In) annotation(
      Line(points = {{-4, -2}, {32, -2}, {32, -16}, {46, -16}}, color = {0, 70, 70}));
    connect(B1.Out1, S3.In) annotation(
      Line(points = {{-4, 6}, {32, 6}, {32, 28}, {44, 28}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-66, 4}, {-45, 4}, {-45, 2}, {-24, 2}}, color = {0, 70, 70}));
    S1.P = 5000000;
    S1.T = 260;
    S1.x_pc[1, :] = {0.70, 0.10, 0.07, 0.05, 0.04, 0.04};
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Natural gas separator</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Methane, Ethane, Propane, n-Butane, n-Pentane, n-Hexane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Peng-Robinson</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.70, 0.10, 0.07, 0.05, 0.04, 0.04</div><div><b>Pressure:</b>&nbsp;50 bar</div><div><b>Temperature:</b>&nbsp;260 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;flash at the feed temperature and pressure</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">At 50 bar the gas is far from ideal, so Raoult's law cannot be used. With Peng-Robinson, 68% of the feed leaves as gas (about 89% methane) and the condensate carries most of the pentane and hexane. The feed's bubble pressure at 260 K is about 119 bar.</div></body></html>"));
  end NaturalGasSeparator;

  model MSLKP "Extension of MaterialStream with Lee-Kesler-Plocker"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker\">LeeKeslerPlocker</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Flash.HydrogenSeparator\">HydrogenSeparator</a>.</span></body></html>"));
  end MSLKP;

  model FlashSepLKP "Extension of Flash with Lee-Kesler-Plocker"
    extends OMChemSim.UnitOperations.Flash;
    extends OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.Flash\">Flash</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.LeeKeslerPlocker\">LeeKeslerPlocker</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Flash.HydrogenSeparator\">HydrogenSeparator</a>.</span></body></html>"));
  end FlashSepLKP;

  model HydrogenSeparator "Hydrogen-rich gas separated from a hydrocarbon liquid at high pressure (Lee-Kesler-Plocker)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Hydrogen hyd;
    parameter data.Methane meth;
    parameter data.Propane prop;
    parameter data.Nhexane hex;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {hyd, meth, prop, hex};
    OMChemSim.Examples.Flash.MSLKP S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MSLKP S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, -16}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MSLKP S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {54, 28}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.FlashSepLKP B1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-14, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Out2, S2.In) annotation(
      Line(points = {{-4, -2}, {32, -2}, {32, -16}, {46, -16}}, color = {0, 70, 70}));
    connect(B1.Out1, S3.In) annotation(
      Line(points = {{-4, 6}, {32, 6}, {32, 28}, {44, 28}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-66, 4}, {-45, 4}, {-45, 2}, {-24, 2}}, color = {0, 70, 70}));
    S1.P = 5000000;
    S1.T = 320;
    S1.x_pc[1, :] = {0.6, 0.1, 0.1, 0.2};
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Hydrogen separator</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Hydrogen, Methane, Propane, n-Hexane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Lee-Kesler-Pl&ouml;cker</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.6, 0.1, 0.1, 0.2</div><div><b>Pressure:</b>&nbsp;50 bar</div><div><b>Temperature:</b>&nbsp;320 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;flash at the feed temperature and pressure</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The kind of separator that follows a hydrotreater. Lee-Kesler-Pl&ouml;cker treats hydrogen with its quantum-corrected critical constants and uses the Pl&ouml;cker interaction parameters for hydrogen with the hydrocarbons. About 74% of the feed leaves as gas with 80% hydrogen; the liquid still dissolves about 2.6% hydrogen.</div></body></html>"));
  end HydrogenSeparator;

  model MSUNIQUAC "Extension of MaterialStream with UNIQUAC"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.UNIQUAC;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.UNIQUAC\">UNIQUAC</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Flash.AcetoneMethanolWaterFlash\">AcetoneMethanolWaterFlash</a>.</span></body></html>"));
  end MSUNIQUAC;

  model FlashSepUNIQUAC "Extension of Flash with UNIQUAC"
    extends OMChemSim.UnitOperations.Flash;
    extends OMChemSim.Files.ThermodynamicPackages.UNIQUAC;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.Flash\">Flash</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.UNIQUAC\">UNIQUAC</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Flash.AcetoneMethanolWaterFlash\">AcetoneMethanolWaterFlash</a>.</span></body></html>"));
  end FlashSepUNIQUAC;

  model AcetoneMethanolWaterFlash "Flash of a polar ternary mixture at 1 atm (UNIQUAC)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Acetone acet;
    parameter data.Methanol meth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {acet, meth, wat};
    OMChemSim.Examples.Flash.MSUNIQUAC S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MSUNIQUAC S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, -16}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.MSUNIQUAC S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {54, 28}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Flash.FlashSepUNIQUAC B1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-14, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Out2, S2.In) annotation(
      Line(points = {{-4, -2}, {32, -2}, {32, -16}, {46, -16}}, color = {0, 70, 70}));
    connect(B1.Out1, S3.In) annotation(
      Line(points = {{-4, 6}, {32, 6}, {32, 28}, {44, 28}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-66, 4}, {-45, 4}, {-45, 2}, {-24, 2}}, color = {0, 70, 70}));
    S1.P = 101325;
    S1.T = 340;
    S1.x_pc[1, :] = {0.3, 0.3, 0.4};
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Acetone/methanol/water flash</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Acetone, Methanol, Water</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;UNIQUAC</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.3, 0.3, 0.4</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;340 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;flash at the feed temperature and pressure</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">Acetone has an activity coefficient of about 2.2 in this liquid, so its volatility is far higher than Raoult's law predicts. About 46% of the feed vaporises; the vapour is 47% acetone and the liquid 58% water.</div></body></html>"));
  end AcetoneMethanolWaterFlash;

  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this&nbsp;<b>Flash Column</b>&nbsp;example</div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toluene</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;368 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a flash column operating at the feed temperature and pressure.</span><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of a Flash Column. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Flash.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li>
<li><a href=\"modelica://OMChemSim.Examples.Flash.FlashSep\">FlashSep</a>&nbsp;(Non-executable model):&nbsp;created to extend the flash column along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Flash.FlashSimulation\">FlashSimulation</a>&nbsp;(Executable model): All the components are defined, material stream &amp; flash column specifications are declared, model instances are connected to make the file executable.</li></ol></div></div><hr><div style=\"font-size: 12px;\"><b>Examples with non-ideal thermodynamics</b> (each with its own material stream and unit models extended with the property package):</div><div style=\"font-size: 12px;\"><ul><li><a href=\"modelica://OMChemSim.Examples.Flash.NaturalGasSeparator\">NaturalGasSeparator</a>: natural gas with condensate at 50 bar, Peng-Robinson</li><li><a href=\"modelica://OMChemSim.Examples.Flash.HydrogenSeparator\">HydrogenSeparator</a>: hydrogen/hydrocarbon separator at 50 bar, Lee-Kesler-Pl&ouml;cker</li><li><a href=\"modelica://OMChemSim.Examples.Flash.AcetoneMethanolWaterFlash\">AcetoneMethanolWaterFlash</a>: polar ternary mixture at 1 atm, UNIQUAC</li></ul></div></body></html>"));
end Flash;
