within OMChemSim.UnitOperations.PFR;

 model PFR "Model of a Plug Flow Reactor to calculate the outlet stream mole fraction of components while describing chemical reactions in continuous, flowing systems of cylindrical geometry"          
//=========================================================================
  //Header Files and Parameters
        extends OMChemSim.Files.Icons.PFR;
        import OMChemSim.Files.*;
        import OMChemSim.Files.ThermodynamicFunctions.*; 
        parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
        parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
        parameter Real Zv = 1 "Compressibility factor of the vapour" annotation(
    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
   
//        parameter Integer Nr "Number of reactions" annotation(
//    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter OMChemSim.Types.ReactionPhase ReactingPhase = OMChemSim.Types.ReactionPhase.Mixture "Phase in which the reaction takes place: mixture, liquid or vapour" annotation(
    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter String Phase = "" "Deprecated, removed in version 3.0: use ReactingPhase. If set, it overrides ReactingPhase: ''Mixture'', ''Liquid'', ''Vapour''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.ReactionPhase ReactingPhase_used = if Phase == "Mixture" then OMChemSim.Types.ReactionPhase.Mixture elseif Phase == "Liquid" then OMChemSim.Types.ReactionPhase.Liquid elseif Phase == "Vapour" then OMChemSim.Types.ReactionPhase.Vapour else ReactingPhase "ReactingPhase, or the value given by the deprecated Phase" annotation(Evaluate = true);
public
  parameter OMChemSim.Types.ReactorMode OperatingMode = OMChemSim.Types.ReactorMode.Isothermal "Thermal mode: isothermal, outlet temperature Tdef, adiabatic, or a specified heat duty" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter String Mode = "" "Deprecated, removed in version 3.0: use OperatingMode. If set, it overrides OperatingMode: ''Isothermal'', ''Define Outlet Temperature'', ''Adiabatic''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.ReactorMode OperatingMode_used = if Mode == "Isothermal" then OMChemSim.Types.ReactorMode.Isothermal elseif Mode == "Define Outlet Temperature" then OMChemSim.Types.ReactorMode.OutletTemperature elseif Mode == "Adiabatic" then OMChemSim.Types.ReactorMode.Adiabatic else OperatingMode "OperatingMode, or the value given by the deprecated Mode" annotation(Evaluate = true);
public
  parameter OMChemSim.Types.KineticBasis RateBasis = OMChemSim.Types.KineticBasis.MolarConcentration "Basis of the concentrations in the rate law: molar or mass concentration, mole or mass fractions" annotation(
    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter String Basis = "" "Deprecated, removed in version 3.0: use RateBasis. If set, it overrides RateBasis: ''Molar Concentration'', ''Mass Concentration'', ''Molar Fractions'', ''Mass Fractions''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.KineticBasis RateBasis_used = if Basis == "Molar Concentration" then OMChemSim.Types.KineticBasis.MolarConcentration elseif Basis == "Mass Concentration" then OMChemSim.Types.KineticBasis.MassConcentration elseif Basis == "Molar Fractions" then OMChemSim.Types.KineticBasis.MoleFraction elseif Basis == "Mass Fractions" then OMChemSim.Types.KineticBasis.MassFraction elseif Basis == "Mass Fraction" then OMChemSim.Types.KineticBasis.MassFraction else RateBasis "RateBasis, or the value given by the deprecated Basis" annotation(Evaluate = true);
public
        parameter Real Tdef(unit = "K") = 298.15 "Outlet temperature, if OperatingMode = OutletTemperature" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
        parameter Real Pdel(unit = "Pa") = 0 "Pressure drop" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
        parameter Integer Base_C = BC_r[1] "Base component";
  //=========================================================================
  //Model Variables
        Integer Phaseindex;
        //Inlet Stream Variables
        Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
        Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
        Real Fin_pc[3, Nc](each unit = "mol/s", each min = 0, start=transpose(fill({Fg,Fliqg,Fvapg},Nc))) "Inlet stream components molar flow rate in phase";
        Real Fin_p[3](each unit = "mol/s", each min = 0,start={Fg,Fliqg,Fvapg}) "Inlet stream molar flow rate in phase";
        Real xin_pc[3, Nc](each unit = "1", each min = 0, each max = 1, start={xg,xg,xg}) "Inlet stream mole fraction";
        Real Hin(unit = "kJ/kmol",start=Htotg) "Inlet stream enthalpy";
        Real Sin(unit = "kJ/(kmol.K)") "Inlet stream entropy";
        Real xvapin(unit = "1", min = 0, max = 1, start = xvapg) "Inlet stream vapor phase mole fraction";
        Real Cin_c[Nc] "Inlet value of each component in the rate basis: mol/m3, kg/m3 or a fraction";
        Real Fin_c[Nc](each min = 0, each start = Fg) "Inlet Mole Flow";
        Real vm_c[Nc](each unit = "m3/mol") "Molar volume of each component in the reacting phase, for the change in volumetric flow along the reactor (zero for a two-phase mixture: volumetric flow held constant)";
        //Outlet Stream variables
        Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
        Real Pout(unit = "Pa", min  = 0, start = Pg) "Outlet stream pressure";
        Real Fout_p[3](each unit = "mol/s", each min = 0, start={Fg,Fliqg,Fvapg}) "Outlet stream molar flow rate";
        Real Fout_pc[3, Nc](each unit = "mol/s", each min = 0, start=transpose(fill({Fg,Fliqg,Fvapg},Nc))) "Outlet stream components molar flow rate";
        Real xout_pc[3, Nc](each min = 0,start={xg,xg,xg}) "Mole Fraction of Component in outlet stream";
        Real Hout(unit = "kJ/kmol",start=Htotg) "Outlet stream molar enthalpy";
        Real Sout(unit = "kJ/(kmol.K)") "Outlet stream molar entropy";
        Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapor phase mole fraction";

        Real MWout_p[3](each unit = "kg/kmol") "Outlset stream molecular weight in phase";
        Real Fmin_p[3](each unit = "kg/s",start={Fg,Fliqg,Fvapg}) "Inlet stream mass flow rate";
        Real xm_pc[3, Nc](each unit = "1",start={xg,xg,xg}) "Component mass fraction in phase";
        Real MW_p[3](each unit = "kg/kmol")"Molecular weight of phase";
        Real Fv_p[3](each unit = "m3/s", start={Fg,Fliqg,Fvapg}) "Inlet volumetric flow of each phase";
        //Phase and Total Densities
        Real rholiq_c[Nc](each unit = "kg/m3") "Components density in liquid phase";
        Real rholiq(unit = "kmol/m3") "Liquid phase molar density";
        Real rhovap_c[Nc](each unit = "kg/m3") "Components density in vapor phase";
        Real rhovap(unit = "kmol/m3") "Vapour phase molar density";
        Real rho(unit = "kg/m3") "Mixture density";
        //Outlet
        Real Fout_c[Nc](each unit = "mol/s", each min = 0, each start = 100) "Outlet Mole Flow";      
        Integer n "Order of the Reaction";
        Real k_r[Nr] "Rate constant";
        Real Hr(unit = "W") "Heat released by the reaction (extent of reaction times heat of reaction)";
        Real Fin_cr[Nc, Nr](each unit = "mol/s") "Number of moles at initial state";
        Real X_r[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Conversion of the components in reaction";
        Real V(unit = "m3", min = 0) "Volume of the reactor";
        Real tr(unit = "s")"Residence Time";
        
        Real Deln;
        Real Foutv_p[3];
        Real Ephsilon;
        Real Cout_c[Nc];
        //Vapour Pressure at the inlet and outlet temperatures
        Real Pvapin_c[Nc];
        Real Pvapout_c[Nc];
        constant Real xvaptol = 1e-10 "Streams with a vapour fraction within xvaptol of 0 or 1 are treated as single-phase";
   
       extends OMChemSim.Files.Models.ReactionManager.KineticReaction( Nr = 1,BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {0.005}, Ef_r = {0});
        //===========================================================================================================
  //Instantiation of Connectors
    Real Q(unit = "W") "Energy supplied to the reactor (negative when heat is removed)";
        
      OMChemSim.Files.Interfaces.enConn En annotation(
          Placement(visible = true, transformation(origin = {0, -98}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
      OMChemSim.Files.Interfaces.matConn In(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-348, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-348, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
      OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {350, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {350, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
 //============================================================================================================
      extends GuessModels.InitialGuess;
     
      equation
  assert(Mode == "" or Mode == "Isothermal" or Mode == "Define Outlet Temperature" or Mode == "Adiabatic", "PFR: Mode = \"" + Mode + "\" is not one of \"Isothermal\", \"Define Outlet Temperature\", \"Adiabatic\". Better: leave Mode empty and set OperatingMode = OMChemSim.Types.ReactorMode.Isothermal, OutletTemperature or Adiabatic.");
  assert(Phase == "" or Phase == "Mixture" or Phase == "Liquid" or Phase == "Vapour", "PFR: Phase = \"" + Phase + "\" is not one of \"Mixture\", \"Liquid\", \"Vapour\". Better: leave Phase empty and set ReactingPhase = OMChemSim.Types.ReactionPhase.Mixture, Liquid or Vapour.");
  assert(Basis == "" or Basis == "Molar Concentration" or Basis == "Mass Concentration" or Basis == "Molar Fractions" or Basis == "Mass Fractions" or Basis == "Mass Fraction", "PFR: Basis = \"" + Basis + "\" is not one of \"Molar Concentration\", \"Mass Concentration\", \"Molar Fractions\", \"Mass Fractions\", \"Mass Fraction\". Better: leave Basis empty and set RateBasis = OMChemSim.Types.KineticBasis.MolarConcentration, MassConcentration, MoleFraction or MassFraction.");
//connector-Equations
    In.P = Pin;
    In.T = Tin;
    In.F = Fin_p[1];
    In.H = Hin;
    In.S = Sin;
    In.x_pc = xin_pc;
    In.xvap = xvapin;
        
    Out.P = Pout;
    Out.T = Tout;
    Out.F = Fout_p[1];
    Out.H = Hout;
    Out.S = Sout;
    Out.x_pc = xout_pc;
    Out.xvap = xvapout;
    En.Q = Q;
//Phase Equilibria
//==========================================================================================================
for i in 1:Nc loop
   Pvapin_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, Tin);
   Pvapout_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, Tout);
 end for;  
 
 if(ReactingPhase_used == OMChemSim.Types.ReactionPhase.Mixture) then
 Phaseindex=1;
 elseif(ReactingPhase_used == OMChemSim.Types.ReactionPhase.Liquid) then
 Phaseindex=2;
 else
 Phaseindex=3;
 end if;
//===========================================================================================================
//Calculation of Mass Fraction
//Average Molecular Weights of respective phases
  if xvapin <= xvaptol then
    MW_p[1] = sum(xin_pc[1, :] .* C[:].MW);
    MW_p[2] = sum(xin_pc[2, :] .* C[:].MW);
    MW_p[3] = 0;
    Fmin_p[1] = Fin_p[1] * 1E-3 * MW_p[1];
    Fmin_p[2] = Fin_p[2] * 1E-3 * MW_p[2];
    Fmin_p[3] = 0;
    xm_pc[1, :] = xin_pc[1, :] .* C[:].MW / MW_p[1];
    xm_pc[2, :] = xin_pc[2, :] .* C[:].MW / MW_p[2];
    for i in 1:Nc loop
      xm_pc[3, i] = 0;
    end for;
//Liquid Phase Density
    rholiq_c = ThermodynamicFunctions.DensityRacket(Nc, Tin, Pin, C[:].Pc, C[:].Tc, C[:].Racketparam, C[:].AF, C[:].MW, Pvapin_c[:]);
    rholiq = 1 / sum(xm_pc[2, :] ./ rholiq_c[:]) / MW_p[2];
//Vapour Phase Density
    for i in 1:Nc loop
      rhovap_c[i] = 0;
    end for;
    rhovap = 0;
//Density of Inlet-Mixture
    rho = 1 / ((1 - xvapin) / rholiq) * sum(xin_pc[1, :] .* C[:].MW);
//====================================================================================================
  elseif xvapin >= 1 - xvaptol then
    MW_p[1] = sum(xin_pc[1, :] .* C[:].MW);
    MW_p[2] = 0;
    MW_p[3] = sum(xin_pc[3, :] .* C[:].MW);
    Fmin_p[1] = Fin_p[1] * 1E-3 * MW_p[1];
    Fmin_p[2] = 0;
    Fmin_p[3] = Fin_p[3] * 1E-3 * MW_p[3];
    xm_pc[1, :] = xin_pc[1, :] .* C[:].MW / MW_p[1];
    for i in 1:Nc loop
      xm_pc[2, i] = 0;
    end for;
    xm_pc[3, :] = xin_pc[3, :] .* C[:].MW / MW_p[3];
//=========================================================================
//Calculation of Phase Densities
//Liquid Phase Density-Inlet Conditions
    for i in 1:Nc loop
      rholiq_c[i] = 0;
    end for;
    rholiq = 0;
//Vapour Phase Density
    for i in 1:Nc loop
      rhovap_c[i] = Pin / (Zv * 8.314 * Tin) * C[i].MW * 1E-3;
    end for;
    rhovap = 1 / sum(xm_pc[3, :] ./ rhovap_c[:]) / MW_p[3];
//Density of Inlet-Mixture
    rho = 1 / (xvapin / rhovap) * sum(xin_pc[1, :] .* C[:].MW);
  else
    MW_p[1] = sum(xin_pc[1, :] .* C[:].MW);
    MW_p[2] = sum(xin_pc[2, :] .* C[:].MW);
    MW_p[3] = sum(xin_pc[3, :] .* C[:].MW);
    Fmin_p[1] = Fin_p[1] * 1E-3 * MW_p[1];
    Fmin_p[2] = Fin_p[2] * 1E-3 * MW_p[2];
    Fmin_p[3] = Fin_p[3] * 1E-3 * MW_p[3];
    xm_pc[1, :] = xin_pc[1, :] .* C[:].MW / MW_p[1];
    xm_pc[2, :] = xin_pc[2, :] .* C[:].MW / MW_p[2];
    xm_pc[3, :] = xin_pc[3, :] .* C[:].MW / MW_p[3];
//=========================================================================
//Calculation of Phase Densities
//Liquid Phase Density-Inlet Conditions
    rholiq_c = ThermodynamicFunctions.DensityRacket(Nc, Tin, Pin, C[:].Pc, C[:].Tc, C[:].Racketparam, C[:].AF, C[:].MW, Pvapin_c[:]);
    rholiq = 1 / sum(xm_pc[2, :] ./ rholiq_c[:]) / MW_p[2];
//Vapour Phase Density
    for i in 1:Nc loop
      rhovap_c[i] = Pin / (Zv * 8.314 * Tin) * C[i].MW * 1E-3;
    end for;
    rhovap = 1 / sum(xm_pc[3, :] ./ rhovap_c[:]) / MW_p[3];
//Density of Inlet-Mixture
    rho = 1 / (xvapin / rhovap + (1 - xvapin) / rholiq) * sum(xin_pc[1, :] .* C[:].MW);
  end if;
//=====================================================================================================
//Phase Flow Rates
//Phase Molar Flow Rates
  Fin_p[3] = Fin_p[1] * xvapin;
    Fin_p[2] = Fin_p[1] * (1 - xvapin);
//Cin_cnent Molar Flow Rates in Phases
  Fin_pc[1, :] = Fin_p[1] .* xin_pc[1, :];
    Fin_pc[2, :] = Fin_p[2] .* xin_pc[2, :];
    Fin_pc[3, :] = Fin_p[3] .* xin_pc[3, :];
//======================================================================================================
//Phase Volumetric flow rates
  if ReactingPhase_used == OMChemSim.Types.ReactionPhase.Mixture then
    Fv_p[1] = Fmin_p[1] / rho;
    Fv_p[2] = if xvapin >= 1 - xvaptol then 0 else Fmin_p[2] / (rholiq * MW_p[2]);
    Fv_p[3] = if xvapin <= xvaptol then 0 else Fmin_p[3] / (rhovap * MW_p[3]);
  elseif ReactingPhase_used == OMChemSim.Types.ReactionPhase.Liquid then
    Fv_p[1] = Fmin_p[1] / rho;
    Fv_p[2] = Fmin_p[2] / (rholiq * MW_p[2]);
    Fv_p[3] = 0;
  else
    Fv_p[1] = Fmin_p[1] / rho;
    Fv_p[2] = 0;
    Fv_p[3] = Fmin_p[3] / (rhovap * MW_p[3]);
  end if;
//=================================================================================
//Inlet value of each component in the rate basis, from the molar flows of the reacting phase
  Fin_c[:] = Fin_pc[Phaseindex, :];
//(the same definitions as OMChemSim.UnitOperations.PFR.RateBasisValues)
  if RateBasis_used == OMChemSim.Types.KineticBasis.MolarConcentration then
    Cin_c[:] = Fin_c[:] / Fv_p[Phaseindex];
  elseif RateBasis_used == OMChemSim.Types.KineticBasis.MassConcentration then
    Cin_c[:] = Fin_c[:] .* C[:].MW * 1e-3 / Fv_p[Phaseindex];
  elseif RateBasis_used == OMChemSim.Types.KineticBasis.MoleFraction then
    Cin_c[:] = Fin_c[:] / sum(Fin_c[:]);
  else
    Cin_c[:] = Fin_c[:] .* C[:].MW / sum(Fin_c[:] .* C[:].MW);
  end if;
//================================================================================================
//Material balance on the whole stream: only the reacting phase's base component sets the extent,
//extent = X_r[Base_C] * Fin_c[Base_C] (per unit |stoichiometric coefficient of the base component|)
  for i in 1:Nc loop
    Fout_c[i] = Fin_pc[1, i] + Coef_cr[i, 1] / abs(Coef_cr[Base_C, 1]) * X_r[Base_C] * Fin_c[Base_C];
  end for;
//Conversion of the other reactants, relative to their inlet flow in the reacting phase
//(X_r[Base_C] is the specification)
  for j in 1:Nc loop
    if j <> Base_C then
      if Coef_cr[j, 1] < 0 then
        X_r[j] = (Fin_pc[1, j] - Fout_c[j]) / Fin_c[j];
      else
        X_r[j] = 0;
      end if;
    end if;
  end for;
  assert(Nr == 1, "The PFR model supports a single reaction (Nr = 1). Use OMChemSim.UnitOperations.PFR.DiscretisedPFR for several reactions.");
  assert(sum(abs(Ab_r)) <= 0, "The PFR model supports irreversible reactions only (Ab_r = 0). Use OMChemSim.UnitOperations.PFR.DiscretisedPFR for reversible reactions.");
//Reaction Manager
  n = sum(DO_cr[:]);
//Calculation of Rate Cin_cnstants
  for i in 1:Nr loop
    k_r[i] = OMChemSim.Files.Models.ReactionManager.Arhenious(Nr, Af_r[i], Ef_r[i], Tin);
  end for;
//Material Balance
  assert(Coef_cr[Base_C, 1] < 0, "PFR: the base component (component " + String(Base_C) + ") is not a reactant, its coefficient in Coef_cr is " + String(Coef_cr[Base_C, 1]) + ". Choose a reactant in BC_r.");
  for i in 1:Nc loop
    assert(Fout_c[i] >= -1e-6 * Fin_p[1], "PFR: the reaction consumes more of component " + String(i) + " than the feed contains (outlet flow " + String(Fout_c[i]) + " mol/s). Lower the conversion X_r of the base component.");
  end for;
//Initial Number of Moles
  for i in 1:Nr loop
    for j in 1:Nc loop
      if Coef_cr[j, i] > 0 then
        Coef_cr[j, i] = Fin_cr[j, i];
      else
        Coef_cr[j, i] = -Fin_cr[j, i];
      end if;
    end for;
  end for;
//Molar volume of each component in the reacting phase: the volumetric flow follows the molar flows
//along the reactor (ideal gas at constant T and P, or a liquid whose component volumes add); for a
//two-phase mixture the phase split would need a flash at each point, so the volumetric flow is held constant
  if ReactingPhase_used == OMChemSim.Types.ReactionPhase.Vapour or ReactingPhase_used == OMChemSim.Types.ReactionPhase.Mixture and xvapin >= 1 - xvaptol then
    vm_c[:] = fill(Fv_p[Phaseindex] / sum(Fin_c[:]), Nc);
  elseif ReactingPhase_used == OMChemSim.Types.ReactionPhase.Liquid or ReactingPhase_used == OMChemSim.Types.ReactionPhase.Mixture and xvapin <= xvaptol then
    vm_c[:] = C[:].MW * 1e-3 ./ rholiq_c[:];
  else
    vm_c[:] = zeros(Nc);
  end if;
//Volume from the design equation for the specified conversion of the base component
  V = OMChemSim.UnitOperations.PFR.DesignVolume(Nc, Base_C, DO_cr[:, 1], Coef_cr[:, 1], Fin_c, Fv_p[Phaseindex], C[:].MW, RateBasis_used, k_r[1], X_r[Base_C], vm_c);
 
  tr = V / Fv_p[1];
//============================================================================================================
//Calculation of Heat of Reaction at the reaction temperature
//Outlet temperature and energy stream
//Isothermal Mode
  if OperatingMode_used == OMChemSim.Types.ReactorMode.Isothermal then
    Hr = Hr_r[1] * Fin_c[Base_C] * X_r[Base_C];
    Tout = Tin;
    Q = Hr - Fin_p[1] * Hin + Fout_p[1] * Hout;
//Outlet temperature defined
  elseif OperatingMode_used == OMChemSim.Types.ReactorMode.OutletTemperature then
    Hr = Hr_r[1] * Fin_c[Base_C] * X_r[Base_C];
    Tout = Tdef;
    Q = Hr - Fin_p[1] * Hin + Fout_p[1] * Hout;
//Heat duty specified (an equation for Q, or through the energy stream)
  elseif OperatingMode_used == OMChemSim.Types.ReactorMode.HeatDuty then
    Hr = Hr_r[1] * Fin_c[Base_C] * X_r[Base_C];
    Q = Hr - Fin_p[1] * Hin + Fout_p[1] * Hout;
//Adiabatic Mode
  else
    Hr = Hr_r[1] * Fin_c[Base_C] * X_r[Base_C];
    Q = 0;
    Q = Hr - Fin_p[1] * Hin + Fout_p[1] * Hout;
  end if;
//===========================================================================================================
//Calculation of Outlet Pressure
  Pout = Pin - Pdel;
//Calculation of Mole Fraction of outlet stream
  xout_pc[1, :] = Fout_c[:] / Fout_p[1];
        sum(Fout_c[:]) = Fout_p[1];
//===========================================================================================================
  Fout_p[3] = Fout_p[1] * xvapout;
       Fout_p[2] = Fout_p[1] * (1 - xvapout);
//===========================================================================================================
//Calculation of Mass Fraction
//Average Molecular Weights of respective phases
  if xvapout <= xvaptol then
    MWout_p[1] = sum(xout_pc[1, :] .* C[:].MW);
    MWout_p[2] = sum(xout_pc[2, :] .* C[:].MW);
    MWout_p[3] = 0;
//====================================================================================================
  elseif xvapout >= 1 - xvaptol then
    MWout_p[1] = sum(xout_pc[1, :] .* C[:].MW);
    MWout_p[2] = 0;
    MWout_p[3] = sum(xout_pc[3, :] .* C[:].MW);
  else
    MWout_p[1] = sum(xout_pc[1, :] .* C[:].MW);
    MWout_p[2] = sum(xout_pc[2, :] .* C[:].MW);
    MWout_p[3] = sum(xout_pc[3, :] .* C[:].MW);
  end if;
//=====================================================================================================
//Component Molar Flow Rates in Phases
  Fout_pc[1, :] = Fout_p[1] .* xout_pc[1, :];
    Fout_pc[2, :] = Fout_p[2] .* xout_pc[2, :];
    Fout_pc[3, :] = Fout_p[3] .* xout_pc[3, :];
//==================================================================================================
//Change in conversion with change in temperature of the reactor
  Deln = sum(Coef_cr[:, :]);
      for i in 1:Nr loop
        Ephsilon = Deln / Fin_cr[Base_C, i] * xin_pc[1, Base_C];
      end for;
      if ReactingPhase_used == OMChemSim.Types.ReactionPhase.Vapour then
        Foutv_p[2] = Fv_p[2];
        Foutv_p[1] = Foutv_p[2] + Foutv_p[3];
        Foutv_p[3] = Fv_p[3] * (1 + Ephsilon * X_r[Base_C]) * (Pin / Pout) * (Tout / Tin);
        Cout_c[:] = Fout_pc[3, :] /Foutv_p[3];
      elseif ReactingPhase_used == OMChemSim.Types.ReactionPhase.Liquid then
        Foutv_p[2] = Fv_p[2];
        Foutv_p[1] = Foutv_p[2] + Foutv_p[3];
        Foutv_p[3] = Fv_p[3] * (1 + Ephsilon * X_r[Base_C]) * (Pin / Pout) * (Tout / Tin);
        Cout_c[:] = Fout_pc[2, :] / Foutv_p[2];
      else
        Foutv_p[2] = Fv_p[2];
        Foutv_p[1] = Foutv_p[2] + Foutv_p[3];
        Foutv_p[3] = Fv_p[3] * (1 + Ephsilon * X_r[Base_C]) * (Pin / Pout) * (Tout / Tin);
        Cout_c[:] = Fout_pc[1, :] / Foutv_p[1];
      end if;
  
  annotation(Icon(coordinateSystem(extent = {{-350, -100}, {350, 100}})),
      Diagram(coordinateSystem(extent = {{-350, -100}, {350, 100}})),
      __OpenModelica_Cin_cmmandLineOptions = "",
 Documentation(info = "<html><head></head><body><div style=\"font-size: 12px;\">The&nbsp;<b>Plug Flow Reactor (PFR)</b>&nbsp;is used to calculate the mole fraction of components at outlet stream when the reaction kinetics is defined.</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The plug flow reactor model have following connection ports:</span></div><div><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Two Material Streams:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">outlet stream</span></li></ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">One Energy Stream:</span></font></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">heat added</span></li></ul></ol></div></div></div><div style=\"font-size: 12px;\"><br></div><span style=\"font-size: 12px;\">To simulate a plug flow reactor, following calculation parameters must be provided:</span><div><ol style=\"font-size: 12px;\"><li>Operating Mode (<b>OperatingMode</b>)</li><li>Rate Basis (<b>RateBasis</b>)</li><li>Reacting Phase (<b>ReactingPhase</b>)</li><li>Outlet Temperature&nbsp;(<b>Tdef</b>)&nbsp;(if OperatingMode is OutletTemperature)</li><li>Number of Reactions (<b>Nr</b>)</li><li>Base Component (<b>Base_C</b>)</li><li>Stoichiometric Coefficient of Components in Reaction (<b>Coef_cr</b>)</li><li>Reaction Order (<b>DO_cr</b>)</li><li>Pre-exponential Factor (<b>Af_r</b>)</li><li>Activation Energy (<b>Ef_r</b>)</li><li>Pressure Drop (<b>Pdel</b>)</li></ol><div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><span style=\"orphans: auto; widows: auto;\">Among the above variables, the first one, the operating mode (<b>OperatingMode</b>), is of type <a href=\"modelica://OMChemSim.Types.ReactorMode\">OMChemSim.Types.ReactorMode</a> (a drop-down list in OMEdit; default Isothermal):</span></div><div style=\"orphans: 2; widows: 2;\"><ol style=\"font-size: 12px;\"><li><b>Isothermal</b>: If the reactor is operated isothermally</li><li><b>OutletTemperature</b>: If the reactor is operated at specified outlet temperature</li><li><b>Adiabatic</b>: If the reactor is operated adiabatically</li><li><b>HeatDuty</b>: If the heat added to the reactor is specified, by an equation for its heat duty Q or through the connected energy stream; the outlet temperature is calculated</li></ol><p>The older text option <b>Mode</b> (<i>\"Isothermal\"</i>, <i>\"Define Outlet Temperature\"</i> or <i>\"Adiabatic\"</i>) still works in version 2.x and overrides OperatingMode when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><div style=\"font-size: 12px;\">Second one, the rate basis (<b>RateBasis</b>), is of type <a href=\"modelica://OMChemSim.Types.KineticBasis\">OMChemSim.Types.KineticBasis</a> (default MolarConcentration):</div><div><ol><li><b>MolarConcentration</b>: the rate is in terms of molar concentrations, C<sub>i</sub> = F<sub>i</sub>/Q in mol/m<sup>3</sup></li><li><b>MassConcentration</b>: in terms of mass concentrations, F<sub>i</sub> MW<sub>i</sub>/(1000 Q) in kg/m<sup>3</sup></li><li><b>MoleFraction</b>: in terms of mole fractions of the reacting phase</li><li><b>MassFraction</b>: in terms of mass (weight) fractions of the reacting phase</li></ol><p>F<sub>i</sub> and Q are the molar flows and the volumetric flow of the reacting phase (the whole stream for Mixture). In every basis the rate -r<sub>A</sub> of the base component is in mol/(m<sup>3</sup>.s), so the units of the rate constant follow from the basis: for example, for a first-order reaction k is in 1/s with molar concentrations, in mol/(kg.s) with mass concentrations and in mol/(m<sup>3</sup>.s) with fractions. The volume comes from the design equation V = F<sub>A0</sub> &int; dX/(-r<sub>A</sub>) (<a href=\"modelica://OMChemSim.UnitOperations.PFR.DesignVolume\">DesignVolume</a>), with the molar flows following the stoichiometry exactly. Along the reactor the volumetric flow follows the molar flows: a vapour expands or contracts with the number of moles (ideal gas), and a liquid changes volume as the component volumes add, so the concentrations stay exact for a single-phase stream; for a two-phase stream (Mixture) the volumetric flow is held at its inlet value. The fractions need no volumetric flow and are exact even when the number of moles changes.</p><p>The design equation is evaluated at the inlet temperature and pressure: the rate constant uses T<sub>in</sub> and the pressure drop Pdel is applied at the outlet only. It is therefore exact for isothermal operation without pressure drop; in adiabatic operation, with a specified outlet temperature or with a pressure drop it is an approximation.</p><div>Third one, the reacting phase (<b>ReactingPhase</b>), is of type <a href=\"modelica://OMChemSim.Types.ReactionPhase\">OMChemSim.Types.ReactionPhase</a> (default Mixture):</div></div><div><ol><li><b>Mixture</b>: If the reaction is a mixed phase reaction</li><li><b>Liquid</b>: If the reaction is a liquid phase reaction</li><li><b>Vapour</b>: If the reaction is a vapour phase reaction</li></ol><p>The older text options <b>Basis</b> (<i>\"Molar Concentration\"</i>, <i>\"Mass Concentration\"</i>, <i>\"Molar Fractions\"</i> or <i>\"Mass Fractions\"</i>) and <b>Phase</b> (<i>\"Mixture\"</i>, <i>\"Liquid\"</i> or <i>\"Vapour\"</i>) still work in version 2.x and override RateBasis and ReactingPhase when set; any other text is rejected. They are on the <b>Deprecated</b> tab and will be removed in version 3.0.</p></div><div style=\"font-size: 12px;\"><br></div></div></div><div style=\"font-size: 12px;\">The other variables are of type&nbsp;<i>parameter Real.</i></div></div><div style=\"font-size: 12px;\"><div>During simulation, their values can specified directly under&nbsp;<b>Reactor Specifications and Reactions&nbsp;</b>by double clicking on the PFR model instance.</div><div><br></div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate a Plug Flow Reactor Reactor, go to&nbsp;<a href=\"modelica://OMChemSim.Examples.PFR\">Plug Flow Reactor Example</a>.</div><div><br></div></body></html>"));
  end PFR;
