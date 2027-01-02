within OMChemSim.Examples;

package EquilibriumReactor "Example of Simulating an Equilibrium Reactor"

extends Modelica.Icons.ExamplesPackage;

model MS "Extension of Material Stream with Raoult's Law"
  extends OMChemSim.Streams.MaterialStream;
  extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package CR to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.EquilibriumReactor.EqReactorSimulation_Ex1\">EqReactorSimulation_Ex1</a>&nbsp;&amp;&nbsp;<a href=\"modelica://OMChemSim.Examples.EquilibriumReactor.EqReactorSimulation_Ex2\">EqReactorSimulation_Ex2</a>&nbsp;models to create the required number of instances of the material stream model.</div></body></html>"));
end MS;

model EqReactorSimulation_Ex1 "Calculation of reaction conversion from equilibrium constant during production of Methanol by reacting Hydrogen and Carbonmonoxide in an Equilibrium Reactor"
  extends Modelica.Icons.Example;
  import data = OMChemSim.Files.ChemsepDatabase;
  parameter data.Hydrogen hyd;
  parameter data.Carbonmonoxide com;
  parameter data.Methanol meth;
  
  parameter Integer Nc = 3;
  parameter data.GeneralProperties C[Nc] = {hyd,com,meth};
 OMChemSim.Examples.EquilibriumReactor.MS S1(Nc = Nc, C = C) annotation(
    Placement(visible = true, transformation(origin = {-108, 46}, extent = {{-20, -20}, {20, 20}}, rotation = 0)));
  OMChemSim.Examples.EquilibriumReactor.MS S2(Nc = Nc, C = C) annotation(
    Placement(visible = true, transformation(origin = {88, -46}, extent = {{-20, -20}, {20, 20}}, rotation = 0)));
  OMChemSim.UnitOperations.EquilibriumReactor B1(KBasis = OMChemSim.Types.EquilibriumBasis.Activity,C = C, Coef_cr = {{-2}, {-1}, {1}}, Kg = {0.5}, OperatingMode = OMChemSim.Types.ReactorMode.Isothermal, Nc = Nc, ReactingPhase = OMChemSim.Types.ReactionPhase.Vapour) annotation(
    Placement(visible = true, transformation(origin = {-2, 10}, extent = {{28, 28}, {-28, -28}}, rotation = 180)));

  equation
 S1.T = 366.5;
 S1.P = 101325;
 S1.F_p[1] = 27.7778;
 S1.x_pc[1, :] = {0.667, 0.333, 0};
 connect(S1.Out, B1.In) annotation(
      Line(points = {{-88, 46}, {-30, 46}, {-30, 10}, {-30, 10}}, color = {0, 70, 70}));
 connect(B1.Out, S2.In) annotation(
      Line(points = {{26, 10}, {28, 10}, {28, -46}, {68, -46}, {68, -46}}, color = {0, 70, 70}));
  annotation(
    experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
    Icon(coordinateSystem(initialScale = 0)),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Equilibrium Reactor example where all the components are defined, material stream, equilibirum reactor &amp; equilibrium reaction specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.EquilibriumReactor\" style=\"font-size: 12px;\">EquilibriumReactor</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><div><br></div><div><b>Molar Flow Rate:</b>&nbsp;27.7778 mol/s</div><div><b>Mole Fraction (Hydrogen):</b>&nbsp;0</div><div><b>Mole Fraction (Carbon Monoxide):</b>&nbsp;0</div><div><b>Mole Fraction (Methanol):</b>&nbsp;0</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;366.5 K</div><div><br></div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Reaction</b></div><div style=\"font-size: 12px;\">2 Hydrogen + Carbon Monoxide ----&gt; Methanol</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Equilibrium Reactor Specification:</b> Equilibrium Constant:&nbsp;0.5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;<span class=\"Apple-tab-span\" style=\"white-space: pre;\">		</span>&nbsp; &nbsp;&nbsp;Operation Mode: Isothermal</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">						</span>&nbsp; &nbsp; Reaction Basis: Activity</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">						</span>&nbsp; &nbsp;&nbsp;Reaction Phase: Vapour</span></div></body></html>"));
end EqReactorSimulation_Ex1;

model EqReactorSimulation_Ex2 "Calculation of reaction conversion from equilibrium constant during production of Ethyl acetate by reacting Ethanol and Acetic Acid in an Equilibrium Reactor"
   extends Modelica.Icons.Example;
  import data = OMChemSim.Files.ChemsepDatabase;
  parameter data.Ethanol eth;
  parameter data.Aceticacid acid;
  parameter data.Water wat;
  parameter data.Ethylacetate eac;
  parameter Integer Nc = 4;
  parameter data.GeneralProperties C[Nc] = {eth, acid, wat, eac};
  OMChemSim.Examples.EquilibriumReactor .MS S1(Nc = Nc, C = C) annotation(
    Placement(visible = true, transformation(origin = {-118, 48}, extent = {{-20, -20}, {20, 20}}, rotation = 0)));
  OMChemSim.Examples.EquilibriumReactor .MS S2(Nc = Nc, C = C) annotation(
    Placement(visible = true, transformation(origin = {88, -46}, extent = {{-20, -20}, {20, 20}}, rotation = 0)));
  OMChemSim.UnitOperations.EquilibriumReactor B1(C = C, Nc = Nc, OperatingMode = OMChemSim.Types.ReactorMode.Adiabatic, KBasis = OMChemSim.Types.EquilibriumBasis.PartialPressure, ReactingPhase = OMChemSim.Types.ReactionPhase.Vapour) annotation(
    Placement(visible = true, transformation(origin = {-4, 10}, extent = {{28, 28}, {-28, -28}}, rotation = 180)));
  equation
  S1.T = 343.15;
  S1.P = 101325;
  S1.F_p[1] = 10;
  S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
  connect(S1.Out, B1.In) annotation(
      Line(points = {{-98, 48}, {-32, 48}, {-32, 10}, {-32, 10}}, color = {0, 70, 70}));
  connect(B1.Out, S2.In) annotation(
      Line(points = {{24, 10}, {24, 10}, {24, -46}, {68, -46}, {68, -46}}, color = {0, 70, 70}));

annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the Equilibrium Reactor example where all the components are defined, material stream, equilibirum reactor &amp; equilibrium reaction specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.EquilibriumReactor\" style=\"font-size: 12px;\">EquilibriumReactor</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><div><br></div><div><div><b>Molar Flow Rate:</b>&nbsp;10 mol/s</div><div><b>Mole Fraction (Ethanol):</b>&nbsp;0.5</div><div><b>Mole Fraction (Acetic Acid):</b>&nbsp;0.5</div><div><b>Mole Fraction (Water):</b>&nbsp;0</div><div><b>Mole Fraction (Ethyl Acetate):</b>&nbsp;0</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;343.15 K</div></div><div><br></div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Reaction</b></div><div style=\"font-size: 12px;\">Ethanol + Acetic Acid -------&gt; Ethyl Acetate + Water</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>Equilibrium Reactor Specification:</b> Equilibrium Constant:&nbsp;0.5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">				</span>&nbsp;<span class=\"Apple-tab-span\" style=\"white-space: pre;\">		</span>&nbsp; &nbsp;&nbsp;Operation Mode: Adiabatic&nbsp;</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">						</span>&nbsp; &nbsp; Reaction Basis: Partial Pressure</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">						</span>&nbsp; &nbsp;&nbsp;Reaction Phase: Vapour</span></div></div></body></html>"));
      end EqReactorSimulation_Ex2;
  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following two problem statement are simulated in this <b>Equilibrium Reactor</b>&nbsp;examples:</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Problem Statement 1:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\"> Hydrogen, Carbon Monoxide, Methanol</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;27.7778 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Hydrogen):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Carbon Monoxide):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methanol):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;366.5 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate an equilibrium reactor where Hydrogen reacts with Carbon Monoxide to form Methanol. The equilibirum constant is considered to be 0.5 and is defined on the basis of activity. Assume the reactor to be operated isothermally and the reaction to be taking place in vapor phase.</span><div><br></div><div><br></div><div><div style=\"font-size: 12px;\"><b><u>Problem Statement 2:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Ethanol, Acetic Acid, Water, Ethyl Acetate</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;10 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethanol):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Acetic Acid):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethyl Acetate):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;343.15 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate an equilibrium reactor where Ethanol reacts with Acetic Acid to form Ethyl Acetate and Water. The equilibirum constant is considered to be 0.5 and is defined on the basis of partial pressure. Assume the reactor to be operated adiabatically and the reaction to be taking place in vapor phase.</span><br><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of an Equilibirum Reactor. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.EquilibriumReactor.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.EquilibriumReactor.EqReactorSimulation_Ex1\">EqReactorSimulation_Ex1</a>&nbsp;(Executable model for Problem Statement 1):&nbsp;All the components are defined, material stream &amp; equilibrium reactor specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.EquilibriumReactor.EqReactorSimulation_Ex2\">EqReactorSimulation_Ex2</a>&nbsp;(Executable model for Problem Statement 2): All the components are defined, material stream &amp; equilibrium reactor specifications are declared, model instances are connected to make the file executable.</li></ol></div></div></div></body></html>"));


end EquilibriumReactor;
