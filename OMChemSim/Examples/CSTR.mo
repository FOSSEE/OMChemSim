within OMChemSim.Examples;

package CSTR "Example of Simulating a Continuous Stirred Tank Reactor"
  extends Modelica.Icons.ExamplesPackage;

  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
    annotation(
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is a non-executable model is created inside the package CSTR to extend the&nbsp;</span><a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a><span style=\"font-size: 12px;\">&nbsp;model along with the necessary property method from&nbsp;</span>ThermodynamicPackages<span style=\"font-size: 12px;\">&nbsp;which is&nbsp;</span><a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a><span style=\"font-size: 12px;\">&nbsp;in this case.</span><div><span style=\"font-size: 12px;\"><br></span></div><div>It will be instantiated in the&nbsp;<a href=\"modelica://OMChemSim.Examples.CSTR.CSTRSimulation_Ex1\">CSTRSimulation_Ex1</a>&nbsp;&amp;&nbsp;<a href=\"modelica://OMChemSim.Examples.CSTR.CSTRSimulation_Ex2\">CSTRSimulation_Ex2</a>&nbsp;models to create the required number of instances of the material stream model.</div></body></html>"));
  end MS;

  model CSTRSimulation_Ex1 "Calculation of reaction conversion from given kinetics during production of Ethylene Glycol by reacting Ethylene Oxide and Water in a CSTR"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide e;
    parameter data.Water w;
    parameter data.Ethyleneglycol eg;
    parameter data.GeneralProperties C[Nc] = {e, w, eg};
    parameter Integer Nc = 3;
    OMChemSim.UnitOperations.CSTR B1(C = C, OperatingMode = OMChemSim.Types.ReactorMode.OutletTemperature, Nc = Nc, Pdel = 0, ReactingPhase = OMChemSim.Types.ReactionPhase.Mixture, Tdef = 350, V = 1) annotation(
      Placement(visible = true, transformation(origin = {1, -1}, extent = {{-17, -17}, {17, 17}}, rotation = 0)));
    OMChemSim.Examples.CSTR.MS S1(C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CSTR.MS S2(C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {54, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  equation
    connect(B1.Out, S2.In) annotation(
        Line(points = {{18, -1}, {44, -1}, {44, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
        Line(points = {{-40, 0}, {-16, 0}, {-16, -1}}, color = {0, 70, 70}));
    S1.T = 320;
    S1.P = 101325;
    S1.x_pc[1, :] = {0.4, 0.6, 0};
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the CSTR example where all the components are defined, material stream, CSTR &amp; kinetic reaction specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.</span><span style=\"font-size: 12px;\">&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.CSTR\" style=\"font-size: 12px;\">CSTR</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><div><br></div><div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Ethylene Oxide):</b>&nbsp;0.4</div><div><b>Mole Fraction (Water):</b>&nbsp;0.6</div><div><b>Mole Fraction (Ethylene Glycol):</b>&nbsp;0</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;320 K</div></div><div><br></div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Reaction</b></div><div style=\"font-size: 12px;\">Ethylene Oxide + Water ----&gt; Ethylene Glycol</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>CSTR Specification:</b>&nbsp; Reactor Volume: 1 m3</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">			</span>&nbsp; &nbsp; &nbsp; &nbsp;Reactor Outlet Temperature: 350 K</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">			</span>&nbsp; &nbsp; &nbsp; &nbsp;Rate Constant: 0.5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space:pre\">			</span>&nbsp; &nbsp; &nbsp; &nbsp;Reaction Order: 1 (Ethylene Oxide)</span></div></body></html>"));
  end CSTRSimulation_Ex1;

  model CSTRSimulation_Ex2 "Calculation of reaction conversion from given kinetics during production of Methyl Acetate and Water by reacting Methanol and Acetic Acid in a CSTR"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Aceticacid aca;
    parameter data.Methanol meth;
    parameter data.Methylacetate mea;
    parameter data.Water wat;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};
    parameter Integer Nc = 4;
    OMChemSim.Examples.CSTR.MS S1(C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-62, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CSTR.MS S2(C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {54, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.CSTR B1(Af_r = {0.2}, BC_r = {1}, C = C, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = OMChemSim.Types.ReactorMode.OutletTemperature, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = OMChemSim.Types.ReactionPhase.Vapour, Tdef = 360, V = 10) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-20, -20}, {20, 20}}, rotation = 0)));
  equation
    connect(B1.Out, S2.In) annotation(
      Line(points = {{20, 0}, {44, 0}, {44, 0}, {44, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-52, 0}, {-20, 0}, {-20, 0}, {-20, 0}}, color = {0, 70, 70}));
    S1.T = 360;
    S1.P = 101325;
    S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
    S1.F_p[1] = 100;
  annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><span style=\"font-size: 12px;\">This is an executable model to simualate the CSTR example where all the components are defined, material stream, CSTR &amp; kinetic reaction specifications are declared, model instances are connected</span><span style=\"font-size: 12px;\">.</span><span style=\"font-size: 12px;\">&nbsp;</span><a href=\"modelica://OMChemSim.UnitOperations.CSTR\" style=\"font-size: 12px;\">CSTR</a><span style=\"font-size: 12px;\">&nbsp;model from the UnitOperations package has been instantiated here.</span><div><br><div><span style=\"font-size: 12px;\"><br></span></div><div><div style=\"font-size: 12px;\"><b>Material Stream Information</b></div><div style=\"font-size: 12px;\"><div><br></div><div><div><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div><b>Mole Fraction (Methanol):</b>&nbsp;0.5</div><div><b>Mole Fraction (Acetic Acid):</b>&nbsp;0.5</div><div><b>Mole Fraction (Water):</b>&nbsp;0</div><div><b>Mole Fraction (Methyl Acetate):</b>&nbsp;0</div><div><b>Pressure:</b>&nbsp;101325 Pa</div><div><b>Temperature:</b>&nbsp;360 K</div></div><div><br></div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Reaction</b></div><div style=\"font-size: 12px;\">Methanol + Acetic Acid ----&gt; Methyl Acetate + Water</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\"><b>CSTR Specification:</b>&nbsp; Reactor Volume: 10 m3</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">			</span>&nbsp; &nbsp; &nbsp; &nbsp;Reactor Outlet Temperature: 360 K</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">			</span>&nbsp; &nbsp; &nbsp; &nbsp;Rate Constant: 0.5</span></div><div><span style=\"font-size: 12px;\"><span class=\"Apple-tab-span\" style=\"white-space: pre;\">			</span>&nbsp; &nbsp; &nbsp; &nbsp;Reaction Order: 1 (Acetic Acid)</span></div></div></body></html>"));
      end CSTRSimulation_Ex2;

  model CSTRSimulation_Ex3 "Two reactions, one of them reversible: esterification of Acetic Acid with Methanol, with Methanol dehydrating to Dimethyl Ether as a side reaction"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Aceticacid aca;
    parameter data.Methanol meth;
    parameter data.Methylacetate mea;
    parameter data.Water wat;
    parameter data.Dimethylether dme;
    parameter Integer Nc = 5;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat, dme};
    OMChemSim.Examples.CSTR.MS S1(C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-62, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.CSTR.MS S2(C = C, Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {54, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    //Reactions in the columns of Coef_cr, DO_cr and RO_cr, components in the rows:
    //1: acetic acid + methanol <=> methyl acetate + water, r = kf C_acid C_methanol - kb C_acetate C_water
    //2: 2 methanol -> dimethyl ether + water, r = k C_methanol (methanol converted)
    OMChemSim.UnitOperations.CSTR B1(C = C, Nc = Nc, Nr = 2, BC_r = {1, 2}, Coef_cr = {{-1, 0}, {-1, -2}, {1, 0}, {1, 1}, {0, 1}}, DO_cr = {{1, 0}, {1, 1}, {0, 0}, {0, 0}, {0, 0}}, RO_cr = {{0, 0}, {0, 0}, {1, 0}, {1, 0}, {0, 0}}, Af_r = {48, 1e8}, Ef_r = {50000, 80000}, Ab_r = {9, 0}, Eb_r = {50000, 0}, OperatingMode = OMChemSim.Types.ReactorMode.OutletTemperature, ReactingPhase = OMChemSim.Types.ReactionPhase.Liquid, Tdef = 350, Pdel = 0, V = 2) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-20, -20}, {20, 20}}, rotation = 0)));
  equation
    connect(B1.Out, S2.In) annotation(
      Line(points = {{20, 0}, {44, 0}}, color = {0, 70, 70}));
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-52, 0}, {-20, 0}}, color = {0, 70, 70}));
    S1.T = 320;
    S1.P = 1e6;
    S1.x_pc[1, :] = {0.4, 0.6, 0, 0, 0};
    S1.F_p[1] = 100;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Executable model of a <a href=\"modelica://OMChemSim.UnitOperations.CSTR\">CSTR</a> with two reactions in the liquid phase, the first of them reversible. The problem statement is given in the documentation of the package <a href=\"modelica://OMChemSim.Examples.CSTR\">CSTR</a>. The kinetic constants are illustrative, not measured.</p><p>Each reaction is a column of the matrices of stoichiometric coefficients and orders. Set <b>OperatingMode</b> to Adiabatic to see the heats of both reactions act together; give <b>Tguess</b> = 350 K then.</p></body></html>"));
  end CSTRSimulation_Ex3;

  annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">Following three problem statements are simulated in this CSTR example:</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Problem Statement 1:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Ethylene Oxide, Water, Ethylene Glycol</span><div><b style=\"font-size: 12px;\">Thermodynamics:</b><span style=\"font-size: 12px;\">&nbsp;Raoult's Law</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethylene Oxide):</b>&nbsp;0.4</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0.6</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Ethylene Glycol):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;320 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a continuous stirred tank reactor where Ethylene Oxide reacts with Water to form Ethylene Glycol. The reactor volume is 1 m3 and assumed to operate at 350 K. The reaction is first order with respect to ethylene oxide and the rate constant is 0.5.</span><div><br></div><div><br></div><div><div style=\"font-size: 12px;\"><b><u>Problem Statement 2:</u></b></div><div style=\"font-size: 12px;\"><b><br></b></div><b style=\"font-size: 12px;\">Component System:</b><span style=\"font-size: 12px;\">&nbsp;Methanol, Acetic Acid, Water, Methyl Acetate</span><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Material Stream Information</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Molar Flow Rate:</b>&nbsp;100 mol/s</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methanol):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Acetic Acid):</b>&nbsp;0.5</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Water):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Mole Fraction (Methyl Acetate):</b>&nbsp;0</div><div style=\"font-size: 12px;\"><b>Pressure:</b>&nbsp;101325 Pa</div><div style=\"font-size: 12px;\"><b>Temperature:</b>&nbsp;360 K</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a continuous stirred tank reactor where Methanol reacts with Acetic Acid to form Methyl Acetate and Water.The reactor volume is 10 m3 and assumed to operate at 360 K. The reaction is assumed to be first order w.r.t acetic acid and the rate constant is 0.2 1/s.</span><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b><u>Problem Statement 3:</u></b></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Component System:</b>&nbsp;Acetic Acid, Methanol, Methyl Acetate, Water, Dimethyl Ether</div><div style=\"font-size: 12px;\"><b>Thermodynamics:</b>&nbsp;Raoult's Law</div><div style=\"font-size: 12px;\"><b>Feed:</b>&nbsp;100 mol/s, 40 mol% acetic acid and 60 mol% methanol, 320 K, 10 bar</div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">Simulate a 2 m3 continuous stirred tank reactor at 350 K with two reactions in the liquid phase: the reversible esterification acetic acid + methanol &hArr; methyl acetate + water, with rate 48 exp(-50000/RT) C<sub>acid</sub> C<sub>methanol</sub> - 9 exp(-50000/RT) C<sub>acetate</sub> C<sub>water</sub>, and the side reaction 2 methanol &rarr; dimethyl ether + water, which converts methanol at the rate 1e8 exp(-80000/RT) C<sub>methanol</sub> (rates in mol/(m3.s), concentrations in mol/m3, activation energies in J/mol).</span><br><hr><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\">This package is created to demnostrate the simualtion of a CSTR. Following models are created inside the package:</span></div><div><div style=\"font-size: 12px;\"><ol><li><a href=\"modelica://OMChemSim.Examples.CSTR.MS\">MS</a>&nbsp;(Non-executable model):&nbsp;created to extend the material stream along with the necessary thermodynamic package.</li><li><a href=\"modelica://OMChemSim.Examples.CSTR.CSTRSimulation_Ex1\">CSTRSimulation_Ex1</a>&nbsp;(Executable model for Problem Statement 1):&nbsp;All the components are defined, material stream &amp; CSTR specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.CSTR.CSTRSimulation_Ex2\">CSTRSimulation_Ex2</a>&nbsp;(Executable model for Problem Statement 2): All the components are defined, material stream &amp; CSTR specifications are declared, model instances are connected to make the file executable.</li><li><a href=\"modelica://OMChemSim.Examples.CSTR.CSTRSimulation_Ex3\">CSTRSimulation_Ex3</a>&nbsp;(Executable model for Problem Statement 3): two reactions, one of them reversible.</li></ol></div></div></div></div></body></html>"));
end CSTR;
