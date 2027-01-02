within OMChemSim.Examples;

package Distillation "Example of Simulating a Distillation Column"
  extends Modelica.Icons.ExamplesPackage;
  model Condenser "Extension of Condenser with Raoult's Law"
    extends OMChemSim.UnitOperations.DistillationColumn.Cond;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Distillation to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Cond\">Condenser</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistColumn\">DistColumn</a>&nbsp;model to create a complete distillation column model which will be instantiated in an executable model.</div></body></html>"));
  end Condenser;

  model Tray "Extension of Trays with Raoult's Law"
    extends OMChemSim.UnitOperations.DistillationColumn.DistTray;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Distillation to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistTray\">Tray</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistColumn\">DistColumn</a>&nbsp;model to create a complete distillation column model which will be instantiated in an executable model.</div></body></html>"));
  end Tray;

  model Reboiler "Extension of Reboiler with Raoult's Law"
    extends OMChemSim.UnitOperations.DistillationColumn.Reb;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Distillation to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Reb\">Reboiler</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistColumn\">DistColumn</a>&nbsp;model to create a complete distillation column model which will be instantiated in an executable model.</div></body></html>"));
  end Reboiler;

  model DistColumn "Extension of Distillation Column along with instances of Condenser, Tray and Reboiler"
    extends OMChemSim.UnitOperations.DistillationColumn.DistCol(
    redeclare Condenser condenser(Nc = Nc, C = C),
    redeclare Reboiler reboiler(Nc = Nc, C = C),
    redeclare Tray tray[Nt - 2](each Nc = Nc, each C = C));
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Distillation to extend the&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistCol\">Distillation Column</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><br></div><div>Condenser, Tray and Reboiler models are also instantiated in this model to complete building of distillation column model.<br><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex1\">DistillationSimulation_Ex1</a>,&nbsp;</div><div><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex2\">DistillationSimulation_Ex2</a>,&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex3\">DistillationSimulation_Ex3</a>,&nbsp;</div><div><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex4\">DistillationSimulation_Ex4</a>,&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex5\">DistillationSimulation_Ex5</a>&nbsp;model to create the required instance of the distillation column model.</div></div></body></html>"));
  end DistColumn;

  model MS "Extension of Material Stream with Roault's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package Distillation to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex1\">DistillationSimulation_Ex1</a>,&nbsp;</div><div><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex2\">DistillationSimulation_Ex2</a>,&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex3\">DistillationSimulation_Ex3</a>,&nbsp;</div><div><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex4\">DistillationSimulation_Ex4</a>,&nbsp;<a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex5\">DistillationSimulation_Ex5</a>&nbsp;models to create the required number of instances of the material stream model.</div></body></html>"));
  end MS;

  model DistillationSimulation_Ex1 "Separating a mixture of Benzene and Toluene using Distillation Column with partial condenser"
    extends Modelica.Icons.Example;
    parameter Integer Nc = 2;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] = {benz, tol};
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 4, Ni = 1, InT_s = {3}, CondType = OMChemSim.Types.CondenserType.Partial) annotation(
      Placement(visible = true, transformation(origin = {-22, 8}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {64, 22}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {68, -16}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {38, 62}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {48, -52}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
  connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 2}, {-57.5, 2}, {-57.5, 8}, {-47, 8}}));
  connect(B1.Cduty, E1.In) annotation(
      Line(points = {{3, 68}, {14.5, 68}, {14.5, 62}, {28, 62}}));
  connect(B1.Rduty, E2.In) annotation(
      Line(points = {{3, -52}, {38, -52}}));
  connect(B1.Bot, S3.In) annotation(
      Line(points = {{3, -22}, {29.5, -22}, {29.5, -16}, {58, -16}}));
  connect(B1.Dist, S2.In) annotation(
      Line(points = {{3, 38}, {26.5, 38}, {26.5, 22}, {54, 22}}));
  S1.P = 101325;
  S1.T = 298.15;
  S1.F_p[1] = 100;
  S1.x_pc[1, :] = {0.5, 0.5};
  B1.condenser.P = 101325;
  B1.reboiler.P = 101325;
  B1.RR = 2;
  S3.F_p[1] = 50;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Distillation Column example where all the components are defined, material stream &amp; column specifications are declared, model instances are connected.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Column Specification: </b>No of stages: 4</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp; Feed Stage Location: 3</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Type: Partial</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reflux Ratio: 2</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Bottoms Flow Rate: 50 mol/s</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Pressure: 101325 Pa</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reboiler Pressure: 101325 Pa</span></div><!--EndFragment--></body></html>"));
      end DistillationSimulation_Ex1;

  model DistillationSimulation_Ex2 "Separating a mixture of Benzene and Toluene using Distillation Column with total condenser"
    extends Modelica.Icons.Example;
    parameter Integer Nc = 2;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] = {benz, tol};
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 12, Ni = 1, InT_s = {7}, CondType = OMChemSim.Types.CondenserType.Total) annotation(
      Placement(visible = true, transformation(origin = {-26, 6.66134e-16}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, 30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {68, -30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {60, 60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {60, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Cduty, E1.In) annotation(
        Line(points = {{-1, 60}, {50, 60}}));
    connect(B1.Dist, S2.In) annotation(
        Line(points = {{-1, 30}, {46, 30}}));
    connect(B1.Rduty, E2.In) annotation(
        Line(points = {{-1, -60}, {50, -60}}));
    connect(B1.Bot, S3.In) annotation(
        Line(points = {{-1, -30}, {58, -30}}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 2}, {-60, 2}, {-60, 0}, {-51, 0}}));
    S1.P = 101325;
    S1.T = 298.15;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 2;
    S3.F_p[1] = 50;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Distillation Column example where all the components are defined, material stream &amp; column specifications are declared, model instances are connected.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Column Specification: </b>No of stages: 12</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp; Feed Stage Location: 7</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Type: Total</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reflux Ratio: 2</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Bottoms Flow Rate: 50 mol/s</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Pressure: 101325 Pa</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reboiler Pressure: 101325 Pa</span></div><!--EndFragment--></body></html>"));
      end DistillationSimulation_Ex2;

  model DistillationSimulation_Ex3 "Separating a mixture of Benzene and Toluene using Distillation Column with total condenser"
    extends Modelica.Icons.Example;
    parameter Integer Nc = 2;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] = {benz, tol};
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-90, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {40, 28}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {46, -32}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {38, 58}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {48, -62}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Ni = 1, Nt = 22, InT_s = {10}) annotation(
      Placement(visible = true, transformation(origin = {-24, -2}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
  equation
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{2, -62}, {38, -62}}, color = {255, 0, 0}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{2, -32}, {36, -32}}, color = {0, 70, 70}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{2, 28}, {30, 28}, {30, 28}, {30, 28}}, color = {0, 70, 70}));
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{2, 58}, {28, 58}, {28, 58}, {28, 58}}, color = {255, 0, 0}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-80, -2}, {-50, -2}, {-50, -2}, {-48, -2}}, color = {0, 70, 70}));
   
    S1.P = 101325;
    S1.T = 298.15;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.3, 0.7};
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 1.5;
    S3.F_p[1] = 70;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Distillation Column example where all the components are defined, material stream &amp; column specifications are declared, model instances are connected.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.3</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.7</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Column Specification: </b>No of stages: 22</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp; Feed Stage Location: 10</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Type: Total</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reflux Ratio: 1.5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Bottoms Flow Rate: 70 mol/s</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Pressure: 101325 Pa</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reboiler Pressure: 101325 Pa</span></div><!--EndFragment--></body></html>"));
      end DistillationSimulation_Ex3;

  model DistillationSimulation_Ex4 "Separating a mixture of Benzene and Toluene using Distillation Column with partial condenser and a pressure that rises from the condenser to the reboiler"
    extends Modelica.Icons.Example;
    parameter Integer Nc = 2;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] = {benz, tol};
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {44, 34}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {52, -26}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {38, 64}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {48, -56}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 22, Ni = 1, InT_s = {10}, CondType = OMChemSim.Types.CondenserType.Partial) annotation(
      Placement(visible = true, transformation(origin = {-10, 4}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
  equation
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{16, -56}, {38, -56}}, color = {255, 0, 0}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{16, -26}, {42, -26}, {42, -26}, {42, -26}}, color = {0, 70, 70}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{16, 34}, {34, 34}, {34, 34}, {34, 34}}, color = {0, 70, 70}));
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{16, 64}, {28, 64}}, color = {255, 0, 0}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 4}, {-34, 4}}, color = {0, 70, 70}));
  
    S1.P = 101325;
    S1.T = 298.15;
    S1.F_p[1] = 96.8;
    S1.x_pc[1, :] = {0.3, 0.7};
    B1.condenser.P = 101325;
    B1.reboiler.P = 151325;
    B1.RR = 1.5;
    S3.F_p[1] = 70;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Distillation Column example where all the components are defined, material stream &amp; column specifications are declared, model instances are connected.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;96.8 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.3</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.7</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Column Specification: </b>No of stages: 22</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp; Feed Stage Location: 10</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Type: Partial</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reflux Ratio: 1.5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Bottoms Flow Rate: 70 mol/s</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Pressure: 101325 Pa</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reboiler Pressure: 151325 Pa</span></div><!--EndFragment--></body></html>"));
      end DistillationSimulation_Ex4;

  model DistillationSimulation_Ex5 "Separating a mixture of Benzene and Toluene using multifeed Distillation Column with total condenser"
    extends Modelica.Icons.Example;
    parameter Integer Nc = 2;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] = {benz, tol};
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-88, 12}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {40, 34}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S4(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {44, -26}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {38, 64}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {48, -56}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-86, -26}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 5, Ni = 2, InT_s = {3, 4}) annotation(
      Placement(visible = true, transformation(origin = {-16, 4}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
  equation
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{10, -56}, {38, -56}, {38, -56}, {38, -56}}, color = {255, 0, 0}));
    connect(B1.Bot, S4.In) annotation(
      Line(points = {{10, -26}, {34, -26}, {34, -26}, {34, -26}}, color = {0, 70, 70}));
    connect(B1.Dist, S3.In) annotation(
      Line(points = {{10, 34}, {30, 34}, {30, 34}, {30, 34}}, color = {0, 70, 70}));
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{10, 64}, {28, 64}}, color = {255, 0, 0}));
    connect(S2.Out, B1.In_s[2]) annotation(
      Line(points = {{-76, -26}, {-54, -26}, {-54, 4}, {-40, 4}, {-40, 4}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-78, 12}, {-54, 12}, {-54, 4}, {-40, 4}, {-40, 4}}, color = {0, 70, 70}));
    S1.P = 101325;
    S1.T = 298.15;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 2;
    S4.F_p[1] = 50;
    S2.P = 101325;
    S2.T = 298.15;
    S2.F_p[1] = 100;
    S2.x_pc[1, :] = {0.5, 0.5};
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">This is an executable model to simualate the Distillation Column example where all the components are defined, material stream &amp; column specifications are declared, model instances are connected.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Feed Stream 1</b></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><b>Feed Stream 2</b></div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;298.15 K</div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Column Specification: </b>No of stages: 5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp; Feed Stage Location: 3,4</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Type: Total</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reflux Ratio: 2</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Bottoms Flow Rate: 50 mol/s</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Condenser Pressure: 101325 Pa</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">				</span>&nbsp; Reboiler Pressure: 101325 Pa</span></div><!--EndFragment--></body></html>"));
      end DistillationSimulation_Ex5;

  model DistillationSimulation_Ex6 "Separating a mixture of Benzene, Toluene and o-Xylene into three products using a Distillation Column with a side draw"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter data.Oxylene xyl;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {benz, tol, xyl};
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 20, Ni = 1, InT_s = {8}, CondType = OMChemSim.Types.CondenserType.Total, Nout = 1, OutT_s = {13}, OutPhase = OMChemSim.Types.SideDrawPhase.Vapour) annotation(
      Placement(visible = true, transformation(origin = {-16, 4}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C) "Feed" annotation(
      Placement(visible = true, transformation(origin = {-80, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) "Distillate: benzene" annotation(
      Placement(visible = true, transformation(origin = {46, 34}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S3(Nc = Nc, C = C) "Bottoms: o-xylene" annotation(
      Placement(visible = true, transformation(origin = {46, -26}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MS S4(Nc = Nc, C = C) "Side draw: toluene" annotation(
      Placement(visible = true, transformation(origin = {46, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {46, 64}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {46, -56}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-70, 4}, {-41, 4}}, color = {0, 70, 70}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{9, 34}, {36, 34}}, color = {0, 70, 70}));
    connect(B1.Out_s[1], S4.In) annotation(
      Line(points = {{-23, 4}, {36, 4}}, color = {0, 70, 70}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{9, -26}, {36, -26}}, color = {0, 70, 70}));
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{9, 64}, {36, 64}}, color = {255, 0, 0}));
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{9, -56}, {36, -56}}, color = {255, 0, 0}));
    S1.P = 101325;
    S1.T = 298.15;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.33, 0.34, 0.33};
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 4;
    S3.F_p[1] = 34;
    S4.F_p[1] = 33;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>One column gives three products: benzene at the top, o-xylene at the bottom, and toluene as a vapour side draw below the feed.</p><p><b>Component System:</b> Benzene, Toluene, o-Xylene<br><b>Thermodynamics:</b> Raoult's law</p><p><b><u>Feed</u></b><br><b>Molar Flow Rate:</b> 100 mol/s<br><b>Mole Fractions:</b> 0.33, 0.34, 0.33<br><b>Pressure:</b> 101325 Pa<br><b>Temperature:</b> 298.15 K</p><p><b><u>Column</u></b><br>20 stages, feed on stage 8, vapour side draw from stage 13, total condenser, 101325 Pa<br><b>Specifications:</b> reflux ratio 4, bottoms 34 mol/s, side draw 33 mol/s</p><p><b><u>Results</u></b></p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th></th><th>Distillate S2</th><th>Side draw S4</th><th>Bottoms S3</th></tr><tr><td>Molar flow, mol/s</td><td>33.00</td><td>33.00</td><td>34.00</td></tr><tr><td>Mole fraction of benzene</td><td>0.974</td><td>0.026</td><td>0.000</td></tr><tr><td>Mole fraction of toluene</td><td>0.026</td><td>0.892</td><td>0.110</td></tr><tr><td>Mole fraction of o-xylene</td><td>0.000</td><td>0.083</td><td>0.890</td></tr></table></body></html>"));
  end DistillationSimulation_Ex6;

  model CondenserWilson "Extension of Cond with Wilson"
    extends OMChemSim.UnitOperations.DistillationColumn.Cond;
    extends OMChemSim.Files.ThermodynamicPackages.Wilson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Cond\">Cond</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.Wilson\">Wilson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.MethanolWater_Wilson\">MethanolWater_Wilson</a>.</span></body></html>"));
  end CondenserWilson;

  model TrayWilson "Extension of DistTray with Wilson"
    extends OMChemSim.UnitOperations.DistillationColumn.DistTray;
    extends OMChemSim.Files.ThermodynamicPackages.Wilson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistTray\">DistTray</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.Wilson\">Wilson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.MethanolWater_Wilson\">MethanolWater_Wilson</a>.</span></body></html>"));
  end TrayWilson;

  model ReboilerWilson "Extension of Reb with Wilson"
    extends OMChemSim.UnitOperations.DistillationColumn.Reb;
    extends OMChemSim.Files.ThermodynamicPackages.Wilson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Reb\">Reb</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.Wilson\">Wilson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.MethanolWater_Wilson\">MethanolWater_Wilson</a>.</span></body></html>"));
  end ReboilerWilson;

  model DistColumnWilson "Distillation column with Wilson"
    extends OMChemSim.UnitOperations.DistillationColumn.DistCol(
    redeclare CondenserWilson condenser(Nc = Nc, C = C),
    redeclare ReboilerWilson reboiler(Nc = Nc, C = C),
    redeclare TrayWilson tray[Nt - 2](each Nc = Nc, each C = C));
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: distillation column whose condenser, trays and reboiler use the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.Wilson\">Wilson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.MethanolWater_Wilson\">MethanolWater_Wilson</a>.</span></body></html>"));
  end DistColumnWilson;

  model MSWilson "Extension of MaterialStream with Wilson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.Wilson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.Wilson\">Wilson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.MethanolWater_Wilson\">MethanolWater_Wilson</a>.</span></body></html>"));
  end MSWilson;

  model MethanolWater_Wilson "Methanol/water separation with the Wilson activity coefficient model"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {meth, wat};
    OMChemSim.Examples.Distillation.DistColumnWilson B1(Nc = Nc, C = C, Nt = 12, Ni = 1, InT_s = {7}, CondType = OMChemSim.Types.CondenserType.Total) annotation(
      Placement(visible = true, transformation(origin = {-26, 0}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSWilson S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSWilson S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, 30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSWilson S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {68, -30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {60, 60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {60, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{-1, 60}, {50, 60}}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{-1, 30}, {46, 30}}));
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{-1, -60}, {50, -60}}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{-1, -30}, {58, -30}}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 2}, {-60, 2}, {-60, 0}, {-51, 0}}));
    S1.P = 101325;
    S1.T = 330;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 1.5;
    S3.F_p[1] = 50;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Methanol/water separation with the Wilson activity coefficient model</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Methanol, Water</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Wilson</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.5, 0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;330 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;12 stages, feed on stage 7, total condenser, reflux ratio 1.5, bottoms 50 mol/s</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The distillate is about 98% methanol at 338.0 K and the bottoms about 2% methanol at 369.5 K. Both products are at their bubble points with the Wilson K-values.</div></body></html>"));
  end MethanolWater_Wilson;

  model CondenserNRTL "Extension of Cond with NRTL"
    extends OMChemSim.UnitOperations.DistillationColumn.Cond;
    extends OMChemSim.Files.ThermodynamicPackages.NRTL;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Cond\">Cond</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.NRTL\">NRTL</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.EthanolWater_NRTL\">EthanolWater_NRTL</a>.</span></body></html>"));
  end CondenserNRTL;

  model TrayNRTL "Extension of DistTray with NRTL"
    extends OMChemSim.UnitOperations.DistillationColumn.DistTray;
    extends OMChemSim.Files.ThermodynamicPackages.NRTL;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistTray\">DistTray</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.NRTL\">NRTL</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.EthanolWater_NRTL\">EthanolWater_NRTL</a>.</span></body></html>"));
  end TrayNRTL;

  model ReboilerNRTL "Extension of Reb with NRTL"
    extends OMChemSim.UnitOperations.DistillationColumn.Reb;
    extends OMChemSim.Files.ThermodynamicPackages.NRTL;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Reb\">Reb</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.NRTL\">NRTL</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.EthanolWater_NRTL\">EthanolWater_NRTL</a>.</span></body></html>"));
  end ReboilerNRTL;

  model DistColumnNRTL "Distillation column with NRTL"
    extends OMChemSim.UnitOperations.DistillationColumn.DistCol(
    redeclare CondenserNRTL condenser(Nc = Nc, C = C),
    redeclare ReboilerNRTL reboiler(Nc = Nc, C = C),
    redeclare TrayNRTL tray[Nt - 2](each Nc = Nc, each C = C));
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: distillation column whose condenser, trays and reboiler use the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.NRTL\">NRTL</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.EthanolWater_NRTL\">EthanolWater_NRTL</a>.</span></body></html>"));
  end DistColumnNRTL;

  model MSNRTL "Extension of MaterialStream with NRTL"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.NRTL;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.NRTL\">NRTL</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.EthanolWater_NRTL\">EthanolWater_NRTL</a>.</span></body></html>"));
  end MSNRTL;

  model EthanolWater_NRTL "Ethanol/water separation towards the azeotrope with NRTL"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    OMChemSim.Examples.Distillation.DistColumnNRTL B1(Nc = Nc, C = C, Nt = 15, Ni = 1, InT_s = {10}, CondType = OMChemSim.Types.CondenserType.Total) annotation(
      Placement(visible = true, transformation(origin = {-26, 0}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSNRTL S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-76, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSNRTL S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {56, 30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSNRTL S3(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {68, -30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {60, 60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {60, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{-1, 60}, {50, 60}}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{-1, 30}, {46, 30}}));
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{-1, -60}, {50, -60}}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{-1, -30}, {58, -30}}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 2}, {-60, 2}, {-60, 0}, {-51, 0}}));
    S1.P = 101325;
    S1.T = 350;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.3, 0.7};
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 3;
    S3.F_p[1] = 70;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Ethanol/water separation towards the azeotrope with NRTL</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Ethanol, Water</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;NRTL</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.3, 0.7</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;350 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;15 stages, feed on stage 10, total condenser, reflux ratio 3, bottoms 70 mol/s</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The distillate is about 81% ethanol at 351.6 K, approaching the azeotrope (about 86% with these NRTL parameters), and the bottoms about 8% ethanol at 361.2 K. Raoult's law would miss the azeotrope and put the reboiler near 370 K.</div></body></html>"));
  end EthanolWater_NRTL;

  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following five problem statement are simulated in this Distillation Column example:</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Problem Statement 1:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toluene</span><div><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a distillation column with 4 stages (including condenser and reboiler) where the feed is entering the 3rd stage. The column is operated at uniform pressure of 101325 Pa and with a partial condenser. The column is specified to have reflux ratio of 2 and bottoms flow rate of 50 mol/s.</span><div><br></div><div><br></div><div><div style=\"font-size: 12px;\"><div><b><u>Problem Statement 2:</u></b></div><div><b><br></b></div><b>Component System:</b>&nbsp;Benzene, Toluene<div style=\"font-size: medium;\"><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a distillation column with 12 stages (including condenser and reboiler) where the feed is entering the 7th stage. The column is operated at uniform pressure of 101325 Pa and with a total condenser. The column is specified to have reflux ratio of 2 and bottoms flow rate of 50 mol/s.</span></div><div style=\"font-size: medium;\"><span style=\"font-size: 12px;\"><br></span></div><div style=\"font-size: medium;\"><span style=\"font-size: 12px;\"><br></span></div><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><b><u>Problem Statement 3:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toluene</span><div><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.3</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.7</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a distillation column with 22 stages (including condenser and reboiler) where the feed is entering the 10th stage. The column is operated at uniform pressure of 101325 Pa and with a total condenser. The column is specified to have reflux ratio of 1.5 and bottoms flow rate of 70 mol/s.</span></div><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b><u>Problem Statement 4:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toluene</span><div><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;96.8 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Benzene):</b>&nbsp;0.3</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Toluene):</b>&nbsp;0.7</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;298.15 K</div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a distillation column with 22 stages (including condenser and reboiler) where the feed is entering the 10th stage. The column is operated at top pressure of 101325 Pa and with a partial condenser. The bottom pressure of the column is 151325 Pa. The column is specified to have reflux ratio of 1.5 and bottoms flow rate of 70 mol/s.</span></div></div><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b><u>Problem Statement 5:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Benzene, Toluene</span><div><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div style=\"font-size: medium;\"><div style=\"font-size: 12px;\"><div><b>Feed Stream 1</b></div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;298.15 K</div><div><br></div><div><div><b>Feed Stream 2</b></div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Benzene):</b>&nbsp;0.5</div><div><b>Mole Fraction (Toluene):</b>&nbsp;0.5</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;298.15 K</div></div></div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a distillation column with 5 stages (including condenser and reboiler) where the feed streams are entering the 3rd and 4th stage. The column is operated at uniform pressure of 101325 Pa and with a total condenser. The column is specified to have reflux ratio of 2 and bottoms flow rate of 50 mol/s.</span></div></div></div></div><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of Distillation Column. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.Distillation.Condenser\">Condenser</a>&nbsp;(Non-executable model):&nbsp;created to extend the condenser along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.Tray\">Tray</a>&nbsp;(Non-executable model):&nbsp;created to extend the tray along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.Reboiler\">Reboiler</a>&nbsp;(Non-executable model):&nbsp;created to extend the reboiler along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistColumn\">DistColumn</a>&nbsp;(Non-executable model):&nbsp;created to extend the Distillation Column along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex1\">DistillationSimulation_Ex1</a>&nbsp;(Executable model for Problem Statement 1):&nbsp;All the components are defined, material stream &amp; Distillation Column specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex2\">DistillationSimulation_Ex2</a>&nbsp;(Executable model for Problem Statement 2): All the components are defined, material stream &amp;&nbsp;Distillation Column&nbsp;specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex3\">DistillationSimulation_Ex3</a>&nbsp;(Executable model for Problem Statement 3): All the components are defined, material stream &amp;&nbsp;Distillation Column&nbsp;specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex4\">DistillationSimulation_Ex4</a>&nbsp;(Executable model for Problem Statement 4): All the components are defined, material stream &amp;&nbsp;Distillation Column&nbsp;specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex5\">DistillationSimulation_Ex5</a>&nbsp;(Executable model for Problem Statement 5): All the components are defined, material stream &amp;&nbsp;Distillation Column&nbsp;specifications are declared, model instances are connected to make the file executable.</li></ol></div></div></div></div><hr><div style=\"font-size: 12px;\"><b>Example with a side draw</b>:</div><div style=\"font-size: 12px;\"><ul><li><a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex6\">DistillationSimulation_Ex6</a>: benzene, toluene and o-xylene as three products of one column</li></ul></div><hr><div style=\"font-size: 12px;\"><b>Examples with non-ideal thermodynamics</b> (each with its own material stream and unit models extended with the property package):</div><div style=\"font-size: 12px;\"><ul><li><a href=\"modelica://OMChemSim.Examples.Distillation.MethanolWater_Wilson\">MethanolWater_Wilson</a>: methanol/water column, Wilson</li><li><a href=\"modelica://OMChemSim.Examples.Distillation.EthanolWater_NRTL\">EthanolWater_NRTL</a>: ethanol/water column towards the azeotrope, NRTL</li></ul></div></body></html>"));

  model CondenserPR "Extension of Cond with Peng-Robinson"
    extends OMChemSim.UnitOperations.DistillationColumn.Cond;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Cond\">Cond</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.PropaneButane_PR\">PropaneButane_PR</a>.</span></body></html>"));
  end CondenserPR;

  model TrayPR "Extension of DistTray with Peng-Robinson"
    extends OMChemSim.UnitOperations.DistillationColumn.DistTray;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistTray\">DistTray</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.PropaneButane_PR\">PropaneButane_PR</a>.</span></body></html>"));
  end TrayPR;

  model ReboilerPR "Extension of Reb with Peng-Robinson"
    extends OMChemSim.UnitOperations.DistillationColumn.Reb;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.Reb\">Reb</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.PropaneButane_PR\">PropaneButane_PR</a>.</span></body></html>"));
  end ReboilerPR;

  model DistColumnPR "Distillation column with Peng-Robinson"
    extends OMChemSim.UnitOperations.DistillationColumn.DistCol(
    redeclare CondenserPR condenser(Nc = Nc, C = C),
    redeclare ReboilerPR reboiler(Nc = Nc, C = C),
    redeclare TrayPR tray[Nt - 2](each Nc = Nc, each C = C));
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: distillation column whose condenser, trays and reboiler use the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.PropaneButane_PR\">PropaneButane_PR</a>.</span></body></html>"));
  end DistColumnPR;

  model MSPR "Extension of MaterialStream with Peng-Robinson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.Distillation.PropaneButane_PR\">PropaneButane_PR</a>.</span></body></html>"));
  end MSPR;

  model PropaneButane_PR "Propane/n-butane separation at 15 bar with the Peng-Robinson equation of state"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {prop, but};
    parameter Real Pcol(unit = "Pa") = 1500000 "Column pressure, also used as the pressure guess";
    OMChemSim.Examples.Distillation.MSPR S1(Nc = Nc, C = C, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {-76, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSPR S2(Nc = Nc, C = C, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {56, 30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSPR S3(Nc = Nc, C = C, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {68, -30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.DistColumnPR B1(Nc = Nc, C = C, Nt = 10, Ni = 1, InT_s = {5}, CondType = OMChemSim.Types.CondenserType.Total, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {-26, 0}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {60, 60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {60, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{-1, 60}, {50, 60}}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{-1, 30}, {46, 30}}));
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{-1, -60}, {50, -60}}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{-1, -30}, {58, -30}}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 2}, {-60, 2}, {-60, 0}, {-51, 0}}));
    S1.P = Pcol;
    S1.T = 320;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 50;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Propane/n-butane separation at 15 bar with the Peng-Robinson equation of state</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Propane, n-Butane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Peng-Robinson</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.5, 0.5</div><div><b>Pressure:</b>&nbsp;1500000 Pa</div><div><b>Temperature:</b>&nbsp;320 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;10 stages, feed on stage 5, total condenser, reflux ratio 2, bottoms 50 mol/s</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Starting values:</b>&nbsp;the pressure guess Pg of the column is set to the column pressure (here also that of the streams, which is not necessary). From the default (101325 Pa) the solver starts about 80 K too cold; the column then solves much more slowly or not at all.</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The distillate is about 90% propane at 320.8 K and the bottoms about 10% propane at 364.7 K.</div></body></html>"));
  end PropaneButane_PR;

  model LightHydrocarbons_PR "Four light hydrocarbons in a 15-stage column at 16 bar with the Peng-Robinson equation of state"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter data.Npentane pent;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {eth, prop, but, pent};
    parameter Real zfeed[Nc] = {0.1, 0.3, 0.4, 0.2} "Feed composition, also used as the composition guess";
    parameter Real Pcol(unit = "Pa") = 1600000 "Column pressure, also used as the pressure guess";
    OMChemSim.Examples.Distillation.MSPR S1(Nc = Nc, C = C, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {-76, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSPR S2(Nc = Nc, C = C, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {56, 30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.MSPR S3(Nc = Nc, C = C, Pg = Pcol) annotation(
      Placement(visible = true, transformation(origin = {68, -30}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.Distillation.DistColumnPR B1(Nc = Nc, C = C, Nt = 15, Ni = 1, InT_s = {8}, CondType = OMChemSim.Types.CondenserType.Total, Pg = Pcol, Fg = 100, zguess = zfeed, DFguess = 0.4) annotation(
      Placement(visible = true, transformation(origin = {-26, 0}, extent = {{-25, -60}, {25, 60}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E1 annotation(
      Placement(visible = true, transformation(origin = {60, 60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Streams.EnergyStream E2 annotation(
      Placement(visible = true, transformation(origin = {60, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Cduty, E1.In) annotation(
      Line(points = {{-1, 60}, {50, 60}}));
    connect(B1.Dist, S2.In) annotation(
      Line(points = {{-1, 30}, {46, 30}}));
    connect(B1.Rduty, E2.In) annotation(
      Line(points = {{-1, -60}, {50, -60}}));
    connect(B1.Bot, S3.In) annotation(
      Line(points = {{-1, -30}, {58, -30}}));
    connect(S1.Out, B1.In_s[1]) annotation(
      Line(points = {{-66, 2}, {-60, 2}, {-60, 0}, {-51, 0}}));
    S1.P = Pcol;
    S1.T = 330;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = zfeed;
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 60;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\"><b>Separation of ethane and propane from n-butane and n-pentane at 16 bar with the Peng-Robinson equation of state</b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Ethane, Propane, n-Butane, n-Pentane</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Peng-Robinson</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fractions:</b>&nbsp;0.1, 0.3, 0.4, 0.2</div><div><b>Pressure:</b>&nbsp;1600000 Pa</div><div><b>Temperature:</b>&nbsp;330 K</div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Specification:</b>&nbsp;15 stages, feed on stage 8, total condenser, reflux ratio 2, bottoms 60 mol/s</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Starting values:</b>&nbsp;the column calculates an approximate profile of all stages and starts from it. The guesses for it are the column pressure (Pg), the feed flow (Fg) and composition (zguess) and the distillate-to-feed ratio (DFguess); the reflux ratio guess RRguess is left at its default, 2.</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">The distillate contains 25% ethane, 70.4% propane and 4.6% n-butane at 299.2 K; the bottoms contain 3.1% propane, 63.6% n-butane and 33.3% n-pentane at 384.6 K.</div></body></html>"));
  end LightHydrocarbons_PR;
end Distillation;