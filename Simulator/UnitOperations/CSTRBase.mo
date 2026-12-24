within Simulator.UnitOperations;

partial model CSTRBase "Continuous stirred tank reactor without a thermodynamic package: extend it together with one (CSTR uses Raoult's law)"
  //===============================================================================
  //Header Files and Parameters
  import data = Simulator.Files.ChemsepDatabase;
  parameter data.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  import Simulator.Files.*;
  import Simulator.Files.ThermodynamicFunctions.*;
  extends Simulator.Files.Icons.CSTR;
  parameter Simulator.Types.ReactorMode OperatingMode = Simulator.Types.ReactorMode.Isothermal "Thermal mode: isothermal, outlet temperature Tdef, adiabatic, or a specified heat duty" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter String Mode = "" "Deprecated, removed in version 3.0: use OperatingMode. If set, it overrides OperatingMode: ''Isothermal'', ''Define_Out_Temperature'', ''Adiabatic''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.ReactorMode OperatingMode_used = if Mode == "Isothermal" then Simulator.Types.ReactorMode.Isothermal elseif Mode == "Define_Out_Temperature" then Simulator.Types.ReactorMode.OutletTemperature elseif Mode == "Adiabatic" then Simulator.Types.ReactorMode.Adiabatic else OperatingMode "OperatingMode, or the value given by the deprecated Mode" annotation(Evaluate = true);
public
  parameter Integer Nc "Number of Components" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  //parameter Integer Nr "Number of Reactions";
  // parameter Integer BC_r[Nr] "Base component";
  parameter Real Pdel(unit = "Pa") "Pressure Drop" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real Tdef(unit = "K") "Define outlet Temperature , applicable if Define_Out_Temperature mode is chosen" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  //parameter Real Coef_cr[Nc, Nr] "Stochiometry";
  parameter Simulator.Types.ReactionPhase ReactingPhase = Simulator.Types.ReactionPhase.Mixture "Phase in which the reaction takes place: mixture, liquid or vapour" annotation(
    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real Phase = 0 "Deprecated, removed in version 3.0: use ReactingPhase. If set (not 0), it overrides ReactingPhase: 1-Mixture, 2-Liquid, 3-Vapour" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.ReactionPhase ReactingPhase_used = if Phase == 1 then Simulator.Types.ReactionPhase.Mixture elseif Phase == 2 then Simulator.Types.ReactionPhase.Liquid elseif Phase == 3 then Simulator.Types.ReactionPhase.Vapour else ReactingPhase "ReactingPhase, or the value given by the deprecated Phase" annotation(Evaluate = true);
public
  parameter Real VHspace(unit = "m3") = 0 "Reactor Headspace" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real V(unit = "m3") "Reactor Volume" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real Tguess(unit = "K") = 298.15 "Guess for the outlet temperature (adiabatic or heat-duty operation)" annotation(
    Dialog(tab = "Reactor Specifications", group = "Initial Guesses"));
  parameter Real Xguess(unit = "1") = 0.9 "Guess for the conversion of the base component (where there are several steady states, it steers which one the solver finds)" annotation(
    Dialog(tab = "Reactor Specifications", group = "Initial Guesses"));
  //===============================================================================
  //Model Variables
  Real Pin(unit = "Pa") "Inlet Pressure";
  Real Tin(unit = "K") "Inlet Temperature";
  Real Pout(unit = "Pa") "Outlet Pressure";
  Real Tout(unit = "K", min = 0, start = Tguess) "Outlet Temperature";
  Real Hin(unit = "kJ/kmol") "Mixture Mol Enthalpy in the inlet";
  Real Hout(unit = "kJ/kmol") "Mixture Mol Enthalpy in the outlet";
  Real Fin(unit = "mol/s") "Inlet total mole flow";
  Real Fout_p[3](each unit = "mol/s") "Outlet total mole flow";
  Real Fout_pc[3, Nc](each unit = "mol/s") "Component mole flow at outlet";
  Real xin_pc[1, Nc](each unit = "1") "Component mole fraction at inlet";
  Real xout_pc[3, Nc](each unit = "1") "Component mol-frac at outlet";
  Real Q(unit = "W") "Energy supplied/removed";
  Real Hr(unit = "kJ/kmol") "Heat of Reaction";
  Real VFrac;
  Real C_c[Nc](each unit = "mol/m3") "Concentration of Component";
  Real rholiq_c[Nc](each unit = "mol/m3");
  Real rholiq(unit = "mol/m3", start = Nc / sum({1 / Dens(C[i].LiqDen, C[i].Tc, Tguess, 101325) for i in 1:Nc}));
  Real Fvout_p[3](each unit = "m3/s") "Mixture Volumetric Flow rate";
  Real FO_cr[Nc, Nr](each unit = "mol/s") "Inlet Flow";
  Real F_cr[Nc, Nr](each unit = "mol/s") "Outlet Flow";
  //The conversion is the preferred iteration variable, so that Xguess steers which steady state is found where there are several
  Real X(unit = "1", start = Xguess) "Conversion of Base componet" annotation(
    __OpenModelica_tearingSelect = TearingSelect.prefer);
  Real k_r[Nr] "Rate constant";
  Real r_r[Nr](each unit = "mol/(m3.s)") "Rate of Reaction";
  Real VRxn(unit = "m3", start = V) "Volume of Reaction Mixture";
  //Outlet state (T, P, F_p, x_pc, xvap, phase enthalpies), split into phases below
  extends Simulator.Files.Models.PhaseProperties(T(start = Tguess), x_pc(each start = 1 / Nc));
  //===============================================================================
  //Instatiation of Connectors
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-94, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-98, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {94, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {0, -44}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -142}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  extends Simulator.Files.Models.ReactionManager.KineticReaction(Nr = 1, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {0.5}, Ef_r = {0});


equation
  assert(Mode == "" or Mode == "Isothermal" or Mode == "Define_Out_Temperature" or Mode == "Adiabatic", "CSTR: Mode = \"" + Mode + "\" is not one of \"Isothermal\", \"Define_Out_Temperature\", \"Adiabatic\". Better: leave Mode empty and set OperatingMode = Simulator.Types.ReactorMode.Isothermal, OutletTemperature or Adiabatic.");
  assert(Phase == 0 or Phase == 1 or Phase == 2 or Phase == 3, "CSTR: Phase = " + String(Phase) + " is not one of 1 (mixture), 2 (liquid), 3 (vapour). Better: leave Phase at 0 and set ReactingPhase = Simulator.Types.ReactionPhase.Mixture, Liquid or Vapour.");
  assert(sum(abs(Ab_r)) <= 0, "CSTR: only irreversible reactions are supported (Ab_r = 0).");
  assert(Nr == 1, "CSTR: only one reaction is supported (Nr = 1).");
//===============================================================================
//Connector-Equations
  In.P = Pin;
  In.T = Tin;
  In.F = Fin;
  In.H = Hin;
  In.x_pc[1, :] = xin_pc[1, :];
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout_p[1];
  Out.H = Hout;
  Out.x_pc[1, :] = xout_pc[1, :];
  En.Q = Q;
//===============================================================================
//Flash of Outlet Stream
  T = Tout;
  P = Pout;
  x_pc = xout_pc;
  Fout_p = F_p;
  F_p[1] = F_p[2] + F_p[3];
  //Phase split with the regions of Flash and MaterialStream (retrograde vapour included), explicit in the
  //K-values, so that the temperature and conversion are solved without every phase composition as an unknown
  //(x_pc element by element: OpenModelica 1.27 can read the slice x_pc[1, :] from the wrong memory in an array of reactors)
  xvap = Simulator.Files.ThermodynamicFunctions.VapourFraction(Nc, {x_pc[1, i] for i in 1:Nc}, K_c, P, Pbubl, Pdew, retrograde);
  for i in 1:Nc loop
    x_pc[2, i] = if xvap < 1 then x_pc[1, i] / (1 + xvap * (K_c[i] - 1)) else 0;
    x_pc[3, i] = if xvap > 0 then K_c[i] * x_pc[1, i] / (1 + xvap * (K_c[i] - 1)) else 0;
  end for;
//===============================================================================
//Physical solution only
  assert(Fin <= 0 or min({Fout_pc[1, i] for i in 1:Nc}) >= -1e-6 * Fin, "CSTR: a component's outlet flow is negative, which is not a physical solution. Either the solver found a spurious root (set Tguess and Xguess closer to the expected answer), or the rate law lets a reactant run out (an order of 0 in a reactant that is limiting) and no physical steady state exists.");
//===============================================================================
//Mole Balance
  FO_cr[:, 1] = xin_pc[1, :] * Fin;
  for i in 1:Nc loop
    F_cr[i, 1] = FO_cr[i, 1] + Coef_cr[i, 1] * FO_cr[BC_r[1], 1] * X / abs(Coef_cr[BC_r[1], 1]);
  end for;
  //Consumption of the base component = rate x reacting volume (no division by the rate, which may be 0)
  FO_cr[BC_r[1], 1] * X = r_r[1] * VRxn;
  sum(F_cr[:, 1]) = Fout_p[1];
  for i in 1:Nc loop
    xout_pc[1, i] = F_cr[i, Nr] / Fout_p[1];
    Fout_pc[:, i] = Fout_p[:] .* xout_pc[:, i];
  end for;
  k_r[:] = Simulator.Files.Models.ReactionManager.Arhenious(Nr, Af_r[:], Ef_r[:], Tout);
//===============================================================================
//Calculation of Mixer Density and Volumetric Flowrate
  for i in 1:Nc loop
    rholiq_c[i] = Simulator.Files.ThermodynamicFunctions.Dens(C[i].LiqDen, C[i].Tc, Tout, Pout);
  end for;
//Liquid density of the liquid phase, or of the whole mixture where there is no liquid (any finite value then)
rholiq = if Fout_p[2] > 1e-12 * Fin then 1 / sum(xout_pc[2, :] ./ rholiq_c[:]) else 1 / sum(xout_pc[1, :] ./ rholiq_c[:]);
Fvout_p[1] = Fvout_p[2] + Fvout_p[3];
Fvout_p[2] = Fout_p[2] / rholiq;
Fvout_p[3] = (Fout_p[3] * 8.314 * Tout) / Pout;
//===============================================================================
//Volume of Reaction
  if ReactingPhase_used == Simulator.Types.ReactionPhase.Mixture then
    VRxn = V;
    VFrac = 0;
    //Fout_pc[1, :] / Fvout_p[1], written with phase fractions so that it stays finite during the iterations
    C_c[:] = xout_pc[1, :] ./ ((1 - xvap) / rholiq + xvap * 8.314 * Tout / Pout);
  elseif ReactingPhase_used == Simulator.Types.ReactionPhase.Liquid then
    VRxn = V * VFrac;
    VFrac = Fvout_p[2] / Fvout_p[1];
    //Fout_pc[2, :] / Fvout_p[2], written so that it is 0, not 0/0, when there is no liquid
    C_c[:] = xout_pc[2, :] .* rholiq;
  else
    VRxn = V * VFrac;
    VFrac = Fvout_p[3] / Fvout_p[1];
    C_c[:] = P .* xout_pc[3, :] / (8.314 * T);
  end if;
//===============================================================================
//Rate Equation
  for i in 1:Nr loop
    r_r[i] = k_r[i] * product(C_c[:] .^ DO_cr[:, i]);
  end for;
  Pout = Pin - Pdel;
//===============================================================================
//Energy Balance
//With the outlet enthalpy from the reactor's own flash (H_p[1]), so the downstream stream is solved afterwards, not together with the reactor
//===============================================================================
//Isothermal Operation
  if OperatingMode_used == Simulator.Types.ReactorMode.Isothermal then
    Hr = Hr_r[1] * FO_cr[BC_r[Nr], Nr] .* X;
    Fin * Hin - Fout_p[1] * H_p[1] + Q - Hr = 0;
    Tin = Tout;
//===============================================================================
//Outlet Temperature Defined
  elseif OperatingMode_used == Simulator.Types.ReactorMode.OutletTemperature then
    Tout = Tdef;
    Hr = Hr_r[1] * FO_cr[BC_r[Nr], Nr] .* X;
    Fin * Hin - Fout_p[1] * H_p[1] + Q - Hr = 0;
//===============================================================================
//Heat duty specified (an equation for Q, or through the energy stream)
  elseif OperatingMode_used == Simulator.Types.ReactorMode.HeatDuty then
    Hr = Hr_r[1] * FO_cr[BC_r[Nr], Nr] .* X;
    Fin * Hin - Fout_p[1] * H_p[1] + Q - Hr = 0;
//===============================================================================
//Adiabatic Operation
  else
    Q = 0;
    Hr = Hr_r[1] * FO_cr[BC_r[Nr], Nr] .* X;
    Fin * Hin + Q = Fout_p[1] * H_p[1] + Hr;
  end if;
//===============================================================================
  annotation(
    Documentation(info = "<html><head></head><body><p>Body of the <a href=\"modelica://Simulator.UnitOperations.CSTR\">CSTR</a> model without a thermodynamic package. <code>CSTR</code> extends it with Raoult's law. For other thermodynamics, extend it together with the package, for example</p><pre>model CSTR_NRTL
  extends Simulator.UnitOperations.CSTRBase;
  extends Simulator.Files.ThermodynamicPackages.NRTL;
end CSTR_NRTL;</pre></body></html>"));
end CSTRBase;
