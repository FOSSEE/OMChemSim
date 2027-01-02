within OMChemSim.UnitOperations;

model OrificePlate "Model of an orifice plate to calculate the pressure drop, or the flow from the measured pressure difference"
  extends OMChemSim.Files.Icons.OrificePlate;
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Orifice Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Orifice Specifications", group = "Component Parameters"));
  parameter Real Dpipe(unit = "m") = 0 "Inside diameter of the pipe" annotation(
    Dialog(tab = "Orifice Specifications", group = "Geometry"));
  parameter Real Dori(unit = "m") = 0 "Diameter of the orifice" annotation(
    Dialog(tab = "Orifice Specifications", group = "Geometry"));
  parameter OMChemSim.Types.OrificeTaps Taps = OMChemSim.Types.OrificeTaps.Flange "Position of the pressure taps" annotation(
    Evaluate = true,
    Dialog(tab = "Orifice Specifications", group = "Geometry"));
  parameter Real CorrFactor(unit = "1") = 1 "Correction factor: multiplies the discharge coefficient" annotation(
    Dialog(tab = "Orifice Specifications", group = "Calculation Parameters"));
  parameter Real Zvap(unit = "1") = 1 "Compressibility factor of a vapour, for its density; 1: ideal gas" annotation(
    Dialog(tab = "Orifice Specifications", group = "Calculation Parameters"));
  //====================================================================================
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow rate";
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Hin(unit = "kJ/kmol", start = Htotg) "Inlet stream molar enthalpy";
  Real Sin(unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real xvapin(unit = "1", min = 0, max = 1, start = xvapg) "Inlet stream vapor phase mole fraction";
  Real xin_pc[3, Nc](each unit = "1", each min = 0, each max = 1, start = {xguess, xg, yg}) "Inlet stream mole fractions: mixture, liquid, vapour";

  Real Pdel_tap(unit = "Pa", start = 10000) "Pressure difference between the taps (the measured value)";
  Real Pdel(unit = "Pa") "Pressure drop of the stream (permanent pressure loss)";
  Real Tdel(unit = "K") "Temperature increase";
  Real Cd(unit = "1", start = 0.6) "Discharge coefficient";
  Real Re(unit = "1", start = 1e5) "Reynolds number in the pipe";
  Real Fm(unit = "kg/s") "Mass flow";
  Real MW(unit = "kg/kmol") "Average molecular weight";
  Real v(unit = "m3/mol") "Molar volume at the inlet";
  Real rho(unit = "kg/m3") "Density at the inlet";
  Real muliq(unit = "Pa.s") "Viscosity of the liquid; 0 if there is none";
  Real muvap(unit = "Pa.s") "Viscosity of the vapour; 0 if there is none";
  Real mu(unit = "Pa.s") "Viscosity at the inlet";

  Real Fout(unit = "mol/s", min = 0, start = Fg) "Outlet stream molar flow rate";
  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Hout(unit = "kJ/kmol", start = Htotg) "Outlet stream molar enthalpy";
  Real Sout(unit = "kJ/(kmol.K)") "Outlet stream molar entropy";
  Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapor phase mole fraction";
  //========================================================================================
  final parameter Boolean ValidSize = Dori > 0 and Dori < Dpipe;
  //An invalid diameter is replaced: otherwise the simulation stops with a division by zero before the message
  final parameter Real beta(unit = "1") = if ValidSize then Dori / Dpipe else 0.5 "Diameter ratio: orifice / pipe";
  final parameter Real D(unit = "m") = if Dpipe > 0 then Dpipe else 1 "Pipe diameter used in the equations";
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
  In.x_pc = xin_pc;
  In.xvap = xvapin;
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout;
  Out.H = Hout;
  Out.S = Sout;
  Out.x_pc[1, :] = xin_pc[1, :];
  Out.xvap = xvapout;
//=============================================================================================
  assert(ValidSize, "Orifice plate: the diameter of the orifice Dori = " + String(Dori) + " m must be greater than 0 and smaller than the pipe diameter Dpipe = " + String(Dpipe) + " m.");
  assert(not ValidSize or Dori >= 0.0125 and Dpipe >= 0.05 and Dpipe <= 1 and beta >= 0.1 and beta <= 0.75, "Orifice plate: the discharge coefficient is less accurate, because the plate is outside the range of ISO 5167-2: orifice of at least 0.0125 m, pipe of 0.05 to 1 m, diameter ratio of 0.1 to 0.75.", AssertionLevel.warning);
  assert(Re >= 5000, "Orifice plate: the discharge coefficient is less accurate, because the Reynolds number in the pipe is below 5000, the lower limit of ISO 5167-2.", AssertionLevel.warning);
//=============================================================================================
//Density and viscosity at the inlet. The volumes of the phases add up
//Each phase is calculated only if it is there: some compounds have data for one phase only
  MW = sum(xin_pc[1, :] .* C[:].MW);
  v = (if noEvent(xvapin < 1 - 1e-10) then (1 - xvapin) * sum(xin_pc[2, i] / OMChemSim.Files.ThermodynamicFunctions.LiquidDensity(C[i].LiqDen, C[i].Tc, Tin) for i in 1:Nc) else 0) + (if noEvent(xvapin > 1e-10) then xvapin * Zvap * Modelica.Constants.R * Tin / Pin else 0);
  rho = 1e-3 * MW / v;
  muliq = if noEvent(xvapin < 1 - 1e-10) then sum(xin_pc[2, i] * OMChemSim.Files.TransportProperties.PhaseViscosity(C[i].LiqVis, C[i].VapVis, C[i].Tc, Tin, 0) for i in 1:Nc) else 0;
  muvap = if noEvent(xvapin > 1e-10) then sum(xin_pc[3, i] * OMChemSim.Files.TransportProperties.PhaseViscosity(C[i].LiqVis, C[i].VapVis, C[i].Tc, Tin, 1) for i in 1:Nc) else 0;
  mu = if noEvent(xvapin <= 1e-10) then muliq elseif noEvent(xvapin >= 1 - 1e-10) then muvap else 1 / ((1 - xvapin) / muliq + xvapin / muvap);
//=============================================================================================
//Pressure difference between the taps
  Fm = 1e-3 * MW * Fin;
  Re = 4 * Fm / (Modelica.Constants.pi * D * mu);
  Cd = OMChemSim.Files.OtherFunctions.OrificeCoefficient(Re, beta, D, Taps);
  Pdel_tap = (1 - beta ^ 4) / (2 * rho) * (Fm / (CorrFactor * Cd * Modelica.Constants.pi / 4 * (beta * D) ^ 2)) ^ 2;
//A part of it is recovered behind the plate; the rest is the pressure drop of the stream
  Pdel = Pdel_tap * (sqrt(1 - beta ^ 4 * (1 - Cd ^ 2)) - Cd * beta ^ 2) / (sqrt(1 - beta ^ 4 * (1 - Cd ^ 2)) + Cd * beta ^ 2);
//=============================================================================================
  Fin = Fout;
//material balance
  Hin = Hout;
//energy balance
  assert(Pdel < Pin, "Orifice plate: the pressure drop " + String(Pdel) + " Pa is larger than the inlet pressure " + String(Pin) + " Pa. The orifice is too small for this flow.");
  Pout = if ValidSize and noEvent(Pdel < Pin) then Pin - Pdel else Pin;
//pressure calculation
  Tin + Tdel = Tout;
//temperature calculation
  assert(xvapin <= 1e-10 or Pdel_tap <= 0.05 * Pin, "Orifice plate: the pressure difference is more than 5 % of the inlet pressure. The expansion of the vapour is not calculated, so the pressure difference is too low.", AssertionLevel.warning);
  annotation(
    Documentation(info = "<html><head></head><body><p>The <b>Orifice Plate</b> is a plate with a round hole in a pipe. It is used to measure the flow: the pressure difference between two taps, one on each side of the plate, depends on the flow.</p>
<p>It has two material streams:</p><ol><li>feed stream <b>In</b></li><li>outlet stream <b>Out</b></li></ol>
<p>Enter in the tab <b>Orifice Specifications</b>:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Parameter</th><th>Meaning</th></tr>
<tr><td>Dpipe</td><td>Inside diameter of the pipe, m</td></tr>
<tr><td>Dori</td><td>Diameter of the orifice, m</td></tr>
<tr><td>Taps</td><td>Position of the pressure taps, <a href=\"modelica://OMChemSim.Types.OrificeTaps\">OMChemSim.Types.OrificeTaps</a>: Corner, Flange (default) or Radius</td></tr>
<tr><td>CorrFactor</td><td>Correction factor of the discharge coefficient, for example from a calibration (default 1)</td></tr>
<tr><td>Zvap</td><td>Compressibility factor of a vapour at the inlet, for its density (default 1, ideal gas)</td></tr>
</table>
<p>The results are:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Variable</th><th>Meaning</th></tr>
<tr><td>Pdel_tap</td><td>Pressure difference between the taps, which the instrument measures, Pa</td></tr>
<tr><td>Pdel</td><td>Pressure drop of the stream, Pa. It is smaller, because a part of the pressure is recovered behind the plate</td></tr>
<tr><td>Cd</td><td>Discharge coefficient</td></tr>
<tr><td>Re</td><td>Reynolds number in the pipe</td></tr>
</table>
<p><b>Flow from a measured pressure difference:</b> do not give the flow of the feed, and give <b>Pdel_tap</b> in the equation section instead.</p>
<p>The discharge coefficient and the pressure drop come from ISO 5167-2, for a concentric, square-edged plate in a horizontal pipe (see <a href=\"modelica://OMChemSim.Files.OtherFunctions.OrificeCoefficient\">OrificeCoefficient</a>). A warning appears outside its range. The expansion of a vapour is not included, so for a vapour the pressure difference should be small compared with the pressure. The enthalpy does not change.</p>
<p>Examples: <a href=\"modelica://OMChemSim.Examples.OrificePlate\">Orifice Plate Examples</a>.</p></body></html>"));
end OrificePlate;
