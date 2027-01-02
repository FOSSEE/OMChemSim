within OMChemSim.Examples;

package Absorption "Example of Simulating an Absorption Column"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Absorption to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Absorption.AbsorptionSimulation\">AbsorptionSimulation</a>&nbsp;model to create the required number of instances of the material stream model.</div></body></html>"));
  end MS;

  model Tray "Extension of Tray with Raoult's Law"
    extends OMChemSim.UnitOperations.AbsorptionColumn.AbsTray;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Absorption to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.AbsorptionColumn.AbsTray\">Tray</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Absorption.AbsColumn\">AbsColumn</a>&nbsp;model to create a complete absorption column model which will be instantiated in an executable model.</div></body></html>"));
  end Tray;

  model AbsColumn "Extension of Absorption COlumn with instance of Tray"
    extends OMChemSim.UnitOperations.AbsorptionColumn.AbsCol(
    redeclare Tray tray[Nt](each Nc = Nc, each C = C));
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Absorption to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.AbsorptionColumn.AbsCol\">Absorption Column</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><br></div><div>Tray model is also instantiated in this model to complete building of absorption column model.<br><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Absorption.AbsorptionSimulation\">AbsorptionSimulation</a>&nbsp;model to create the required instance of the absorption column model.</div></div></body></html>"));
  end AbsColumn;

  model AbsorptionSimulation "Separating a gaseous mixtue of Air and Acetone using Water in an Absorption Column"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter Integer Nc = 3;
    parameter data.Acetone acet;
    parameter data.Air air;
    parameter data.Water wat;
    parameter data.GeneralProperties C[Nc] = {acet, air, wat};
    OMChemSim.Examples.Absorption.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-90, 42}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Absorption.AbsColumn B1(Nc = Nc, C = C, Nt = 10) annotation(
      Placement(visible = true, transformation(origin = {-20, -6}, extent = {{-40, -72}, {40, 72}}, rotation = 0)));
    OMChemSim.Examples.Absorption.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {52, 80}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Absorption.MS S4(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {52, -94}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Absorption.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-88, -54}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Out_Bot, S4.In) annotation(
      Line(points = {{20, -54}, {36.5, -54}, {36.5, -94}, {42, -94}}));
    connect(B1.Out_Top, S3.In) annotation(
      Line(points = {{20, 42}, {38, 42}, {38, 80}, {42, 80}}));
    connect(S2.Out, B1.In_Bot) annotation(
      Line(points = {{-78, -54}, {-60, -54}}));
    connect(S1.Out, B1.In_Top) annotation(
      Line(points = {{-80, 42}, {-60, 42}}));
    S1.P = 101325;
    S1.T = 325;
    S1.F_p[1] = 30;
    S1.x_pc[1, :] = {0, 0, 1};
    S2.P = 101325;
    S2.T = 335;
    S2.F_p[1] = 30;
    S2.x_pc[1, :] = {0.5, 0.5, 0};
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Absorption Column example where all the components are defined, material stream &amp; column specifications are declared, model instances are connected.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><b>Feed Stream 1 (Solvent)</b></div><div><b>Molar Flow Rate:</b>&nbsp;30 mol/s</div><div><b>Mole Fraction (Water):</b>&nbsp;1</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;325 K</div><div><br></div><div><div><b>Feed Stream 2 (Gas Mixture)</b></div><div><b>Molar Flow Rate:</b>&nbsp;30 mol/s</div><div><b>Mole Fraction (Air):</b>&nbsp;0.5</div><div><b>Mole Fraction (Acetone):</b>&nbsp;0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;335 K</div></div><div><br></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Column Specification: </b>No of stages: 10</span></div><!--EndFragment--></body></html>"));
      end AbsorptionSimulation;

  model MSPR "Extension of MaterialStream with Peng-Robinson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Absorption.PropaneAbsorption_PR\">PropaneAbsorption_PR</a>.</span></body></html>"));
  end MSPR;

  model TrayPR "Extension of AbsTray with Peng-Robinson"
    extends OMChemSim.UnitOperations.AbsorptionColumn.AbsTray;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.AbsorptionColumn.AbsTray\">AbsTray</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Absorption.PropaneAbsorption_PR\">PropaneAbsorption_PR</a>.</span></body></html>"));
  end TrayPR;

  model AbsColumnPR "Absorption column with Peng-Robinson"
    extends OMChemSim.UnitOperations.AbsorptionColumn.AbsCol(
    redeclare TrayPR tray[Nt](each Nc = Nc, each C = C));
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: absorption column whose trays use the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Absorption.PropaneAbsorption_PR\">PropaneAbsorption_PR</a>.</span></body></html>"));
  end AbsColumnPR;

  model PropaneAbsorption_PR "Absorption of propane from natural gas in n-octane at 20 bar with the Peng-Robinson equation of state"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter Integer Nc = 3;
    parameter data.Methane meth;
    parameter data.Propane prop;
    parameter data.Noctane oct;
    parameter data.GeneralProperties C[Nc] = {meth, prop, oct};
    OMChemSim.Examples.Absorption.MSPR S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-90, 42}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Absorption.AbsColumnPR B1(Nc = Nc, C = C, Nt = 5, Pg = 2000000, Tguess = 310) annotation(
      Placement(visible = true, transformation(origin = {-20, -6}, extent = {{-40, -72}, {40, 72}}, rotation = 0)));
    OMChemSim.Examples.Absorption.MSPR S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {52, 80}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Absorption.MSPR S4(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {52, -94}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Absorption.MSPR S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-88, -54}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Out_Bot, S4.In) annotation(
      Line(points = {{20, -54}, {36.5, -54}, {36.5, -94}, {42, -94}}));
    connect(B1.Out_Top, S3.In) annotation(
      Line(points = {{20, 42}, {38, 42}, {38, 80}, {42, 80}}));
    connect(S2.Out, B1.In_Bot) annotation(
      Line(points = {{-78, -54}, {-60, -54}}));
    connect(S1.Out, B1.In_Top) annotation(
      Line(points = {{-80, 42}, {-60, 42}}));
    S1.P = 2000000;
    S1.T = 300;
    S1.F_p[1] = 30;
    S1.x_pc[1, :] = {0, 0, 1};
    S2.P = 2000000;
    S2.T = 310;
    S2.F_p[1] = 50;
    S2.x_pc[1, :] = {0.8, 0.2, 0};
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Absorption of propane from natural gas in n-octane at 20 bar with the Peng-Robinson equation of state</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Methane, Propane, n-Octane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Peng-Robinson</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><b>Solvent (S1, top):</b>&nbsp;30 mol/s of n-octane, 300 K, 2000000 Pa</div><div style=\"font-size: 12px;\"><b>Gas (S2, bottom):</b>&nbsp;50 mol/s with 80% methane and 20% propane, 310 K, 2000000 Pa</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Column:</b>&nbsp;5 trays</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Starting values:</b>&nbsp;the pressure guess Pg and the temperature guess Tguess of the column are set together, to the column pressure and about the temperature of the feeds.</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The gas leaves with 3.0% propane (38.2 mol/s), so 89% of the propane is absorbed. The trays are at 306.1 K (top) to 318.0 K (bottom).</div></body></html>"));
      end PropaneAbsorption_PR;
  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following problem statement is simulated in this Absorption Column example:</div><div style=\"font-size: 12px;\"><br></div><div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b><u>Problem Statement:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Air, Water, Acetone</span><div><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><div><div><b>Feed Stream 1 (Solvent)</b></div><div><b>Molar Flow Rate:</b>&nbsp;30 mol/s</div><div><b>Mole Fraction (Water):</b>&nbsp;1</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;325 K</div><div><br></div><div><div><b>Feed Stream 2 (Gas Mixture)</b></div><div><b>Molar Flow Rate:</b>&nbsp;30 mol/s</div><div><b>Mole Fraction (Air):</b>&nbsp;0.5</div><div><b>Mole Fraction (Acetone):</b>&nbsp;0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;335 K</div></div></div><div><br></div></div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate an absorption column with 10 stages where the solvent enters from the top and gas mixture enters from bottom to remove acetone from air.</span></div></div></div></div><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of an Absorption Column. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Absorption.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Absorption.Tray\">Tray</a>&nbsp;(Non-executable model):&nbsp;created to extend the tray along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Absorption.AbsColumn\">AbsColumn</a>&nbsp;(Non-executable model):&nbsp;created to extend the Absorption Column along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Absorption.AbsorptionSimulation\">AbsorptionSimulation</a>&nbsp;(Executable model):&nbsp;All the components are defined, material stream &amp; Absorption Column specifications are declared, model instances are connected to make the file executable.</li></ol></div></div></div></body></html>"));
end Absorption;