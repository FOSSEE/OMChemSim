within Simulator.UnitOperations;

model CompoundSeparator
  extends Simulator.Files.Icons.CompoundSeparator;
    parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Separator Specifications", group = "Component Parameters"));
   parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Separator Specifications", group = "Component Parameters"));
    parameter Integer SepStrm(min = 1, max = 2) "Specified Stream" annotation(
    Dialog(tab = "Separator Specifications", group = "Separator Parameters"));

  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xguess) "Inlet stream component mole fraction";
  Real Fin(unit = "mol/s", min = 0, start = 100) "Inlet stream molar flow";
  Real Fin_c[Nc](each unit = "mol/s", each min = 0, each start = Fg) "Inlet stream compound molar flow";
  Real Fmin_c[Nc](each unit = "g/s", each min = 0, each start =Fg) "Inlet stream compound mass flow (molar flow x molecular weight in kg/kmol, so g/s)";
  Real Hin(unit = "kJ/kmol", start=Htotg) "Inlet mixture molar enthalpy";
  
  Real Q "energy required";
  Real SepVal_c[Nc] "Separation factor value: molar flow in mol/s (Molar_Flow), mass flow in g/s (Mass_Flow) or percent of the inlet flow (the _Percent options)";
  constant Real OneMolar(final unit = "mol/s") = 1 "Unit of SepVal_c for a molar flow";
  constant Real OneMass(final unit = "g/s") = 1 "Unit of SepVal_c for a mass flow";
 
  Real Pout_s[2](each unit = "Pa", each min = 0, start={Pg,Pg}) "Outlet stream pressure";
  Real Tout_s[2](each unit = "K", each min = 0, start={Tg,Tg}) "Outlet stream temperature";
  Real xout_sc[2, Nc](each unit = "1", each min = 0, each max = 1,start = fill(xg,2))  "Component mole fraction at outlet stream";
  Real Fout_s[2](each unit = "mol/s", each min = 0,  start = {Fg,Fg}) "Outlet stream molar flow";
  Real Fout_sc[2, Nc](each unit = "mol/s", each min = 0, each start = Fg) "Outlet compounds molar flow";
  Real Fmout_sc[2, Nc](each unit = "g/s", each min = 0, each start = Fg) "Outlet compound mass flow (molar flow x molecular weight in kg/kmol, so g/s)";
  Real Hout_s[2](each unit = "kJ/kmol", start={Hvapg,Hliqg}) "Outlet mixture molar enthalpy";
 
  parameter Simulator.Types.SeparationSpec SepSpec_c[Nc] = fill(Simulator.Types.SeparationSpec.MolarFlow, Nc) "How SepVal_c is given for each component: molar flow, mass flow, or percent of inlet molar or mass flow, in the specified outlet SepStrm" annotation(
    Dialog(tab = "Separator Specifications", group = "Separator Parameters"));
  parameter String SepFact_c[Nc] = fill("", Nc) "Deprecated, removed in version 3.0: use SepSpec_c. If set, it overrides SepSpec_c: ''Molar_Flow'', ''Mass_Flow'', ''Inlet_Molar_Flow_Percent'', ''Inlet_Mass_Flow_Percent'' for each component; an empty entry leaves that component to SepSpec_c" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.SeparationSpec SepSpec_c_used[Nc] = {(if SepFact_c[i] == "Molar_Flow" then Simulator.Types.SeparationSpec.MolarFlow elseif SepFact_c[i] == "Mass_Flow" then Simulator.Types.SeparationSpec.MassFlow elseif SepFact_c[i] == "Inlet_Molar_Flow_Percent" then Simulator.Types.SeparationSpec.InletMolarPercent elseif SepFact_c[i] == "Inlet_Mass_Flow_Percent" then Simulator.Types.SeparationSpec.InletMassPercent else SepSpec_c[i]) for i in 1:Nc} "SepSpec_c, or the value given by the deprecated SepFact_c" annotation(Evaluate = true);
public
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out1(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 70}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 80}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {0, -100}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -130}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out2(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, -70}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, -80}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  
  extends GuessModels.InitialGuess;
protected
  function Remainder "Flow of a component that is left for the other outlet"
    //A function and not a plain difference: if everything goes to one outlet, the compiler would otherwise replace the flow of the
    //other outlet by the constant 0, and a stream whose flow is a constant 0 cannot be compiled
    input Real Fin;
    input Real Fspec;
    output Real F;
  algorithm
    F := Fin - Fspec;
    annotation(Inline = false);
  end Remainder;
  
equation
  for i in 1:Nc loop
    assert(SepFact_c[i] == "" or SepFact_c[i] == "Molar_Flow" or SepFact_c[i] == "Mass_Flow" or SepFact_c[i] == "Inlet_Molar_Flow_Percent" or SepFact_c[i] == "Inlet_Mass_Flow_Percent", "Compound separator: SepFact_c[" + String(i) + "] = \"" + SepFact_c[i] + "\" is not one of \"Molar_Flow\", \"Mass_Flow\", \"Inlet_Molar_Flow_Percent\", \"Inlet_Mass_Flow_Percent\". Better: leave SepFact_c empty and set SepSpec_c = Simulator.Types.SeparationSpec.MolarFlow, MassFlow, InletMolarPercent or InletMassPercent.");
  end for;
// Connector equation
  In.P = Pin;
  In.T = Tin;
  In.F  = Fin;
  In.x_pc[1, :] = xin_c[:];
  In.H = Hin;
  Out1.P = Pout_s[1];
  Out1.T = Tout_s[1];
  Out1.F = Fout_s[1];
  Out1.x_pc[1, :] = xout_sc[1, :];
  Out1.H = Hout_s[1];
  Out2.F = Fout_s[2];
  Out2.x_pc[1, :] = xout_sc[2, :];
  Out2.H = Hout_s[2];
  Out2.P = Pout_s[2];
  Out2.T = Tout_s[2];
  En.Q = Q;
// Pressure and temperature equations
  Pout_s[1] = Pin;
  Pout_s[2] = Pin;
  Tout_s[1] = Tin;
  Tout_s[2] = Tin;
//Component flows of the inlet
  Fin_c = xin_c .* Fin;
  Fmin_c = Fin_c .* C[:].MW;
//Component flows of the specified outlet, and by balance those of the other one
  for i in 1:Nc loop
    if SepSpec_c_used[i] == Simulator.Types.SeparationSpec.MolarFlow then
      Fout_sc[SepStrm, i] = SepVal_c[i] * OneMolar;
    elseif SepSpec_c_used[i] == Simulator.Types.SeparationSpec.MassFlow then
      Fout_sc[SepStrm, i] = SepVal_c[i] * OneMass / C[i].MW;
    else
//The percentage is the same for the molar and the mass flow of a component
      Fout_sc[SepStrm, i] = SepVal_c[i] * Fin_c[i] / 100;
    end if;
    Fout_sc[3 - SepStrm, i] = Remainder(Fin_c[i], Fout_sc[SepStrm, i]);
    assert(Fout_sc[SepStrm, i] >= -1e-6 * Fin and Fout_sc[SepStrm, i] <= Fin_c[i] + 1e-6 * Fin, "Compound separator: SepVal_c[" + String(i) + "] = " + String(SepVal_c[i]) + " sends " + String(Fout_sc[SepStrm, i]) + " mol/s of " + C[i].name + " to outlet " + String(SepStrm) + ", but the inlet contains " + String(Fin_c[i]) + " mol/s. The value must lie between 0 and the flow in the inlet (100 for a percentage).");
  end for;
//Total flows and mole fractions of the outlets. An outlet without flow gets the composition of the inlet
  for i in 1:2 loop
    Fout_s[i] = sum(Fout_sc[i, :]);
    Fmout_sc[i, :] = Fout_sc[i, :] .* C[:].MW;
    for k in 1:Nc loop
      xout_sc[i, k] = if Fout_s[i] > 1e-12 * Fin then Fout_sc[i, k] / Fout_s[i] else xin_c[k];
    end for;
  end for;
//Energy balance
  Q = sum(Hout_s .* Fout_s) - Fin * Hin;

annotation(
    Icon(coordinateSystem(extent = {{-100, -200}, {100, 200}})),
    Diagram(coordinateSystem(extent = {{-100, -200}, {100, 200}})),
    __OpenModelica_commandLineOptions = "",
 Documentation(info = "<html><head></head><body>The <b>Compound Separator</b> is used to simulate the separation process of a material stream bases on mass balance<div><br></div><div><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The compound separator model have following connection ports:</span></div><div><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Three Material Streams:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">two outlet streams</span></li></ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">One Energy Stream:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">heat added</span></li></ul></ol></div></div><div><br></div><div>Following calculation parameters must be provided to the compound separator:</div><div><ol><li>Specified Stream (<b>SepStrm</b>)</li><li>Separation Specification of each component (<b>SepSpec_c</b>)</li></ol><div>Among the above variables, <b>SepStrm</b> has been declared of type&nbsp;<i>parameter Real&nbsp;</i>and <b>SepSpec_c</b> is an array, one value per component, of type <a href=\"modelica://Simulator.Types.SeparationSpec\">Simulator.Types.SeparationSpec</a> (default MolarFlow for every component):</span></div><div style=\"orphans: 2; widows: 2;\"><ol><li style=\"font-size: 12px;\"><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\"><b>MolarFlow</b>: All the outlet streams are to be calculated depending on the specified molar flow of component in the specified stream</span></font></li><li style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\"><b>MassFlow</b>:&nbsp;</span><span style=\"font-size: 13px; font-family: Arial, Helvetica, sans-serif;\">All the outlet streams are to be calculated depending on the specified mass flow of component in the specified stream</span></li><li style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\"><b>InletMolarPercent</b>:&nbsp;</span><span style=\"font-size: 13px; font-family: Arial, Helvetica, sans-serif;\">All the outlet streams are to be calculated depending on the specified percentage of inlet molar flow of component in the specified stream</span></li><li style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\"><b>InletMassPercent</b>:&nbsp;</span><span style=\"font-size: 13px; font-family: Arial, Helvetica, sans-serif;\">All the outlet streams are to be calculated depending on the&nbsp;specified percentage of inlet mass flow of component&nbsp;in the specified stream</span></li></ol><p>The older text option <b>SepFact_c</b> (one of <i>\"Molar_Flow\"</i>, <i>\"Mass_Flow\"</i>, <i>\"Inlet_Molar_Flow_Percent\"</i> or <i>\"Inlet_Mass_Flow_Percent\"</i> for each component) still works in version 2.x and overrides SepSpec_c for each component where it is not empty; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p></div><div><br></div><div>During simulation, their values can specified directly under <b>Separator Specifications</b> by double clicking on the compound separator model instance.</div><div><br></div><div><br></div><div>For the selected separation factor, its value has to be specified through another variable Separation Factor Value (<b>SepVal_c</b>). It is declared of type <i>Real.</i></div><div><div>During simulation, its value need to be defined in the equation section.</div><div><br></div><div>Each value must lie between 0 and the flow of the component in the feed (100 for a percentage); otherwise the simulation stops with a message. A component can go completely to one outlet (100 or 0 percent). If everything goes to one outlet, choose that one as the specified stream (<b>SepStrm</b>); the other outlet then has no flow.</div><div><br></div></div><div><br></div><div><span style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate a Compound Separator, go to <a href=\"modelica://Simulator.Examples.CompoundSeparator\">Compound Separator Example</a>.</span></div></div></div></body></html>"));
  end CompoundSeparator;
