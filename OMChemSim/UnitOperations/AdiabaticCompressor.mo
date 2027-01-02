within OMChemSim.UnitOperations;

model AdiabaticCompressor "Model of an adiabatic compressor to provide energy to vapor stream in form of pressure"
  extends OMChemSim.Files.Icons.AdiabaticCompressor;
  
  extends OMChemSim.Files.Models.Flash;
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Compressor Specifications", group = "Component Parameters"));
  parameter Integer Nc "number of components" annotation(
    Dialog(tab = "Compressor Specifications", group = "Component Parameters"));

//====================================================================================
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow rate";
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure"; 
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Hin(unit = "kJ/kmol",start=Htotg) "Inlet stream molar enthalpy";
  Real Sin(unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real xvapin(unit = "1", min = 0, max = 1, start = xvapg) "Inlet stream vapor phase mol fraction";   
  
  Real Fout(min = 0, start = Fg) "Outlet stream molar flow rate";
  Real Q(unit = "W") "Power required";
  Real Pdel(unit = "Pa") "Pressure increase"; 
  Real Tdel(unit = "K") "Temperature increase"; 

  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Hout(unit = "kJ/kmol",start=Htotg) "Outlet stream molar enthalpy";
  Real Sout(unit = "kJ/(kmol.K)") "Outlet stream molar entropy";
  Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapor phase mole fraction";
  Real x_c[Nc](each unit = "1", each min = 0, each max = 1,start=xg) "Component mole fraction";
 
  parameter Real Eff(unit = "1") "Efficiency" annotation(
    Dialog(tab = "Compressor Specifications", group = "Calculation Parameters"));
  parameter OMChemSim.Types.PressureChangerSpec Spec = OMChemSim.Types.PressureChangerSpec.Equation "Which value is given; the others are calculated" annotation(
    Evaluate = true,
    Dialog(tab = "Compressor Specifications", group = "Outlet Specification"));
  parameter Real Pout_spec(unit = "Pa") = 0 "Outlet pressure" annotation(
    Dialog(tab = "Compressor Specifications", group = "Outlet Specification", enable = Spec == OMChemSim.Types.PressureChangerSpec.OutletPressure));
  parameter Real Pdel_spec(unit = "Pa") = 0 "Pressure increase" annotation(
    Dialog(tab = "Compressor Specifications", group = "Outlet Specification", enable = Spec == OMChemSim.Types.PressureChangerSpec.PressureChange));
  parameter Real Q_spec(unit = "W") = 0 "Power required" annotation(
    Dialog(tab = "Compressor Specifications", group = "Outlet Specification", enable = Spec == OMChemSim.Types.PressureChangerSpec.Power));

//========================================================================================
  OMChemSim.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {0, -100}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -66}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  //========================================================================================
  // InitialGuess is inherited through Files.Models.Flash; extending it a second time duplicated its initial equations
  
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
  En.Q = Q;
//=============================================================================================
  Fin = Fout;
//material balance
  Hout = Hin + (H_p[1] - Hin) / Eff;
  Q = Fin * (H_p[1] - Hin) / Eff;
//energy balance
  Pin + Pdel = Pout;
//pressure calculation
  Tin + Tdel = Tout;
//temperature calculation
//Value given in the dialog (Spec = Equation: by an equation outside this model, or through the energy stream)
//An invalid entry is replaced by the inlet value: otherwise the property package stops first, with an unclear message
  if Spec == OMChemSim.Types.PressureChangerSpec.OutletPressure then
    assert(Pout_spec > 0, "Compressor: enter the outlet pressure Pout_spec (Pa).");
    assert(Pout_spec >= Pin, "Compressor: the outlet pressure Pout_spec = " + String(Pout_spec) + " Pa is lower than the inlet pressure " + String(Pin) + " Pa.", AssertionLevel.warning);
    Pout = if Pout_spec > 0 then Pout_spec else Pin;
  elseif Spec == OMChemSim.Types.PressureChangerSpec.PressureChange then
    assert(Pdel_spec >= 0, "Compressor: the pressure increase Pdel_spec = " + String(Pdel_spec) + " Pa must not be negative.");
    Pdel = max(Pdel_spec, 0);
  elseif Spec == OMChemSim.Types.PressureChangerSpec.Power then
    assert(Q_spec >= 0, "Compressor: the power Q_spec = " + String(Q_spec) + " W must not be negative.");
    Q = max(Q_spec, 0);
    assert(xvapin > 1e-6 and xvapout > 1e-6, "Compressor: the fluid is liquid at the inlet or outlet. The power then hardly depends on the pressure, so the outlet pressure calculated from the power can be wrong. Give the pressure instead, or use a pump for a liquid.", AssertionLevel.warning);
  end if;
//=========================================================================
//ideal flash
  Fin = F_p[1];
  Pout = P;
  Sin = S_p[1];
  x_c[:] = x_pc[1, :];
annotation(
    Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">The <b>Adiabatic Compressor</b> is generally used to provide energy to a vapor material stream. The energy supplied is in form of pressure.</div><div style=\"font-size: 12px;\"><div><br></div><div><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The adiabatic compressor model have following connection ports:</span></div><div><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Two Material Streams:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">outlet stream</span></li></ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">One Energy Stream:</span></font></li><ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">power required</span></font></li></ul></ol></div></div></div><div><br></div><div><br></div>To simulate an adiabatic compressor, Efficiency (<b>Eff</b>) of the compressor should be provided as calculation parameter. The variable&nbsp;<b>Eff</b>&nbsp;is defined as of type&nbsp;<i>parameter Real.</i>&nbsp;</div><div style=\"font-size: 12px;\"><span style=\"font-size: medium;\">During simulation, its value can specified directly under&nbsp;</span><b style=\"font-size: medium;\">Compressor Specifications</b><span style=\"font-size: medium;\">&nbsp;by double clicking on the compressor model instance.</span><br><div><br></div><div><br></div><div>In addition, one value at the outlet must be given. Choose which one in <b>Spec</b> (group Outlet Specification) and enter it below; the others are calculated:
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Spec</th><th>Value to enter</th></tr>
<tr><td>OutletPressure</td><td>Outlet Pressure (<b>Pout_spec</b>), Pa</td></tr>
<tr><td>PressureChange</td><td>Pressure Increase (<b>Pdel_spec</b>), Pa</td></tr>
<tr><td>Power</td><td>Power Required (<b>Q_spec</b>), W</td></tr>
<tr><td>Equation (default)</td><td>None: one of the variables <b>Pout</b>, <b>Pdel</b> or <b>Q</b> is given in the equation section, or the power through the energy stream</td></tr>
</table>
<p>Do not give an equation as well when a value is chosen in Spec. With <code>Power</code> the fluid must be a gas: the power needed for a liquid hardly depends on the pressure.</p><div><div></div></div><div><br></div><div>For detailed explanation on how to use this model to simulate an Adiabatic Compressor, go to&nbsp;<a href=\"modelica://OMChemSim.Examples.Compressor\">Adiabatic Compressor Example</a>. In <a href=\"modelica://OMChemSim.Examples.Compressor.CompressorFromDialog\">CompressorFromDialog</a> all the values are entered in the dialogs.</div></div></div></body></html>"));
    end AdiabaticCompressor;
