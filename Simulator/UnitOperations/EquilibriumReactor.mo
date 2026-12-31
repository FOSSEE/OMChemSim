within Simulator.UnitOperations;

model EquilibriumReactor "Model of an equilibrium reactor to calculate the outlet stream mole fraction of components"

extends Simulator.Files.Icons.EquilibriumReactor;

//EquiibriumReactor Code works for all the valid phases and all modes available in DWSIM
  //The reaction basis included are PartialPressure, Activity and MoleFraction
  //The base component need not be specified and is directly calculated from an external function
  //==========================================================================================================
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  //======================================================================================
  //Connector Variables
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow rate";
  Real Hin(unit = "kJ/kmol",start=Htotg) "Inlet stream molar enthalpy";
  Real Sin(unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Inlet stream component mole fraction";
  Real xvapin;
  Real Pout(unit = "Pa", min = 0, start =Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Fout(unit = "mol/s", min = 0, start = Fg) "Outlet stream molar flow rate";
  Real Hout(unit = "kJ/kmol",start=Htotg) "Outlet stream molar enthalpy";
  Real Sout(unit = "kJ/(kmol.K)") "Outlet stream molar entropy";
  Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Outlet stream component mole fraction";
  Real xvapout;
  Real Q(unit = "W") "Energy supplied to the reactor (negative when heat is removed)";

//Model Variables
  Real Psat[Nc]"Vapour Pressure";
  Real Kmod[Nr]"Modified Equiibrium Contant";
  Real Fin_c[Nc]"Component Molar Flow Rates";
  Real Hr(unit = "W") "Heat of reaction times the extent (negative when exothermic)";
  //Model Parameters
  parameter Simulator.Types.ReactionPhase ReactingPhase = Simulator.Types.ReactionPhase.Vapour "Phase in which the reaction takes place: liquid or vapour (Mixture is not supported)" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  parameter String Phase = "" "Deprecated, removed in version 3.0: use ReactingPhase. If set, it overrides ReactingPhase: ''Liquid'', ''Vapour''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.ReactionPhase ReactingPhase_used = if Phase == "Liquid" then Simulator.Types.ReactionPhase.Liquid elseif Phase == "Vapour" then Simulator.Types.ReactionPhase.Vapour else ReactingPhase "ReactingPhase, or the value given by the deprecated Phase" annotation(Evaluate = true);
public
  parameter Simulator.Types.EquilibriumBasis KBasis = Simulator.Types.EquilibriumBasis.Activity "Basis of the equilibrium constant K: mole fraction, activity or partial pressure" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  parameter String Basis = "" "Deprecated, removed in version 3.0: use KBasis. If set, it overrides KBasis: ''MoleFraction'', ''Activity'', ''PartialPressure''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.EquilibriumBasis KBasis_used = if Basis == "MoleFraction" then Simulator.Types.EquilibriumBasis.MoleFraction elseif Basis == "Activity" then Simulator.Types.EquilibriumBasis.Activity elseif Basis == "PartialPressure" then Simulator.Types.EquilibriumBasis.PartialPressure else KBasis "KBasis, or the value given by the deprecated Basis" annotation(Evaluate = true);
public
  parameter Simulator.Types.ReactorMode OperatingMode = Simulator.Types.ReactorMode.Isothermal "Thermal mode: isothermal, outlet temperature Tdef, adiabatic, or a specified heat duty" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter String Mode = "" "Deprecated, removed in version 3.0: use OperatingMode. If set, it overrides OperatingMode: ''Isothermal'', ''OutletTemperature'', ''Adiabatic''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.ReactorMode OperatingMode_used = if Mode == "Isothermal" then Simulator.Types.ReactorMode.Isothermal elseif Mode == "OutletTemperature" then Simulator.Types.ReactorMode.OutletTemperature elseif Mode == "Adiabatic" then Simulator.Types.ReactorMode.Adiabatic else OperatingMode "OperatingMode, or the value given by the deprecated Mode" annotation(Evaluate = true);
public
  parameter Real Pdel(unit = "Pa") = 0 "Pressure drop" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real Tdef(unit = "K") = 300 "Outlet temperature, if OperatingMode = OutletTemperature" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  //Reaction Variables
  Real SC_rc[Nr,Nc]"Stoichiometric coefficients of the components";
  Real Ndel[Nr];
  Real Scabs[Nr,Nc]"Relative stoichiometry with respect to base component";
  Real Ext_r[Nr](each start=xvapg) "Moles of its base component converted by each reaction, per mole of feed";
  Real X_r[Nr,Nc]"Conversion of each reactant by all reactions together (0 if it is not in the feed)";
 //============================================================================================================
 extends Simulator.Files.Models.ReactionManager.EquilibriumReaction( Nr = 1,Coef_cr = {{-1}, {-1}, {1},{1}},Kg={0.5},T =Tout);
 Simulator.Files.Interfaces.matConn Out(Nc=Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
 Simulator.Files.Interfaces.enConn enConn annotation(
    Placement(visible = true, transformation(origin = {2, -100}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -130}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
 Simulator.Files.Interfaces.matConn In(Nc=Nc) annotation(
    Placement(visible = true, transformation(origin = {-98, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
 //=========================================================================================
equation
  assert(Mode == "" or Mode == "Isothermal" or Mode == "OutletTemperature" or Mode == "Adiabatic", "Equilibrium reactor: Mode = \"" + Mode + "\" is not one of \"Isothermal\", \"OutletTemperature\", \"Adiabatic\". Better: leave Mode empty and set OperatingMode = Simulator.Types.ReactorMode.Isothermal, OutletTemperature or Adiabatic.");
  assert(Phase == "" or Phase == "Liquid" or Phase == "Vapour", "Equilibrium reactor: Phase = \"" + Phase + "\" is not one of \"Liquid\", \"Vapour\". Better: leave Phase empty and set ReactingPhase = Simulator.Types.ReactionPhase.Liquid or Vapour.");
  assert(Basis == "" or Basis == "MoleFraction" or Basis == "Activity" or Basis == "PartialPressure", "Equilibrium reactor: Basis = \"" + Basis + "\" is not one of \"MoleFraction\", \"Activity\", \"PartialPressure\". Better: leave Basis empty and set KBasis = Simulator.Types.EquilibriumBasis.MoleFraction, Activity or PartialPressure.");
  assert(ReactingPhase_used <> Simulator.Types.ReactionPhase.Mixture, "Equilibrium reactor: ReactingPhase = Mixture is not supported. Choose Simulator.Types.ReactionPhase.Liquid or Vapour.");
//=========================================================================================
  In.P = Pin;
  In.T = Tin;
  In.F = Fin;
  In.H = Hin;
  In.S = Sin;
  In.x_pc[1, :] = xin_c;
  In.xvap = xvapin;
  Out.P = Pout;
  Out.T = Tout;
  Out.F = Fout;
  Out.H = Hout;
  Out.S = Sout;
  Out.x_pc[1, :] = xout_c;
  Out.xvap = xvapout;
  enConn.Q = Q;
 
  Pout = Pin - Pdel;
 
for i in 1:Nc loop
Psat[i] = Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP,Tout);
end for;
//Automated calculation of base component
  for i in 1:Nc loop
    Fin_c[i] = Fin * xin_c[i];
  end for;

for i in 1:Nr loop
BC_r[i] = Simulator.Files.Models.ReactionManager.BaseCalc(Nc, Fin_c, {SC_rc[i, j] for j in 1:Nc});
end for;


for j in 1:Nr loop
for i in 1:Nc loop
SC_rc[j,i] = Coef_cr[i,j];
end for;
end for;
//==========================================================================================================
  for i in 1:Nr loop
    Ndel[i] = sum(SC_rc[i, 1:Nc]);
  end for;

//Energy balance in W: Hr_r is the heat of reaction per kmol of base component (kJ/kmol = J/mol),
//Fin*Ext_r the base component converted by each reaction (mol/s)
  Hr = Fin * sum(Hr_r[:] .* Ext_r[:]);
  Q = Hout * Fout - Hin * Fin + Hr;
  if OperatingMode_used == Simulator.Types.ReactorMode.Isothermal then
    Tout = Tin;
  elseif OperatingMode_used == Simulator.Types.ReactorMode.OutletTemperature then
    Tout = Tdef;
  elseif OperatingMode_used == Simulator.Types.ReactorMode.HeatDuty then
//    the heat duty Q is specified by an equation or through the energy stream
  else
    Q = 0;
  end if;
for i in 1:Nr loop
  for j in 1:Nc loop
    Scabs[i, j] = SC_rc[i, j] / abs(SC_rc[i, BC_r[i]]);
  end for;
end for;
if ReactingPhase_used == Simulator.Types.ReactionPhase.Vapour then
  if KBasis_used == Simulator.Types.EquilibriumBasis.MoleFraction then
    for i in 1:Nr loop
      Kmod[i] = K[i];
      Kmod[i] = product((xin_c+ Ext_r * Scabs) .^ SC_rc[i, 1:Nc]) / (1 + sum(Ext_r * Scabs)) ^ sum(SC_rc[i, 1:Nc]);
    end for;
  else
    if KBasis_used == Simulator.Types.EquilibriumBasis.Activity then
      for i in 1:Nr loop
        Kmod[i] = K[i] / (Pout / 101325) ^ Ndel[i];
        Kmod[i] = product((xin_c + Ext_r * Scabs) .^ SC_rc[i, 1:Nc]) / (1 + sum(Ext_r * Scabs)) ^ sum(SC_rc[i, 1:Nc]);
      end for;
    else
      for i in 1:Nr loop
        Kmod[i] = K[i] / (Pout) ^ Ndel[i];
        Kmod[i]=product((xin_c+Ext_r * Scabs).^ SC_rc[i, 1:Nc])/(1 + sum(Ext_r * Scabs))^sum(SC_rc[i, 1:Nc]);
      end for;
    end if;
  end if;
else
  if KBasis_used == Simulator.Types.EquilibriumBasis.MoleFraction then
    for i in 1:Nr loop
      Kmod[i] = K[i];
      Kmod[i]=product((xin_c + Ext_r *Scabs).^ SC_rc[i,1:Nc])/(1 + sum(Ext_r * Scabs))^sum(SC_rc[i, 1:Nc]);
    end for;
  else
    if KBasis_used == Simulator.Types.EquilibriumBasis.Activity then
      for i in 1:Nr loop
//Ideal solution: activity = mole fraction (pure liquid standard state)
        Kmod[i] = K[i];
        Kmod[i] = product((xin_c + Ext_r * Scabs) .^ SC_rc[i, 1:Nc]) / (1 + sum(Ext_r * Scabs)) ^ sum(SC_rc[i, 1:Nc]);
      end for;
    else
      for i in 1:Nr loop
     Kmod[i] = K[i];
    Kmod[i]=product((Psat.*(xin_c + Ext_r * Scabs)).^ SC_rc[i, 1:Nc])/(1 + sum(Ext_r * Scabs))^sum(SC_rc[i, 1:Nc]);
      end for;
    end if;
  end if;
end if;

Fout = (1 + sum(Ext_r * Scabs))*Fin;
for i in 1:Nc loop
  xout_c[i] = (xin_c[i] + Ext_r * Scabs[1:Nr, i])*(Fin/Fout);
end for;

for j in 1:Nr loop
for i in 1:Nc loop
if(SC_rc[j,i]<0 and Fin_c[i] > 0) then
X_r[j,i] =((Fin *xin_c[i]) - (Fout * xout_c[i]))/(Fin * xin_c[i]);
else
X_r[j,i]=0;
end if;
end for;
end for;
//===========================================================================================================
  annotation(
    Diagram(coordinateSystem(extent = {{-100, -200}, {100, 200}})),
    Icon(coordinateSystem(extent = {{-100, -200}, {100, 200}})),
 Documentation(info = "<html><head></head><body><div>The <b>Equilibrium&nbsp;Reactor</b>&nbsp;is used to calculate the mole fraction of components at outlet stream when the equilibrium constant of the reaction is defined.</div><div><br></div><div><div style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The equilibrium model have following connection ports:</span></div><div style=\"font-size: 12px;\"><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Two Material Streams:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">outlet stream</span></li></ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">One Energy Stream:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">heat added</span></li></ul></ol></div></div></div><div><br></div>To simulate an equilibrium reactor, following calculation parameters must be provided:<div><ol><li>Operating Mode (<b>OperatingMode</b>)</li><li>Basis of the Equilibrium Constant (<b>KBasis</b>)</li><li>Reacting Phase (<b>ReactingPhase</b>)</li><li>Outlet Temperature&nbsp;(<b>Tdef</b>)&nbsp;(if OperatingMode is OutletTemperature)</li><li>Pressure Drop (<b>Pdel</b>)</li><li>Number of Reactions (<b>Nr</b>)</li><li>Stoichiometric Coefficient of Components in Reaction (<b>Coef_cr</b>)</li><li>How the Equilibrium Constant is given (<b>KSpec</b>)</li><li>Equilibrium Constant (<b>Kg</b>) (<span style=\"font-size: 12px;\">if KSpec is Constant</span>)</li><li>Temperature function coefficients (<b>A</b>&nbsp;and&nbsp;<b>B</b>)&nbsp;(<span style=\"font-size: 12px;\">if KSpec is TemperatureFunction</span>)</li></ol><div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><span style=\"orphans: auto; widows: auto;\">Among the above variables, the first one (<b>OperatingMode</b>) is of type <a href=\"modelica://Simulator.Types.ReactorMode\">Simulator.Types.ReactorMode</a> (a drop-down list in OMEdit; default Isothermal):</span></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><ol><li><b>Isothermal</b>: If the reactor is operated isothermally</li><li><b>OutletTemperature</b>: If the reactor is operated at specified outlet temperature</li><li><b>Adiabatic</b>: If the reactor is operated adiabatically</li><li><b>HeatDuty</b>: If the heat added to the reactor is specified, by an equation for its heat duty Q or through the connected energy stream; the outlet temperature is calculated</li></ol><p>The older text option <b>Mode</b> (<i>\"Isothermal\"</i>, <i>\"OutletTemperature\"</i> or <i>\"Adiabatic\"</i>) still works in version 2.x and overrides OperatingMode when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><p>The reacting phase (<b>ReactingPhase</b>) is of type <a href=\"modelica://Simulator.Types.ReactionPhase\">Simulator.Types.ReactionPhase</a> (default Vapour): <b>Liquid</b> or <b>Vapour</b>; Mixture is not supported by this reactor and is rejected. The basis of the equilibrium constant (<b>KBasis</b>) is of type <a href=\"modelica://Simulator.Types.EquilibriumBasis\">Simulator.Types.EquilibriumBasis</a> (default Activity):</p><ol><li><b>MoleFraction</b>: K is in terms of mole fractions</li><li><b>Activity</b>: K is in terms of activities (ideal: y P / 1 atm for a vapour, x for a liquid)</li><li><b>PartialPressure</b>: K is in terms of partial pressures in Pa (for a liquid, x Psat)</li></ol><p>The older text options <b>Phase</b> (<i>\"Liquid\"</i> or <i>\"Vapour\"</i>) and <b>Basis</b> (<i>\"MoleFraction\"</i>, <i>\"Activity\"</i> or <i>\"PartialPressure\"</i>) still work in version 2.x and override ReactingPhase and KBasis when set; any other text is rejected. They are on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><div><div><span style=\"orphans: auto; widows: auto;\">Mode of specifying Equilibrium Constant (<b>KSpec</b>) is of type <a href=\"modelica://Simulator.Types.EquilibriumConstantSpec\">Simulator.Types.EquilibriumConstantSpec</a> (a drop-down list in OMEdit; default Constant):</span></div><div><ol><li><b>Constant</b>: If the equilibrium constant is given directly (<b>Kg</b>)</li><li><b>TemperatureFunction</b>: If the equilibrium constant is calculated from the given function of temperature (<b>A</b>, <b>B</b>)</li></ol><p>The older text option <b>Rmode</b> (<i>\"ConstantK\"</i> or <i>\"Tempfunc\"</i>) still works in version 2.x and overrides KSpec when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p></div></div></div></div><div><p>With <b>TemperatureFunction</b>, ln K = (A<sub>1</sub> + A<sub>2</sub>T + A<sub>3</sub>T<sup>2</sup> + A<sub>4</sub> ln T)/(B<sub>1</sub> + B<sub>2</sub>T + B<sub>3</sub>T<sup>2</sup> + B<sub>4</sub> ln T), with the outlet temperature T in K and one row of A and B for each reaction.</p><p>The feed can contain products, or only products: the reaction then runs backwards if the equilibrium requires it. The conversions <b>X_r</b> are the overall conversions of the reactants, so they are negative in that case.</p></div><div><div style=\"font-size: 12px;\">The other variables are of type&nbsp;<i>parameter Real.&nbsp;</i></div></div></div><div style=\"font-size: 12px;\"><span style=\"orphans: 2; widows: 2;\">During simulation, their values can specified directly under&nbsp;</span><b style=\"orphans: 2; widows: 2;\">Reactions&nbsp;</b><span style=\"orphans: 2; widows: 2;\">tab</span><b style=\"orphans: 2; widows: 2;\">&nbsp;</b><span style=\"orphans: 2; widows: 2;\">by double clicking on the reactor model instance.</span></div><div><br></div><div><br></div><div><span style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate an Equilibrium Reactor, go to&nbsp;</span><a href=\"modelica://Simulator.Examples.EquilibriumReactor\" style=\"font-size: 12px;\">Eqilibrium Reactor Example</a><span style=\"font-size: 12px;\">.</span></div><div><span style=\"font-size: 12px;\"><br></span></div></body></html>"));
end EquilibriumReactor;
