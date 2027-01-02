within OMChemSim.UnitOperations;

model Valve "Model of a valve to regulate the pressure of a material stream"
  extends OMChemSim.Files.Icons.Valve;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Valve Specifications", group = "Component Parameters"));
    parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Valve Specifications", group = "Component Parameters"));
  //====================================================================================
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow rate";
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure"; 
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Hin(unit = "kJ/kmol",start=Htotg) "Inlet stream molar enthalpy"; 
  Real Sin(unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real xvapin(unit = "1", min = 0, max = 1, start = xvapg) "Inlet stream vapor phase mole fraction"; 
  
  Real Tdel(unit = "K") "Temperature increase";
  Real Pdel(unit = "Pa") "Pressure drop"; 
 
  Real Fout(unit = "mol/s", min = 0, start = Fg) "outlet stream molar flow rate";
  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Hout(unit = "kJ/kmol",start=Htotg) "Outlet stream molar enthalpy";
  Real Sout(unit = "kJ/(kmol.K)")  "Outlet stream molar entropy";
  Real x_c[Nc](each unit = "1", each min = 0, each max = 1,  start = xg) "Component mole fraction";
  Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapor phase mole fraction";
  //========================================================================================
  parameter OMChemSim.Types.ValveSpec Spec = OMChemSim.Types.ValveSpec.Equation "Which value is given; the other is calculated" annotation(
    Evaluate = true,
    Dialog(tab = "Valve Specifications", group = "Outlet Specification"));
  parameter Real Pout_spec(unit = "Pa") = 0 "Outlet pressure" annotation(
    Dialog(tab = "Valve Specifications", group = "Outlet Specification", enable = Spec == OMChemSim.Types.ValveSpec.OutletPressure));
  parameter Real Pdel_spec(unit = "Pa") = 0 "Pressure drop" annotation(
    Dialog(tab = "Valve Specifications", group = "Outlet Specification", enable = Spec == OMChemSim.Types.ValveSpec.PressureDrop));
  //========================================================================================
  OMChemSim.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  //========================================================================================
  extends GuessModels.InitialGuess;
equation
//connector equations
  In.P = Pin;
  In.T = Tin;
  In.F = Fin;
  In.H = Hin;
  In.S = Sin;
  In.x_pc[1, :] = x_c[:];
  In.xvap = xvapin;
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout;
  Out.H = Hout;
  Out.S = Sout;
  Out.x_pc[1, :] = x_c[:];
  Out.xvap = xvapout;
//=============================================================================================
  Fin = Fout;
//material balance
  Hin = Hout;
//energy balance
  Pin - Pdel = Pout;
//pressure calculation
  Tin + Tdel = Tout;
//temperature calculation
//Value given in the dialog (Spec = Equation: by an equation outside this model)
//An invalid entry is replaced by the inlet value: otherwise the property package stops first, with an unclear message
  if Spec == OMChemSim.Types.ValveSpec.OutletPressure then
    assert(Pout_spec > 0, "Valve: enter the outlet pressure Pout_spec (Pa).");
    assert(Pout_spec <= Pin, "Valve: the outlet pressure Pout_spec = " + String(Pout_spec) + " Pa is higher than the inlet pressure " + String(Pin) + " Pa. A valve can only reduce the pressure.", AssertionLevel.warning);
    Pout = if Pout_spec > 0 then Pout_spec else Pin;
  elseif Spec == OMChemSim.Types.ValveSpec.PressureDrop then
    assert(Pdel_spec < Pin, "Valve: the pressure drop Pdel_spec = " + String(Pdel_spec) + " Pa must be smaller than the inlet pressure " + String(Pin) + " Pa.");
    Pdel = if Pdel_spec < Pin then Pdel_spec else 0;
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-size: 12px;\">The&nbsp;<b>Valve</b>&nbsp;is used to simulate the pressure manipulation process of a material stream.</span><div><br></div><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The valve model have t</span><span style=\"font-size: 13px; font-family: Arial, Helvetica, sans-serif; orphans: 2; widows: 2;\">wo Material Streams connection ports as:</span></div><div><div style=\"orphans: 2; widows: 2;\"><ol><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">outlet stream</span></li></ol></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><p>One value must be given. Choose which one in <b>Spec</b> (tab Valve Specifications, group Outlet Specification) and enter it below; the other is calculated:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Spec</th><th>Value to enter</th></tr>
<tr><td>OutletPressure</td><td>Outlet Pressure (<b>Pout_spec</b>), Pa</td></tr>
<tr><td>PressureDrop</td><td>Pressure Drop (<b>Pdel_spec</b>), Pa</td></tr>
<tr><td>Equation (default)</td><td>None: one of the variables <b>Pout</b> or <b>Pdel</b> is given in the equation section</td></tr>
</table>
<p>Do not give an equation as well when a value is chosen in Spec.</p></div><div><div><div>For detailed explanation on how to use this model to simulate a Valve, go to&nbsp;<a href=\"modelica://OMChemSim.Examples.Valve\">Valve Example</a>. In <a href=\"modelica://OMChemSim.Examples.Valve.ValveFromDialog\">ValveFromDialog</a> all the values are entered in the dialogs.</div></div></div></div><!--EndFragment--></body></html>"));
    
    end Valve;
