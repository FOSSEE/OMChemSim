within Simulator.UnitOperations;

model ConversionReactor "Model of a conversion reactor to calculate the outlet stream mole fraction of components"

//=============================================================================
  //Header Files and Parameters
  extends Simulator.Files.Icons.ConversionReactor;
   parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
   parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  parameter Simulator.Types.ReactorMode OperatingMode = Simulator.Types.ReactorMode.Isothermal "Thermal mode: isothermal, outlet temperature Tdef, adiabatic, or a specified heat duty" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter String CalcMode = "" "Deprecated, removed in version 3.0: use OperatingMode. If set, it overrides OperatingMode: ''Isothermal'', ''Define_Out_Temperature'', ''Adiabatic''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.ReactorMode OperatingMode_used = if CalcMode == "Isothermal" then Simulator.Types.ReactorMode.Isothermal elseif CalcMode == "Define_Out_Temperature" then Simulator.Types.ReactorMode.OutletTemperature elseif CalcMode == "Adiabatic" then Simulator.Types.ReactorMode.Adiabatic else OperatingMode "OperatingMode, or the value given by the deprecated CalcMode" annotation(Evaluate = true);
public
  parameter Real Tdef(unit = "K") = 300 "Outlet temperature, if OperatingMode = OutletTemperature" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real Pdel(unit = "Pa") = 0 "Pressure drop" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real X_r[Nr] = fill(0.4, Nr) "Conversion of the base component in each reaction, as a fraction of its flow in the feed" annotation(
    Dialog(tab = "Reactions", group = "Conversion Reaction Parameters"));
  //Reactor variables
  parameter Integer Nr "Number of reactions" annotation(
    Dialog(tab = "Reactions", group = "Conversion Reaction Parameters"));
  parameter Integer BC_r[Nr] "Base component in the reactions" annotation(
    Dialog(tab = "Reactions", group = "Conversion Reaction Parameters"));
  parameter Real Coef_cr[Nc, Nr] "Stoichiometric coefficient of components" annotation(
    Dialog(tab = "Reactions", group = "Conversion Reaction Parameters"));
  final parameter Real Xchk_r[Nr] = CheckedConversion(Nr, X_r) "X_r, checked before the streams are calculated";
  Real Hr_r[Nr];
 
 //=============================================================================
  //Model Variables
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow rate";
  Real Hin(unit = "kJ/kmol",start=Htotg) "Inlet stream molar enthalpy"; 
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure"; 
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Inlet stream component mole fraction"; 
 
  Real Fout(unit = "mol/s", min = 0, start = Fg) "Outlet stream molar flow rate";   
  Real Hout(unit = "kJ/kmol",start=Htotg) "Outlet stream molar enthalpy";
  Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Outlet stream component mole fraction";  
  Real Pout(unit = "Pa", min = 0, start =Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Fout_cr[Nc, Nr](each unit = "mol/s") "Molar flor rate of components after each reaction";
 //=============================================================================
  //Instanstiation of Connectors
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.enConn energy annotation(
    Placement(visible = true, transformation(origin = {0, -98}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -130}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  
  extends GuessModels.InitialGuess;
protected
  function CheckedConversion "Return the conversions, or stop with a message if one of them is not a fraction"
    extends Modelica.Icons.Function;
    input Integer Nr "Number of reactions";
    input Real X_r[Nr] "Conversion of the base component in each reaction";
    output Real Xchk_r[Nr] "The same values";
  algorithm
    for r in 1:Nr loop
      assert(X_r[r] >= 0 and X_r[r] <= 1, "Conversion reactor: X_r[" + String(r) + "] = " + String(X_r[r]) + " is not between 0 and 1. The conversion is a fraction, not a percentage.");
    end for;
    Xchk_r := X_r;
  end CheckedConversion;
equation
  assert(CalcMode == "" or CalcMode == "Isothermal" or CalcMode == "Define_Out_Temperature" or CalcMode == "Adiabatic", "Conversion reactor: CalcMode = \"" + CalcMode + "\" is not one of \"Isothermal\", \"Define_Out_Temperature\", \"Adiabatic\". Better: leave CalcMode empty and set OperatingMode = Simulator.Types.ReactorMode.Isothermal, OutletTemperature or Adiabatic.");
  for r in 1:Nr loop
    assert(Coef_cr[BC_r[r], r] < 0, "Conversion reactor: the base component of reaction " + String(r) + " (component " + String(BC_r[r]) + ") is not a reactant, its coefficient in Coef_cr is " + String(Coef_cr[BC_r[r], r]) + ". Choose a reactant in BC_r.");
  end for;
  for i in 1:Nc loop
    assert(Fout_cr[i, Nr] >= -1e-6 * Fin, "Conversion reactor: the reactions consume more of component " + String(i) + " than the feed contains (outlet flow " + String(Fout_cr[i, Nr]) + " mol/s). Lower the conversions X_r, or choose the limiting reactant as the base component.");
  end for;
//=============================================================================
//Connector Equations
  In.P = Pin;
  In.T = Tin;
  In.F = Fin;
  In.H = Hin;
  In.x_pc[1, :] = xin_c[:];
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout;
  Out.H = Hout;
  Out.x_pc[1, :] = xout_c[:];
//=============================================================================
//Mole Balance
  for i in 1:Nc loop
    Fout_cr[i, 1] = Fin * xin_c[i] - Coef_cr[i, 1] / Coef_cr[BC_r[1], 1] * Fin * xin_c[BC_r[1]] * Xchk_r[1];
  end for;
  if Nr > 1 then
    for j in 2:Nr loop
      for i in 1:Nc loop
        Fout_cr[i, j] = Fout_cr[i, j - 1] - Coef_cr[i, j] / Coef_cr[BC_r[j], j] * Fin * xin_c[BC_r[j]] * Xchk_r[j];
      end for;
    end for;
  end if;
  Fout = sum(Fout_cr[:, Nr]);
  for i in 1:Nc loop
    xout_c[i] = Fout_cr[i, Nr] / Fout;
  end for;
//=============================================================================
//Outlet Pressure
  Pin - Pdel = Pout;
//=============================================================================
//Energy Balance
  if OperatingMode_used == Simulator.Types.ReactorMode.Isothermal then
    Tin = Tout;
    energy.Q = Hout * Fout - Hin * Fin + sum(Hr_r .* Fin .* xin_c[BC_r] .* X_r);
  elseif OperatingMode_used == Simulator.Types.ReactorMode.Adiabatic then
    Hout * Fout + sum(Hr_r .* Fin .* xin_c[BC_r] .* X_r) = Hin * Fin;
    energy.Q = 0;
  elseif OperatingMode_used == Simulator.Types.ReactorMode.HeatDuty then
    energy.Q = Hout * Fout - Hin * Fin + sum(Hr_r .* Fin .* xin_c[BC_r] .* X_r);
  else
    Tout = Tdef;
    energy.Q = Hout * Fout - Hin * Fin + sum(Hr_r .* Fin .* xin_c[BC_r] .* X_r);
  end if;

annotation(
    Icon(coordinateSystem(extent = {{-100, -200}, {100, 200}}, initialScale = 0.1)),
    Diagram(coordinateSystem(extent = {{-100, -200}, {100, 200}}, initialScale = 0.1)),
    __OpenModelica_commandLineOptions = "",
 Documentation(info = "<html><head></head><body><div>The <b>Conversion Reactor</b>&nbsp;is used to calculate the mole fraction of components at outlet stream when the conversion of base component for the reaction is defined.</div><div><br></div><div><div style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The conversion reactor model have following connection ports:</span></div><div style=\"font-size: 12px;\"><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Two Material Streams:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">outlet stream</span></li></ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">One Energy Stream:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">heat added</span></li></ul></ol></div></div></div><div><br></div>To simulate a conversion reactor, following calculation parameters must be provided:<div><ol><li>Operating Mode (<b>OperatingMode</b>)</li><li>Outlet Temperature&nbsp;(<b>Tdef</b>)&nbsp;(if OperatingMode is OutletTemperature)</li><li>Number of Reactions (<b>Nr</b>)</li><li>Base Component (<b>BC_r</b>)</li><li>Stoichiometric Coefficient of Components in Reaction (<b>Coef_cr</b>)</li><li>Conversion of Base Component (<b>X_r</b>)</li><li>Pressure Drop (<b>Pdel</b>)</li></ol><div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><span style=\"orphans: auto; widows: auto;\">All the above variables are of type <i>parameter Real</i> except the first one (<b>OperatingMode</b>), which is of type <a href=\"modelica://Simulator.Types.ReactorMode\">Simulator.Types.ReactorMode</a> (a drop-down list in OMEdit; default Isothermal):</span></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><ol><li><b>Isothermal</b>: If the reactor is operated isothermally</li><li><b>OutletTemperature</b>: If the reactor is operated at specified outlet temperature</li><li><b>Adiabatic</b>: If the reactor is operated adiabatically</li><li><b>HeatDuty</b>: If the heat added to the reactor is specified, by an equation for its heat duty Q or through the connected energy stream; the outlet temperature is calculated</li></ol><p>The older text option <b>CalcMode</b> (<i>\"Isothermal\"</i>, <i>\"Define_Out_Temperature\"</i> or <i>\"Adiabatic\"</i>) still works in version 2.x and overrides OperatingMode when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p></div></div><div><p>The base component of each reaction must be one of its reactants, and its conversion a fraction between 0 and 1. With several reactions, every conversion refers to the flow of the base component in the feed, not to what the reactions before it leave. The reactor stops with a message if the reactions consume more of a component than the feed contains.</p></div><div><div style=\"font-size: 12px;\">During simulation, their values can specified directly under&nbsp;<b>Reactor Specifications</b>&nbsp;by double clicking on the reactor model instance.</div></div></div><div><br></div><div><br></div><div><span style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate a Conversion Reactor, go to&nbsp;</span><a href=\"modelica://Simulator.Examples.CR\" style=\"font-size: 12px;\">Conversion Reactor Example</a><span style=\"font-size: 12px;\">.</span></div><div><br></div></body></html>"));
 end ConversionReactor;
