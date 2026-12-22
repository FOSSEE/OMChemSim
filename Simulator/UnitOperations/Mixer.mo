within Simulator.UnitOperations;

model Mixer "Model of a mixer to mix multiple material streams"
  extends Simulator.Files.Icons.Mixer;
  import Simulator.Files.*;
  parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Mixer Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Mixer Specifications", group = "Component Parameters"));
  parameter Integer NI = 6 "Number of inlet streams" annotation(
    Dialog(tab = "Mixer Specifications", group = "Calculation Parameters"));
  
  Real Pin[NI](each unit = "Pa", each min = 0, each start = Pg) "Inlet stream pressure";
  Real xin_sc[NI, Nc](each unit = "1", each min = 0, each max = 1) "Inlet stream component mol fraction";
  Real Fin_s[NI](each unit = "mol/s", each min = 0, each start = Fg) "Inlet stream Molar Flow";
  Real Hin_s[NI](each unit = "kJ/kmol") "Inlet stream molar enthalpy";
  Real Tin_s[NI](each unit = "K", each min = 0, each start = Tg) "Inlet stream temperature";
  Real Sin_s[NI](each unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real xvapin_s[NI](each unit = "1", each min = 0, each max = 1, each start = xvapg) "Inlet stream vapor phase mol fraction";
  
  parameter Simulator.Types.OutletPressure PressureCalc = Simulator.Types.OutletPressure.InletMinimum "Outlet pressure: minimum, average or maximum of the inlet pressures" annotation(
    Dialog(tab = "Mixer Specifications", group = "Calculation Parameters"));
  parameter String outPress = "" "Deprecated, removed in version 3.0: use PressureCalc. If set, it overrides PressureCalc: ''Inlet_Minimum'', ''Inlet_Average'', ''Inlet_Maximum''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.OutletPressure PressureCalc_used = if outPress == "Inlet_Minimum" then Simulator.Types.OutletPressure.InletMinimum elseif outPress == "Inlet_Average" then Simulator.Types.OutletPressure.InletAverage elseif outPress == "Inlet_Maximum" then Simulator.Types.OutletPressure.InletMaximum else PressureCalc "PressureCalc, or the value given by the deprecated outPress" annotation(Evaluate = true);
public
  
  Real Fout(unit = "mol/s", each min = 0, each start = Fg) "Outlet stream molar flow";
  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Hout(unit = "kJ/kmol") "Outlet stream molar enthalpy";
  Real Tout(unit = "K", each min = 0, each start = Tg) "Outlet stream temperature";
  Real Sout(unit = "kJ/(kmol.K)") "Outlet stream molar entropy";
  Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapor phase mol fraction";
  Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start = xguess) "Outlet stream component mol fraction";
 //================================================================================
  //  Files.Interfaces.matConn inlet[NI](each Nc = Nc);
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn In[NI](each Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  
  extends GuessModels.InitialGuess;
  
equation
//Connector equation
  for i in 1:NI loop
    In[i].P = Pin[i];
    In[i].T = Tin_s[i];
    In[i].F = Fin_s[i];
    In[i].H = Hin_s[i];
    In[i].S = Sin_s[i];
    In[i].x_pc[1, :] = xin_sc[i, :];
    In[i].xvap = xvapin_s[i];
  end for;
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout;
  Out.H = Hout;
  Out.S = Sout;
  Out.x_pc[1, :] = xout_c[:];
  Out.xvap = xvapout;
//===================================================================================
//Output Pressure
  assert(outPress == "" or outPress == "Inlet_Minimum" or outPress == "Inlet_Average" or outPress == "Inlet_Maximum", "Mixer: outPress = \"" + outPress + "\" is not one of \"Inlet_Minimum\", \"Inlet_Average\", \"Inlet_Maximum\". Better: leave outPress empty and set PressureCalc = Simulator.Types.OutletPressure.InletMinimum, InletAverage or InletMaximum.");
  if PressureCalc_used == Simulator.Types.OutletPressure.InletMinimum then
    Pout = min(Pin);
  elseif PressureCalc_used == Simulator.Types.OutletPressure.InletAverage then
    Pout = sum(Pin) / NI;
  else
    Pout = max(Pin);
  end if;
//Molar Balance
  Fout = sum(Fin_s[:]);
  for i in 1:Nc loop
    xout_c[i] * Fout = sum(xin_sc[:, i] .* Fin_s[:]);
  end for;
//Energy balance
  Hout = sum(Hin_s[:] .* Fin_s[:] / Fout);

annotation(
    Documentation(info = "<html>
  <p>The <b>Mixer</b> is used to mix up to any number of material streams into one, while executing all the mass and energy balances.</p>
  
    <p>The only calculation parameter for the mixer is the outlet pressure calculation, <b>PressureCalc</b>, of type <a href=\"modelica://Simulator.Types.OutletPressure\">Simulator.Types.OutletPressure</a> (a drop-down list in OMEdit):</p>
    <ol>
    <li><b>InletMinimum</b> (default): outlet pressure is the minimum of the inlet pressures</li>
    <li><b>InletAverage</b>: outlet pressure is the average of the inlet pressures</li>
    <li><b>InletMaximum</b>: outlet pressure is the maximum of the inlet pressures</li>
    </ol>
    <p>For example: <code>Mixer B1(..., PressureCalc = Simulator.Types.OutletPressure.InletAverage)</code>.</p>
    <p>The older text option <b>outPress</b> (<i>\"Inlet_Minimum\"</i>, <i>\"Inlet_Average\"</i> or <i>\"Inlet_Maximum\"</i>) still works in version 2.x and overrides PressureCalc when set; any other text stops the simulation with a message. It will be removed in version 3.0.</p>
    <p>During simulation, it can be specified under <b>Mixer Specifications</b> by double clicking on the mixer model instance.</p>
<p>&nbsp;</p>
  <p>  For detailed explanation on how to use this model to simulate a Mixer, go to <a href=\"modelica://Simulator.Examples.Mixer\">Mixer Example</a></p>
    </html>"));
    end Mixer;
