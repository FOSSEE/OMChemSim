within Simulator.UnitOperations;

model CentrifugalPump "Model of a centrifugal pump to provide energy to liquid stream in form of pressure"
  //===========================================================================
  //Header files and Parameters
  extends Simulator.Files.Icons.CentrifugalPump;
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Pump Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Pump Specifications", group = "Component Parameters"));
  parameter Real Eff(unit = "1") "Efficiency" annotation(
    Dialog(tab = "Pump Specifications", group = "Calculation Parameters"));
  parameter Simulator.Types.PressureChangerSpec Spec = Simulator.Types.PressureChangerSpec.Equation "Which value is given; the others are calculated" annotation(
    Evaluate = true,
    Dialog(tab = "Pump Specifications", group = "Outlet Specification"));
  parameter Real Pout_spec(unit = "Pa") = 0 "Outlet pressure" annotation(
    Dialog(tab = "Pump Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.PressureChangerSpec.OutletPressure));
  parameter Real Pdel_spec(unit = "Pa") = 0 "Pressure increase" annotation(
    Dialog(tab = "Pump Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.PressureChangerSpec.PressureChange));
  parameter Real Q_spec(unit = "W") = 0 "Power required (shaft power)" annotation(
    Dialog(tab = "Pump Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.PressureChangerSpec.Power));
  replaceable model State = Simulator.Files.Models.MixtureStateRaoult constrainedby Simulator.Files.Models.MixtureState "Liquid at the suction, with the thermodynamic package of the streams (default: Raoult's law); gives the bubble point for the NPSH" annotation(
    choicesAllMatching = true,
    Dialog(tab = "Pump Specifications", group = "Thermodynamics"));
  //===========================================================================
  //Model Variables
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Hin(unit = "kJ/kmol",start=Htotg) "Inlet stream molar enthalpy";
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow";
  Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Inlet stream components molar fraction";
  Real Tdel(unit = "K") "Temperature increase";
  Real Pdel(unit = "Pa") "Pressure increase";
  Real Q(unit = "W") "Power required (shaft power)";
  Real rho_c[Nc](each unit = "mol/m3", each min = 0) "Liquid molar density of each component";
  Real rho(unit = "mol/m3", min = 0) "Molar density of the liquid";
  Real Pvap(unit = "Pa", min = 0, start = Pg) "Bubble point pressure of the liquid at the inlet temperature; 0 if it has none";
  Real NPSH(unit = "m") "Net Positive Suction Head available, without the velocity head";
  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Hout(unit = "kJ/kmol",start=Htotg) "Outlet stream molar enthalpy";
  Real Fout(unit = "mol/s", min = 0, start = Fg) "Outlet stream molar flow";
  Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Outlet stream molar fraction";
  //============================================================================
  //Instantiation of Connectors
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 16}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {102, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 100}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {2, -100}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -70}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));

  extends GuessModels.InitialGuess;
  State suction(Nc = Nc, C = C, P(start = Pg), T(start = Tg), Pbubl(start = Pmin), Pdew(start = Pmax), x_pc(start = {xguess, xg, yg})) "Liquid at the suction";
equation
//============================================================================
//Connector equation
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
  En.Q = Q;
//=============================================================================
//Pump equations
  Fin = Fout;
  xin_c = xout_c;
  Pin + Pdel = Pout;
  Tin + Tdel = Tout;
//Value given in the dialog (Spec = Equation: by an equation outside this model, or through the energy stream)
//An invalid entry is replaced by the inlet value: otherwise the property package stops first, with an unclear message
  if Spec == Simulator.Types.PressureChangerSpec.OutletPressure then
    assert(Pout_spec > 0, "Pump: enter the outlet pressure Pout_spec (Pa).");
    assert(Pout_spec >= Pin, "Pump: the outlet pressure Pout_spec = " + String(Pout_spec) + " Pa is lower than the inlet pressure " + String(Pin) + " Pa.", AssertionLevel.warning);
    Pout = if Pout_spec > 0 then Pout_spec else Pin;
  elseif Spec == Simulator.Types.PressureChangerSpec.PressureChange then
    assert(Pdel_spec >= 0, "Pump: the pressure increase Pdel_spec = " + String(Pdel_spec) + " Pa must not be negative.");
    Pdel = max(Pdel_spec, 0);
  elseif Spec == Simulator.Types.PressureChangerSpec.Power then
    assert(Q_spec >= 0, "Pump: the power Q_spec = " + String(Q_spec) + " W must not be negative.");
    Q = max(Q_spec, 0);
  end if;
//=============================================================================
//Calculation of Density
  for i in 1:Nc loop
    rho_c[i] = Simulator.Files.ThermodynamicFunctions.LiquidDensity(C[i].LiqDen, C[i].Tc, Tin);
  end for;
  rho = 1 / sum(xin_c ./ rho_c);
//==============================================================================
//Energy Balance and NPSH Calculation
  //The shaft power is the hydraulic power over the efficiency; all of it ends up in the liquid, the losses as heat
  Hout = Hin + Pdel / (rho * Eff);
  Q = Fin * (Hout - Hin);
  //Head of liquid: pressure above the vapour pressure at the suction over the mass density and gravity
  NPSH = (Pin - Pvap) / (rho * sum(xin_c .* C[:].MW) * 1e-3 * Modelica.Constants.g_n);
//===============================================================================
//Bubble point of the liquid at the inlet (suction) temperature, from the thermodynamic package of State
  suction.T = Tin;
  suction.P = Pin;
  for i in 1:Nc loop
    suction.x_pc[:, i] = fill(xin_c[i], 3);
  end for;
//Without a bubble point (the packages then return 1e12 Pa) the fluid cannot boil
  Pvap = if noEvent(suction.Pbubl < 1e11) then suction.Pbubl else 0;
  annotation(
    Documentation(info = "<html><head></head><body><!--StartFragment--><div>The&nbsp;<b>Centrifugal Pump</b>&nbsp;is generally used to provide energy to a liquid material stream. The energy supplied is in form of pressure.</div><div><br></div><div><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The centrifugal pump model have following connection ports:</span></div><div><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Two Material Streams:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">outlet stream</span></li></ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">One Energy Stream:</span></font></li><ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">power required</span></font></li></ul></ol></div></div></div><div><br></div><div><br></div>To simulate a centrifugal pump, Efficiency (<b>Eff</b>) of the pump should be provided as calculation parameter. T<span style=\"font-size: 12px;\">he variable&nbsp;<b>Eff</b>&nbsp;is defined as of type&nbsp;</span><i style=\"font-size: 12px;\">parameter Real.<br></i>During simulation, its value can specified directly under <b>Pump&nbsp;Specifications</b>&nbsp;by double clicking on the pump model instance.<div><br></div><div><br></div><div>In addition, one value at the outlet must be given. Choose which one in <b>Spec</b> (group Outlet Specification) and enter it below; the others are calculated:
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Spec</th><th>Value to enter</th></tr>
<tr><td>OutletPressure</td><td>Outlet Pressure (<b>Pout_spec</b>), Pa</td></tr>
<tr><td>PressureChange</td><td>Pressure Increase (<b>Pdel_spec</b>), Pa</td></tr>
<tr><td>Power</td><td>Power Required (<b>Q_spec</b>), W</td></tr>
<tr><td>Equation (default)</td><td>None: one of the variables <b>Pout</b>, <b>Pdel</b> or <b>Q</b> is given in the equation section, or the power through the energy stream</td></tr>
</table>
<p>Do not give an equation as well when a value is chosen in Spec.</p><div><div><div></div></div><div><br></div></div><div><br></div><div><span style=\"font-size: 12px;\">The power <b>Q</b> is the shaft power, F Pdel/(rho Eff). All of it goes into the liquid: the losses heat it, so the outlet temperature rises more for a lower efficiency. <b>NPSH</b> is the net positive suction head available, in metres of the pumped liquid: (inlet pressure - bubble point pressure at the inlet temperature)/(mass density x g), without the velocity head. A negative value means that the liquid would boil at the suction.</span></div><div><br></div><div><span style=\"font-size: 12px;\">The bubble point comes from the thermodynamic package of <b>State</b>, by default Raoult's law. For streams with another package, redeclare it with the same package; with Raoult's law a dissolved gas gives a far too high bubble point, and the NPSH becomes far too low:</span></div><pre>model StatePR
  extends Simulator.Files.Models.MixtureState;
  extends Simulator.Files.ThermodynamicPackages.PengRobinson;
end StatePR;
Simulator.UnitOperations.CentrifugalPump B1(redeclare model State = StatePR, ...);</pre><div><span style=\"font-size: 12px;\">Only the NPSH depends on it, not the outlet stream or the power. A fluid without a bubble point at the inlet temperature cannot boil; its vapour pressure is taken as 0.</span></div><div><br></div><div><span style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate a Centrifugal Pump, go to&nbsp;</span><a href=\"modelica://Simulator.Examples.Pump\" style=\"font-size: 12px;\">Centrifugal Pump Example</a>. In <a href=\"modelica://Simulator.Examples.Pump.PumpFromDialog\">PumpFromDialog</a> all the values are entered in the dialogs<span style=\"font-size: 12px;\">.</span></div></div><!--EndFragment--></body></html>"));
    
end CentrifugalPump;
