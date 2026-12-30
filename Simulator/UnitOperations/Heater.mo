within Simulator.UnitOperations;

model Heater "Model of a heater to heat a material stream"
  extends Simulator.Files.Icons.Heater;
  
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Heater Specifications", group = "Component Parameters"));
    parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Heater Specifications", group = "Component Parameters"));
  //========================================================================================
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow rate";
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Hin(unit = "kJ/kmol",start=Htotg) "inlet stream molar enthalpy";
  Real xvapin(unit = "1", min = 0, max = 1, start = xvapg) "Inlet stream vapor phase mole fraction";
  
  Real x_c[Nc](each unit = "1", each min = 0, each max = 1) "Component mole fraction";
  Real Q(unit = "W") "Heat added";
  Real Fout(unit = "mol/s", min = 0, start = Fg) "outlet stream molar flow rate";
  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Tdel(unit = "K") "Temperature Increase";
  Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapor mole fraction";
  Real Hout(unit = "kJ/kmol",start=Htotg) "outlet mixture molar enthalpy";
  //========================================================================================
  parameter Real Pdel(unit = "Pa") "Pressure drop" annotation(
    Dialog(tab = "Heater Specifications", group = "Calculation Parameters"));
  parameter Real Eff(unit = "1") "Efficiency" annotation(
    Dialog(tab = "Heater Specifications", group = "Calculation Parameters"));
  parameter Simulator.Types.ThermalSpec Spec = Simulator.Types.ThermalSpec.Equation "Which value is given; the others are calculated" annotation(
    Evaluate = true,
    Dialog(tab = "Heater Specifications", group = "Outlet Specification"));
  parameter Real Tout_spec(unit = "K") = 0 "Outlet temperature" annotation(
    Dialog(tab = "Heater Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.ThermalSpec.OutletTemperature));
  parameter Real Tdel_spec(unit = "K") = 0 "Temperature increase" annotation(
    Dialog(tab = "Heater Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.ThermalSpec.TemperatureChange));
  parameter Real Q_spec(unit = "W") = 0 "Heat added" annotation(
    Dialog(tab = "Heater Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.ThermalSpec.HeatDuty));
  parameter Real xvapout_spec(unit = "1") = 0 "Vapour mole fraction of the outlet: 0 bubble point, 1 dew point" annotation(
    Dialog(tab = "Heater Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.ThermalSpec.VapourFraction));
  replaceable model State = Simulator.Files.Models.MixtureStateRaoult constrainedby Simulator.Files.Models.MixtureState "Only for a given vapour fraction: outlet state with the thermodynamic package of the streams (default: Raoult's law)" annotation(
    choicesAllMatching = true,
    Dialog(tab = "Heater Specifications", group = "Outlet Specification", enable = Spec == Simulator.Types.ThermalSpec.VapourFraction));
  //========================================================================================
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {0, -100}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-98, -98}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  //=========================================================================================
  extends GuessModels.InitialGuess;
  Simulator.Files.Models.OutletVapourFraction saturation(Nc = Nc, C = C, v = xvapout_spec, Pg = Pg, zguess = zguess, redeclare model Equilibrium = State) if Spec == Simulator.Types.ThermalSpec.VapourFraction "Temperature for the given vapour fraction";
equation
//connector equations
  In.P = Pin;
  In.T = Tin;
  In.F = Fin;
  In.H = Hin;
  In.x_pc[1, :] = x_c[:];
  In.xvap = xvapin;
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout;
  Out.H = Hout;
  Out.x_pc[1, :] = x_c[:];
  Out.xvap = xvapout;
  En.Q = Q;
//=============================================================================================
  Fin = Fout;
//material balance
  Hin + Eff * Q / Fin = Hout;
//energy balance
  Pin - Pdel = Pout;
//pressure calculation
  Tin + Tdel = Tout;
//temperature calculation
//Value given in the dialog (Spec = Equation: by an equation outside this model, or through the energy stream)
//An invalid entry is replaced by the inlet value: otherwise the property package stops first, with an unclear message
  if Spec == Simulator.Types.ThermalSpec.OutletTemperature then
    assert(Tout_spec > 0, "Heater: enter the outlet temperature Tout_spec (K).");
    Tout = if Tout_spec > 0 then Tout_spec else Tin;
  elseif Spec == Simulator.Types.ThermalSpec.TemperatureChange then
    Tdel = Tdel_spec;
  elseif Spec == Simulator.Types.ThermalSpec.HeatDuty then
    Q = Q_spec;
  end if;
//Spec = VapourFraction: the temperature is calculated in saturation, which exists only then
  connect(saturation.Port, Out);
  annotation(
    Documentation(info = "<html>
    <p>The <b>Heater</b> is used to simulate the heating process of a material stream.</p>
    <p>The heater model have following connection ports:
    <ol>
    <li>Two Material Streams:</li>
    <ul>
    <li>feed stream</li>
    <li>outlet stream</li>
    </ul>
    <li>One Energy Stream:</li>
    <ul>
    <li>heat added</li>
    </ul>
    </ol>
    </p>
    
    <p>Following calculation parameters must be provided to the heater:
    <ol><li>Pressure Drop (<b>Pdel</b>)</li>
    <li>Efficiency (<b>Eff</b>)</li>
    </ol>
    <div>The above variables have been declared of type <i>parameter Real.</i></div>
    <div>During simulation, their values can specified directly under <b>Heater Specifications</b> by double clicking on the heater model instance.</div>
    </p>
    <p>In addition, one value at the outlet must be given. Choose which one in <b>Spec</b> (group Outlet Specification) and enter it below; the others are calculated:
    <table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
    <tr><th>Spec</th><th>Value to enter</th></tr>
    <tr><td>OutletTemperature</td><td>Outlet Temperature (<b>Tout_spec</b>), K</td></tr>
    <tr><td>TemperatureChange</td><td>Temperature Increase (<b>Tdel_spec</b>), K</td></tr>
    <tr><td>HeatDuty</td><td>Heat Added (<b>Q_spec</b>), W</td></tr>
    <tr><td>VapourFraction</td><td>Outlet Stream Vapor Phase Mole Fraction (<b>xvapout_spec</b>): 0 is the bubble point, 1 the dew point</td></tr>
    <tr><td>Equation (default)</td><td>None: one of the variables <b>Tout</b>, <b>Tdel</b>, <b>Q</b> or <b>xvapout</b> is given in the equation section, or the heat through the energy stream</td></tr>
    </table>
    </p>
    <p>Do not give an equation as well when a value is chosen in Spec.</p>
    <p>To heat to a given vapour fraction, use <code>Spec = VapourFraction</code> rather than an equation for xvapout. An equation such as xvapout = 0 is true for every liquid below its boiling point, so the solver can return a wrong temperature. With VapourFraction the heater calculates the bubble and dew points itself, for which it needs the thermodynamic package of the streams. The default is Raoult's law; for another package, redeclare <b>State</b>:</p>
<pre>model StateNRTL
  extends Simulator.Files.Models.MixtureState;
  extends Simulator.Files.ThermodynamicPackages.NRTL;
end StateNRTL;
Simulator.UnitOperations.Heater B1(Spec = Simulator.Types.ThermalSpec.VapourFraction, xvapout_spec = 0.4, redeclare model State = StateNRTL, ...);</pre>
    <p>For a pure component only the vapour fractions 0 and 1 are possible.</p>
    <p>&nbsp;</p>
    
    <p>For detailed explanation on how to use this model to simulate a Heater, go to <a href=\"modelica://Simulator.Examples.Heater\">Heater Example</a>. In <a href=\"modelica://Simulator.Examples.Heater.HeaterFromDialog\">HeaterFromDialog</a> all the values are entered in the dialogs.</p>
    </html>"));
end Heater;
