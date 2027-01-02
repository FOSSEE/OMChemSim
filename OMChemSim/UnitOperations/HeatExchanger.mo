within OMChemSim.UnitOperations;

model HeatExchanger "Model of a heat exchanger used for two streams heat exchange"
  extends OMChemSim.Files.Icons.HeatExchanger;
  extends GuessModels.InitialGuess;  
  import OMChemSim.Files.*;
  import OMChemSim.Files.ThermodynamicFunctions.*;
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  OMChemSim.Files.Interfaces.matConn In_Hot(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-74, 38}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out_Hot(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {80, 38}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn In_Cold(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-74, -28}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, 100}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out_Cold(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {76, -30}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -100}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  //Parameters
  //Mode-I -Outlet Temperature-Hot Stream Calculaions
  parameter Real Qloss(unit = "kW") = 0 "Heat Loss" annotation(
    Dialog(tab = "Heat Exchanger Specifications", group = "Calculation Parameters"));
  parameter Real Pdelh(unit = "Pa") = 0 "Hot fluid pressure drop" annotation(
    Dialog(tab = "Heat Exchanger Specifications", group = "Calculation Parameters"));
  parameter Real Pdelc(unit = "Pa") = 0 "Cold fluid pressure drop" annotation(
    Dialog(tab = "Heat Exchanger Specifications", group = "Calculation Parameters"));
  parameter OMChemSim.Types.FlowArrangement FlowDirection = OMChemSim.Types.FlowArrangement.CounterCurrent "Flow arrangement: counter-current or co-current" annotation(
    Dialog(tab = "Heat Exchanger Specifications", group = "Calculation Parameters"));
  parameter String Mode = "" "Deprecated, removed in version 3.0: use FlowDirection. If set, it overrides FlowDirection: ''CoCurrent'', ''CounterCurrent''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.FlowArrangement FlowDirection_used = if Mode == "CounterCurrent" then OMChemSim.Types.FlowArrangement.CounterCurrent elseif Mode == "CoCurrent" then OMChemSim.Types.FlowArrangement.CoCurrent else FlowDirection "FlowDirection, or the value given by the deprecated Mode" annotation(Evaluate = true);
public
  parameter OMChemSim.Types.ExchangerCalc CalcMode = OMChemSim.Types.ExchangerCalc.TwoValues "Two values given in the equation section (such as U and A), or design from the shell and tube geometry" annotation(
    Dialog(tab = "Heat Exchanger Specifications", group = "Calculation Parameters"));
  parameter String Cmode = "" "Deprecated, removed in version 3.0: use CalcMode. If set, it overrides CalcMode: ''Design'', or for two given values ''Hot Fluid Outlet Temperature'', ''Cold Fluid Outlet Temperature'', ''Outlet Temperature'', ''Outlet Temperature UA'', ''Heat Transfer Area'', ''Efficiency''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.ExchangerCalc CalcMode_used = if Cmode == "Design" then OMChemSim.Types.ExchangerCalc.Design elseif Cmode <> "" then OMChemSim.Types.ExchangerCalc.TwoValues else CalcMode "CalcMode, or the value given by the deprecated Cmode" annotation(Evaluate = true);
public
  replaceable model State = OMChemSim.Files.Models.MixtureStateRaoult constrainedby OMChemSim.Files.Models.MixtureState "For Qmax and Eff only: thermodynamic package of the streams (default: Raoult's law)" annotation(
    choicesAllMatching = true,
    Dialog(tab = "Heat Exchanger Specifications", group = "Thermodynamics"));
    
  Real mu_c,mu_h,k_c,k_h,rho_c,rho_h,MW_h,MW_c;
  //Variables
  //Hot Stream Inlet
  Real Phin(unit = "Pa", start=Pg) "Hot inlet stream pressure";
  Real Thin(unit = "K", start=Tg) "Hot inlet stream temperature";
  Real Fhin(unit = "mol/s", start=Fg) "Hot inlet stream molar flow rate";
  Real Hhin(unit = "kJ/kmol", start=Htotg) "Hot inlet stream molar enthalpy";
  Real Shin(unit = "kJ/(kmol.K)") "Hot inlet stream molar entropy";
  Real xhin_pc[3, Nc](each unit = "1", start={xg,xg,xg}) "Hot intlet stream component mole fraction (mixture, liquid, vapour)";
  Real xvaphin(unit = "1", start=xvapg) "Hot inlet stream vapor phase mole fraction";
  //Hot Stream Outlet
  Real Phout(unit = "Pa", start=Pg) "Hot outlet stream pressure";
  Real Thout(unit = "K", start=Tg) "Hot outlet stream temperature";
  Real Fhout(unit = "mol/s", start=Fg) "Hot outlet stream molar flow rate";
  Real Hhout(unit = "kJ/kmol", start=Htotg) "Hot outlet stream molar enthalpy";
  Real Shout(unit = "kJ/(kmol.K)") "Hot outlet stream molar entropy";
  Real xhout_pc[3, Nc](each unit = "1", start={xg,xg,xg}) "Hot outlet stream component mole fraction (mixture, liquid, vapour)";
  Real xvaphout(unit = "1") "Hot outlet stream vapor phase mole fraction";
  //Cold Stream Inlet
  Real Pcin(unit = "Pa", start=Pg) "Cold inlet stream pressure";
  Real Tcin(unit = "K", start=Tg) "Cold inlet stream temperature";
  Real Fcin[1](unit = {"mol/s"}, start={Fg}) "Cold inlet stream molar flow rate";
  Real Hcin(unit = "kJ/kmol", start=Htotg) "Cold inlet stream molar enthalpy";
  Real Scin(unit = "kJ/(kmol.K)") "Cold inlet stream molar entropy";
  Real xcin_pc[3, Nc](each unit = "1") "Cold inlet stream component mole fraction (mixture, liquid, vapour)";
  Real xvapcin(unit = "1", start=xvapg) "Cold inlet stream vapor phase mole fraction";
  //Cold Stream Outlet
  Real Pcout(unit = "Pa", start=Pg) "Cold outlet stream pressure";
  Real Tcout(unit = "K", start=Tg)"Cold outlet stream temperature";
  Real couttT(unit = "K", start=Tg) ;
  Real Fcout[1](unit = {"mol/s"}, start={Fg}) "Cold outlet stream molar flow rate";
  Real Hcout(unit = "kJ/kmol", start=Htotg) "Cold outlet stream molar enthalpy";
  Real Scout(unit = "kJ/(kmol.K)") "Cold outlet stream molar entropy";
  Real xcout_pc[3, Nc](each unit = "1", start={xg,xg,xg}) "Cold outlet stream component mole fraction (mixture, liquid, vapour)";
  Real xvapcout(unit = "1", start=xvapg) "Cold outlet stream vapor phase mole fraction";
  
  Real Qact(start = 2000) "Actual Heat Load";
  Real Qmax(unit = "W") "Largest possible heat: the smaller of Qmaxh and Qmaxc";
  Real Qmaxh(unit = "W") "Heat given off by the hot stream if it left at the inlet temperature of the cold stream";
  Real Qmaxc(unit = "W") "Heat taken up by the cold stream if it left at the inlet temperature of the hot stream";
  OMChemSim.Files.Models.FlashedState hotLimit(Nc = Nc, C = C, Pg = Pg, Tg = Tg, zguess = zguess, redeclare model Equilibrium = State) "Hot stream at the inlet temperature of the cold stream";
  OMChemSim.Files.Models.FlashedState coldLimit(Nc = Nc, C = C, Pg = Pg, Tg = Tg, zguess = zguess, redeclare model Equilibrium = State) "Cold stream at the inlet temperature of the hot stream";
  Real Hhid(unit = "kJ/kmol") "Hot inlet stream molar enthalpy with Raoult's law, to detect another package";
  Real Hcid(unit = "kJ/kmol") "Cold inlet stream molar enthalpy with Raoult's law, to detect another package";
  Real Hdel;
  //Heat Exchanger Effeciency
  Real Eff(start=xliqg) "Heat exchanger efficiency: heat transferred in % of the largest possible heat Qmax";
  //LMTD
  Real Tdel1(start = Tg), Tdel2(start = Tg);
  Real LMTDf "Final Log Mean Temperature Difference";
  Real F(unit = "1") "Design mode: correction factor of the log mean temperature difference for the shell and tube passes (1 in the other modes)";
  Real LMTD"LMTD estimated by other modes";
  //Global Heat Transfer Coefficient
  Real U(start=Fg),Uf(start=Fg);
  //Heat Transfer A
  Real Af(unit = "m2") "Final Heat Transfer Area";
  Real A;
  
  //==========================================================================================================
  //Mode-4-NTU Method-when both the outlet temperatures are unknown
  //Heat Capacity Rate for hot and cold fluid
  Real Cc, Ch;
  //Number of Transfer Units for Hot Side and Cold Side
  Real Ntuc, Ntuh;
  //Heat Capacity Ratio for hot and cold side
  Real Rc, Rh;
  //Effectiveness Factor
  Real Effc, Effh;
 //==============================================================================================================
  //==============================================================================================================
  parameter OMChemSim.Types.TubeSideFluid TubeFluid = OMChemSim.Types.TubeSideFluid.Cold "Fluid in the tubes: cold or hot" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter String Case = "" "Deprecated, removed in version 3.0: use TubeFluid. If set, it overrides TubeFluid: ''Cold in Tube'', ''Hot in Tube''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.TubeSideFluid TubeFluid_used = if Case == "Cold in Tube" then OMChemSim.Types.TubeSideFluid.Cold elseif Case == "Hot in Tube" then OMChemSim.Types.TubeSideFluid.Hot else TubeFluid "TubeFluid, or the value given by the deprecated Case" annotation(Evaluate = true);
public
  //Case -Refers to the type of Fluid in the Tubes
  //Case-1 - Cold Fluid in Tubes
  //Case-2 - Hot  Fluid in Tubes

  parameter OMChemSim.Types.TubeLayout TubePattern = OMChemSim.Types.TubeLayout.Square "Tube layout: triangle, rotated triangle, square or rotated square" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter String Layout = "" "Deprecated, removed in version 3.0: use TubePattern. If set, it overrides TubePattern: ''Square'', ''Triangle'', ''Rotated Triangle'', ''Rotated Square''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter OMChemSim.Types.TubeLayout TubePattern_used = if Layout == "Triangle" then OMChemSim.Types.TubeLayout.Triangle elseif Layout == "Rotated Triangle" then OMChemSim.Types.TubeLayout.RotatedTriangle elseif Layout == "Square" then OMChemSim.Types.TubeLayout.Square elseif Layout == "Rotated Square" then OMChemSim.Types.TubeLayout.RotatedSquare else TubePattern "TubePattern, or the value given by the deprecated Layout" annotation(Evaluate = true);
public
  //Layout - Referes to the Tube Layout arrangment
  //Layout-1 - Triangle
  //Layout-2 - Rotated Triangle
  //Layout-3 - Square
  //Layout-4 - Rotated Square
   
   
  //Mass Parameters
   Real MWhin,MWcin,MWhout,MWcout;
   Real Cph_pc[3,Nc], Cpc_pc[3,Nc],Cph_p[3],Cpc_p[3],Cphin,Cpcin; 
   Real Fmhin,Fmcin;
   
  //Design Rating Parameters and Variables
  Real f1,f2,f3,f4,f5;
  
  
  //Parameters used to compute LMTD correction factor
  Real R(start=6);
  Real P(start=5);
  Real Thm(unit = "K") "Mean temperature of the hot fluid, for its properties", Tcm(unit = "K") "Mean temperature of the cold fluid, for its properties";
  Real LMTDr(start=20) "Log mean temperature difference, for counter-current flow if there are several tube passes";
  Real Tdel3(start=20);
  Real Tdel4(start=30);
  Real LMTDc(start=30) "Corrected Log Mean Temperature Difference";
  
  //Heat Exchanger Geometry
  //Tube-Side Specifications
  parameter Real Do(unit = "mm") = 19.04999 "Tube External diameter" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real Di(unit = "mm") = 14.83004 "Tube Internal Diameter" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real L(unit = "m") = 6.5 "Tube Length" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real Pt(unit = "mm") = 25.39999 "Tube Spacing" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real n(unit = "1") = 2 "Tube Passes per Shell" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real Nts(unit = "1") =500 "Tubes per Shell" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real Tube_F(unit = "m2.K/W") = 0.00035222 "Fouling Fractor" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real kt(unit = "W/(m.K)") = 70 "Thermal Conductivity" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  parameter Real Epsilon(unit = "mm") = 0.045 "Roughness" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Tube Specifications"));
  
  //===========================================================================================
  //Shell Side Specifications
  parameter Real Shells(unit = "1") = 1 "Shells in Series" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Shell Specifications"));
  parameter Real nt(unit = "1") = 1 "Shell Passes per Shell" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Shell Specifications"));
  parameter Real Dsi(unit = "mm") = 736.5996 "Shell Internal Diameter" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Shell Specifications"));
  parameter Real Baffle_Cut = 25 "Baffle cut, % of the shell diameter" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Shell Specifications"));
  parameter Real Baffle_Spacing(unit = "mm") = 406.40003 "Baffle Spacing" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Shell Specifications"));
  parameter Real Shell_F(unit = "m2.K/W") = 0.0005283309 "Fouling Factor" annotation(
    Dialog(tab = "Shell and Tube Exchanger Properties", group = "Shell Specifications"));
  //==========================================================================================
  //Thermo-Physical Properties evaluated at repsective temperatures
  //==============================================================================================
  //Density of individual components in units = mol/m^3
  Real rho1[Nc](each unit = "mol/m3");
  Real rho2[Nc](each unit = "mol/m3");
  Real rho3[Nc](each unit = "mol/m3");
  Real rho4[Nc](each unit = "mol/m3");
  //Density of Inlet and Outlet Streams in units = kg/m^3
  Real rho_cin(unit = "kg/m3");
  Real rho_hin(unit = "kg/m3");
  Real rho_cout(unit = "kg/m3");
  Real rho_hout(unit = "kg/m3");
  //Viscocity of individual components in units = Pas
  Real mu1[Nc](each unit = "Pa.s");
  Real mu2[Nc](each unit = "Pa.s");
  Real mu3[Nc](each unit = "Pa.s");
  Real mu4[Nc](each unit = "Pa.s");
  //Viscocity of Inlet and Outlet Streams in units = Pas
  Real mu_cin(unit = "Pa.s");
  Real mu_hin(unit = "Pa.s");
  Real mu_cout(unit = "Pa.s");
  Real mu_hout(unit = "Pa.s");
  //Thermal Conductivity of induvidual components in units = W/m.K
  Real k1[Nc](each unit = "W/(m.K)");
  Real k2[Nc](each unit = "W/(m.K)");
  Real k3[Nc](each unit = "W/(m.K)");
  Real k4[Nc](each unit = "W/(m.K)");
  //Thermal Conductivity of Inlet and Outlet streams in units = W/m.K
  Real k_cin(unit = "W/(m.K)");
  Real k_hin(unit = "W/(m.K)");
  Real k_cout(unit = "W/(m.K)");
  Real k_hout(unit = "W/(m.K)");
  //==============================================================================================
  Real Area(unit = "m2") "Flow area in the inner section of the tubes";
  Real Atc;
     
  Real E_D "Roughness Factor";
  //Constants to evaluate Friction Factor
  Real a1;
  Real b1;
  Real f "Friction Factor-Tube Side";
  Real Nt;
  Real vt(unit = "m/s") "Average speed of the fluid flowing within the tubes";
  Real Ret "Reynolds Number for the flow in the tubes";
  Real Prt "Prandtl Number for tube side fluid";
  Real Pdelt(unit = "Pa",start=Pg) "Tube side Pressure Drop";
  Real hi(unit = "W/(m2.K)") "Tube Side Heat Transfer Coefficient";
  //Parameters for Tube Layout Geometry
  Real xx, yy;
  Real Nh, Y, Np;

  Real Z;
  //Shell Side Parameters
  Real nsc;
  Real Hdi;
  Real Nb "Number of Baffles";
  Real Dsf;
  Real Fp;
  Real Cb;
  Real Ca;
  Real Ss;
  Real Ssf;
  Real Gsf;
  Real Res "Shell Side Reynolds Number";
  Real Prs "Shell side Prandtl Number";
  Real jh;
  Real fs "Shell Side Friction Factor";
  Real Cx;
  Real Pdels(unit = "Pa",start=Pg) "Shell side Pressure Drop";
  Real Fh;
  Real Ssh(unit = "m2") "Effective area of flow section";
  Real Gsh;
  Real Rsh;
  Real lb;
  Real Ec;
  Real he(unit = "W/(m2.K)") "Shell Side Heat Transfer Coefficient";
  
  protected
  parameter Real aa1 = 0.9078565328950;
  parameter Real bb1 = 0.6633110612656;
  parameter Real cc1 = -4.432976463965;
  parameter Real aa2 = 5.3718559074820;
  parameter Real bb2 = -0.334167651380;
  parameter Real cc2 = 0.7267144209289;
  parameter Real aa3 = 0.5380765047084;
  parameter Real bb3 = 0.3761125784041;
  parameter Real cc3 = -3.874122438618;
  parameter Real aa4 = 0.8413482436171;
  parameter Real bb4 = 0.6137452048509;
  parameter Real cc4 = -4.269631846617;
  parameter Real aa5 = 4.9901814007765;
  parameter Real bb5 = -0.324374425103;
  parameter Real cc5 = 1.0848504232691;
  parameter Real aa6 = 0.5502379008813;
  parameter Real bb6 = 0.3655956022543;
  parameter Real cc6 = -3.990413056254;
  parameter Real aa7 = 0.6673865440676;
  parameter Real bb7 = 0.6802600338862;
  parameter Real cc7 = -4.522291113086;
  parameter Real aa8 = 4.5749169651729;
  parameter Real bb8 = -0.322017594423;
  parameter Real cc8 = 1.1729518374369;
  parameter Real aa9 = 0.3686963113096;
  parameter Real bb9 = 0.3839785947581;
  parameter Real cc9 = -3.627346599678;
  parameter Real m = 0.96;
 //===========================================================================================================
equation
  assert(Mode == "" or Mode == "CounterCurrent" or Mode == "CoCurrent", "Heat exchanger: Mode = \"" + Mode + "\" is not one of \"CounterCurrent\", \"CoCurrent\". Better: leave Mode empty and set FlowDirection = OMChemSim.Types.FlowArrangement.CounterCurrent or CoCurrent.");
  assert(Case == "" or Case == "Cold in Tube" or Case == "Hot in Tube", "Heat exchanger: Case = \"" + Case + "\" is not one of \"Cold in Tube\", \"Hot in Tube\". Better: leave Case empty and set TubeFluid = OMChemSim.Types.TubeSideFluid.Cold or Hot.");
  assert(Layout == "" or Layout == "Triangle" or Layout == "Rotated Triangle" or Layout == "Square" or Layout == "Rotated Square", "Heat exchanger: Layout = \"" + Layout + "\" is not one of \"Triangle\", \"Rotated Triangle\", \"Square\", \"Rotated Square\". Better: leave Layout empty and set TubePattern = OMChemSim.Types.TubeLayout.Triangle, RotatedTriangle, Square or RotatedSquare.");
//"Outlet Temparature" is the spelling of the HXSimulation example up to version 2.1
  assert(Cmode == "" or Cmode == "Design" or Cmode == "Hot Fluid Outlet Temperature" or Cmode == "Cold Fluid Outlet Temperature" or Cmode == "Outlet Temperature" or Cmode == "Outlet Temperature UA" or Cmode == "Heat Transfer Area" or Cmode == "Efficiency" or Cmode == "Outlet Temparature", "Heat exchanger: Cmode = \"" + Cmode + "\" is not one of \"Hot Fluid Outlet Temperature\", \"Cold Fluid Outlet Temperature\", \"Outlet Temperature\", \"Outlet Temperature UA\", \"Heat Transfer Area\", \"Efficiency\", \"Design\". Better: leave Cmode empty and set CalcMode = OMChemSim.Types.ExchangerCalc.TwoValues or Design.");
  assert(Thin > Tcin, "Heat exchanger: the hot stream enters at " + String(Thin) + " K and the cold stream at " + String(Tcin) + " K. The stream at In_Hot must be hotter than the one at In_Cold.");
  assert(CalcMode_used == OMChemSim.Types.ExchangerCalc.Design or Thin <= Tcin or Tdel1 > 0 and Tdel2 > 0, "Heat exchanger: the temperatures cross, which is not possible: the hot stream goes from " + String(Thin) + " to " + String(Thout) + " K and the cold stream from " + String(Tcin) + " to " + String(Tcout) + " K (" + (if FlowDirection_used == OMChemSim.Types.FlowArrangement.CoCurrent then "co-current" else "counter-current") + " flow). Give less heat, a smaller temperature change or a lower efficiency.");
  assert(CalcMode_used <> OMChemSim.Types.ExchangerCalc.Design or max(xvaphin, xvaphout) < 1e-6 or min(xvaphin, xvaphout) > 1 - 1e-6, "Heat exchanger: the hot stream is two-phase or condenses. The Design correlations hold for a liquid or a gas only, so the heat transfer coefficient and the pressure drop on its side are rough estimates.", AssertionLevel.warning);
  assert(CalcMode_used <> OMChemSim.Types.ExchangerCalc.Design or max(xvapcin, xvapcout) < 1e-6 or min(xvapcin, xvapcout) > 1 - 1e-6, "Heat exchanger: the cold stream is two-phase or boils. The Design correlations hold for a liquid or a gas only, so the heat transfer coefficient and the pressure drop on its side are rough estimates.", AssertionLevel.warning);
  assert(CalcMode_used <> OMChemSim.Types.ExchangerCalc.Design or F > 0.75, "Heat exchanger: the correction factor F of the mean temperature difference is " + String(F) + ". Below about 0.75 the passes are used badly and the result is very sensitive to the conditions. Use more shells in series (Shells) or one tube pass (n = 1).", AssertionLevel.warning);
//The gas density is taken at the inlet pressure
  assert(CalcMode_used <> OMChemSim.Types.ExchangerCalc.Design or xvaphin < 0.5 or (if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Hot then Pdelt else Pdels) < 0.2 * Phin, "Heat exchanger: the calculated pressure drop of the hot gas is more than 20 % of its inlet pressure, so its density and the pressure drop are not reliable. A larger flow area is needed.", AssertionLevel.warning);
  assert(CalcMode_used <> OMChemSim.Types.ExchangerCalc.Design or xvapcin < 0.5 or (if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then Pdelt else Pdels) < 0.2 * Pcin, "Heat exchanger: the calculated pressure drop of the cold gas is more than 20 % of its inlet pressure, so its density and the pressure drop are not reliable. A larger flow area is needed.", AssertionLevel.warning);
//Hot Stream Inlet
  In_Hot.P = Phin;
  In_Hot.T = Thin;
  In_Hot.F = Fhin;
  In_Hot.H = Hhin;
  In_Hot.S = Shin;
  In_Hot.x_pc[1, :] = xhin_pc[1, :];
  In_Hot.x_pc[2, :] = xhin_pc[2, :];
  In_Hot.x_pc[3, :] = xhin_pc[3, :];
  In_Hot.xvap = xvaphin;
//Hot Stream Outlet
  Out_Hot.P = Phout;
  Out_Hot.T = Thout;
  Out_Hot.F = Fhout;
  Out_Hot.H = Hhout;
  Out_Hot.S = Shout;
  Out_Hot.x_pc[1, :] = xhout_pc[1, :];
  Out_Hot.x_pc[2, :] = xhout_pc[2, :];
  Out_Hot.x_pc[3, :] = xhout_pc[3, :];
  Out_Hot.xvap = xvaphout;
//Cold Stream In
  In_Cold.P = Pcin;
  In_Cold.T = Tcin;
  In_Cold.F = Fcin[1];
  In_Cold.H = Hcin;
  In_Cold.S = Scin;
  In_Cold.x_pc[1, :] = xcin_pc[1, :];
  In_Cold.x_pc[2, :] = xcin_pc[2, :];
  In_Cold.x_pc[3, :] = xcin_pc[3, :];
  In_Cold.xvap = xvapcin;
//Cold Stream Out
  Out_Cold.P = Pcout;
  Out_Cold.T = couttT;
  Out_Cold.F = Fcout[1];
  Out_Cold.H = Hcout;
  Out_Cold.S = Scout;
  Out_Cold.x_pc[1, :] = xcout_pc[1, :];
  Out_Cold.x_pc[2, :] = xcout_pc[2, :];
  Out_Cold.x_pc[3, :] = xcout_pc[3, :];
  Out_Cold.xvap = xvapcout;
equation
  Fhin = Fhout;
  Fcin[1] = Fcout[1];
  xhin_pc[1] = xhout_pc[1];
  xcin_pc[1] = xcout_pc[1];
  Phout = Phin - Pdelh;
  Pcout = Pcin - Pdelc;
  Qact = Fcin[1] * (Hcout - Hcin);
  Hdel = -(Qact + Qloss * 1000) / Fhin;
  Tcout = couttT;
  Hhout = Hhin + Hdel;
//==========================================================================================================
//Largest possible heat. Each stream is flashed at the inlet temperature of the other one and at its own outlet
//pressure, so a change of phase and the residual enthalpy of an equation of state are included (as in DWSIM)
  hotLimit.eq.T = Tcin;
  hotLimit.eq.P = Phout;
  coldLimit.eq.T = Thin;
  coldLimit.eq.P = Pcout;
  for i in 1:Nc loop
    hotLimit.eq.x_pc[1, i] = xhin_pc[1, i];
    coldLimit.eq.x_pc[1, i] = xcin_pc[1, i];
  end for;
  Qmaxh = Fhin * (Hhin - hotLimit.H_p[1]);
  Qmaxc = Fcin[1] * (coldLimit.H_p[1] - Hcin);
//Streams with another package than Raoult's law, but State not redeclared: their enthalpy has a residual part
  Hhid = (1 - xvaphin) * sum(xhin_pc[2, i] * ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Thin) for i in 1:Nc) + xvaphin * sum(xhin_pc[3, i] * ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Thin) for i in 1:Nc);
  Hcid = (1 - xvapcin) * sum(xcin_pc[2, i] * ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Tcin) for i in 1:Nc) + xvapcin * sum(xcin_pc[3, i] * ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Tcin) for i in 1:Nc);
  assert(not hotLimit.eq.IsDefault or abs(Hhin - Hhid) < 1 and abs(Hcin - Hcid) < 1, "Heat exchanger: the streams use a thermodynamic package other than Raoult's law, but State is still Raoult's law. Qmax and Eff are then not reliable, and if Eff is given, nor is the heat. Redeclare State with a model that extends OMChemSim.Files.Models.MixtureState and the package of the streams (see the documentation of HeatExchanger).", AssertionLevel.warning);
//Maximum Heat Exchange
  Qmax = min(Qmaxh, Qmaxc);
  Eff = (Qact - Qloss * 1000) / Qmax * 100;
//Log Mean Temperature Difference
  if FlowDirection_used == OMChemSim.Types.FlowArrangement.CoCurrent then
    Tdel1 =Thin-Tcin;
    Tdel2 =Thout-Tcout;  
  else
    Tdel1 =Thin-Tcout;
    Tdel2 =Thout-Tcin;
  end if;
  
//LMTD = 1 only while the solver is still searching: a solution with crossing temperatures is rejected by the assertion above
  if Tdel1 <= 0 or Tdel2 <= 0 then
    LMTD = 1;
  else
    LMTD = OMChemSim.Files.OtherFunctions.LogMean(Tdel1, Tdel2);
  end if;

//NTU-Method
  Cc = Fcin[1] * ((Hcout - Hcin) / (Tcout - Tcin));
  Ch = Fhin * ((Hhout - Hhin) / (Thout - Thin));
//Number of Transfer Units
  Ntuc = U * A / Cc;
  Ntuh = U * A / Ch;
//Heat Capacity Ratio for Hot and Cold Side
  Rc = Cc / Ch;
  Rh = Ch / Cc;
  

  if FlowDirection_used == OMChemSim.Types.FlowArrangement.CoCurrent then
    Effc = (1- exp(-Ntuc * (1+Rc)))/(1+Rc);
    Effh =  (1- exp(-Ntuh * (1+Rh)))/(1+Rh);
  else
    Effc = (1-exp((Rc-1)*Ntuc))/(1 -Rc*  exp((Rc-1)*Ntuc));
    Effh =  (1-exp((Rh-1) *Ntuh ))/(1 -Rh *  exp((Rh-1)*Ntuh));
  end if;
//=========================================================================================================
  Uf = Qact / (Af * LMTDf);
//===========================================================================================================
f1 = Do * 1E-3 / (hi * (Di * 1E-3));
f2 = Tube_F * (Do * 1E-3) / (Di * 1E-3);
f3 = Do * 1E-3 / (2 * kt) * log(Do / Di);
f4 = Shell_F;
f5 = 1 / he;

//Estimation of Shell side Heat Transfer Coefficient
  Fh = 1 / (1 + Nh * (Dsi / Pt) ^ 0.5);
  Ssh = Ss * m / Fh;
  lb = Baffle_Spacing * 1E-3 * (Nb - 1);
  if L == lb then
    Ec = 1;
  else
    Ec = (lb + (L - lb) * (2 * (Baffle_Spacing * 1E-3) / (L - lb)) ^ 0.6) / L;
  end if;
//==============================================================================================================
  if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then
    Gsh = Fmhin / Ssh;
    Rsh = Gsh * (Do * 1E-3) / mu_h;
    he = jh * k_h * (Prs ^ 0.34 / (Do * 1E-3)) * Ec;
  else
    Gsh = Fmcin / Ssh;
    Rsh = Gsh * (Do * 1E-3) / mu_c;
    he = jh * k_c * Prs ^ 0.34 / (Do * 1E-3) * Ec;
  end if;
//==============================================================================================================
//Shell-Side Pressure Drop
  if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then
    Pdels = 4 * fs * Gsf ^ 2 / (2 * rho_h) * Cx * (1 - Hdi) * (Dsi / Pt) * Nb * (1 + Y * (Pt / Dsi)) * Shells;
  else
    Pdels = 4 * fs * Gsf ^ 2 / (2 * rho_c) * Cx * (1 - Hdi) * (Dsi / Pt) * Nb * (1 + Y * (Pt / Dsi)) * Shells;
  end if;
//==============================================================================================================
//============================================================================================================
//Computation of Friction Factor for Shell Side Flow
  if TubePattern_used == OMChemSim.Types.TubeLayout.Triangle or TubePattern_used == OMChemSim.Types.TubeLayout.RotatedTriangle then
    if Res < 100 then
      jh = 0.497 * Rsh ^ 0.54;
    else
      jh = 0.378 * Rsh ^ 0.59;
    end if;
//============================================================================================================
    if Z <= 1.2 then
      if Res < 100 then
        fs = 276.46 * Res ^ (-0.979);
      elseif Res < 1000 then
        fs = 30.26 * Res ^ (-0.523);
      else
        fs = 2.93 * Res ^ (-0.186);
      end if;
    elseif Z <= 1.3 then
      if Res < 100 then
        fs = 208.14 * Res ^ (-0.945);
      elseif Res < 1000 then
        fs = 27.6 * Res ^ (-0.525);
      else
        fs = 2.27 * Res ^ (-0.163);
      end if;
    elseif Z <= 1.4 then
      if Res < 100 then
        fs = 122.73 * Res ^ (-0.865);
      elseif Res < 1000 then
        fs = 17.82 * Res ^ (-0.474);
      else
        fs = 1.86 * Res ^ (-0.146);
      end if;
    else
      if Res < 100 then
        fs = 104.33 * Res ^ (-0.869);
      elseif Res < 1000 then
        fs = 12.69 * Res ^ (-0.434);
      else
        fs = 1.526 * Res ^ (-0.129);
      end if;
    end if;
//==================================================================================================
  else
    if Res < 100 then
      jh = 0.385 * Rsh ^ 0.526;
    else
      jh = 0.2487 * Rsh ^ 0.625;
    end if;
//===================================================================================================
    if Z <= 1.2 then
      if Res < 100 then
        fs = 230 * Res ^ (-1);
      elseif Res < 1000 then
        fs = 16.23 * Res ^ (-0.43);
      else
        fs = 2.67 * Res ^ (-0.173);
      end if;
    elseif Z <= 1.3 then
      if Res < 100 then
        fs = 142.22 * Res ^ (-0.949);
      elseif Res < 1000 then
        fs = 11.93 * Res ^ (-0.43);
      else
        fs = 1.77 * Res ^ (-0.144);
      end if;
    elseif Z <= 1.4 then
      if Res < 100 then
        fs = 110.77 * Res ^ (-0.965);
      elseif Res < 1000 then
        fs = 7.524 * Res ^ (-0.4);
      else
        fs = 1.01 * Res ^ (-0.104);
      end if;
    else
      if Res < 100 then
        fs = 58.18 * Res ^ (-0.862);
      elseif Res < 1000 then
        fs = 6.76 * Res ^ (-0.411);
      else
        fs = 0.718 * Res ^ (-0.008);
      end if;
    end if;
  end if;
//==============================================================================================================
//Cx values with respect to Tube_Layout
  if TubePattern_used == OMChemSim.Types.TubeLayout.Triangle or TubePattern_used == OMChemSim.Types.TubeLayout.RotatedTriangle then
    Cx = 1.154;
  elseif TubePattern_used == OMChemSim.Types.TubeLayout.Square then
    Cx = 1;
  else
    Cx = 1.414;
  end if;
//============================================================================================================
//=============================================================================================================
//Calculation of Reynolds Number for Shell Side
  if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then
    Gsf = Fmhin / Ssf;
    Res = Gsf * (Do * 1E-3) / mu_h;
    Prs = mu_h * (Cphin / MW_h) / (k_h * 1E-3);
  else
    Gsf = Fmcin / Ssf;
    Res = Gsf * (Do * 1E-3) / mu_c;
    Prs = mu_c * (Cpcin / MW_c) / (k_c * 1E-3);
  end if;
  Z = Pt / Do;
//=============================================================================================================
//======================================================================================================
//Shell-Side Calculations
  if TubePattern_used == OMChemSim.Types.TubeLayout.Triangle or TubePattern_used == OMChemSim.Types.TubeLayout.RotatedTriangle then
    nsc = 1.1 * Nts ^ 0.5;
  else
    nsc = 1.19 * Nts ^ 0.5;
  end if;
  Dsf = (nsc - 1) * (Pt * 1E-3) + Do * 1E-3;
  Hdi = Baffle_Cut / 100;
  Nb = L / (Baffle_Spacing * 1E-3) + 1;
//Calculation of Shell Side Pressure Drop
  xx = Dsi / Baffle_Spacing;
  yy = Pt / Do;
  if TubePattern_used == OMChemSim.Types.TubeLayout.Triangle or TubePattern_used == OMChemSim.Types.TubeLayout.RotatedTriangle then
    Nh = aa1 * xx ^ bb1 * yy ^ cc1;
    Y = aa2 * xx ^ bb2 * yy ^ cc2;
    Np = aa3 * xx ^ bb3 * yy ^ cc3;
    Cb = 0.97;
  elseif TubePattern_used == OMChemSim.Types.TubeLayout.Square then
    Nh = aa4 * xx ^ bb4 * yy ^ cc4;
    Y = aa5 * xx ^ bb5 * yy ^ cc5;
    Np = aa6 * xx ^ bb6 * yy ^ cc6;
    Cb = 0.97;
  else
    Nh = aa7 * xx ^ bb7 * yy ^ cc7;
    Y = aa8 * xx ^ bb8 * yy ^ cc8;
    Np = aa9 * xx ^ bb9 * yy ^ cc9;
    Cb = 1.37;
  end if;
  Fp = 1 / (0.8 + Np * (Dsi * 1E-3 / (Pt * 1E-3)) ^ 0.5);
  Ca = Cb * (Pt * 1E-3 - Do * 1E-3) / (Pt * 1E-3);
  Ss = Ca * (Baffle_Spacing * 1E-3) * Dsf;
  Ssf = Ss / Fp;
//========================================================================================================

//=============================================================================================================
//Computation of Tube Side Pressure Dropf
  if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then
    Pdelt = f * L * (n / (Di * 1E-3)) * (vt ^ 2 / 2) * rho_c * Shells;
    hi * Di * 1E-3 / k_c = f / 8 * Ret * (Prt / (1.07 + 12.7 * (f / 8) ^ 0.5 * (Prt ^ (2 / 3) - 1)));
  else
    Pdelt = f * L * (n / (Di * 1E-3)) * (vt ^ 2 / 2) * rho_h * Shells;
    hi * (Di * 1E-3) / k_h = f / 8 * Ret * Prt / (1.07 + 12.7 * (f / 8) ^ 0.5 * (Prt ^ (2 / 3) - 1));
  end if;
//===========================================================================================================
//===========================================================================================================
//Calculation of Friction Factor
  E_D = Epsilon / Di;
  if Ret > 3250 then
    a1 = log10(E_D ^ 1.1096 / 2.8257 + (7.149 / Ret) ^ 0.8961);
    b1 = -2 * log10(E_D / 3.7065 - 5.0452 * a1 / Ret);
    f = (1 / b1) ^ 2 * 1.2;
  else
    a1 = 0;
    b1 = 0;
    f = 64 / Ret * 1.2;
  end if;
//===========================================================================================================
  Area = 3.14 * (Di * 1E-3) ^ 2 / 4;
  if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then
    vt = Fmcin / (rho_c * Nt * Area);
    Ret = rho_c * vt * (Di * 1E-3) / mu_c;
    Prt = mu_c * (Cpcin / MW_c) / (k_c * 1E-3);
  else
    vt = Fmhin / (rho_h * Nt * (3.14 / 4 * (Di * 1E-3) ^ 2));
    Ret = rho_h * vt * (Di * 1E-3) / mu_h;
    Prt = mu_h * (Cphin / MW_h) / (k_h * 1E-3);
  end if;
//===========================================================================================================
//Mean temperatures for the properties. The outlet temperatures lie between those of the inlets; the bounds, 20 K outside
//them, only act while the solver is still searching
  Thm = (Thin + max(Tcin - 20, min(Thin + 20, Thout))) / 2;
  Tcm = (Tcin + max(Tcin - 20, min(Thin + 20, Tcout))) / 2;
 //Calculation of Thermo-Physical Properties, each for the phase that its stream is in at the inlet. (The outlet phase is not used here: it would
 //tie the outlet streams' flash to the exchanger's equations, which then rarely converge)
//===========================================================================================================
  for i in 1:Nc loop
    rho1[i] = OMChemSim.Files.TransportProperties.PhaseDensity(C[i].LiqDen, C[i].Tc, Tcm, Pcin, xvapcin);
    rho2[i] = OMChemSim.Files.TransportProperties.PhaseDensity(C[i].LiqDen, C[i].Tc, Thm, Phin, xvaphin);
    rho3[i] = OMChemSim.Files.TransportProperties.PhaseDensity(C[i].LiqDen, C[i].Tc, Tcm, Pcout, xvapcin);
    rho4[i] = OMChemSim.Files.TransportProperties.PhaseDensity(C[i].LiqDen, C[i].Tc, Thm, Phout, xvaphin);
  end for;
//The molar volumes of the components add up, not their densities
  rho_cin = 1E-3 * MWcin / sum(xcin_pc[1, :] ./ rho1[:]);
  rho_hin = 1E-3 * MWhin / sum(xhin_pc[1, :] ./ rho2[:]);
  rho_cout = 1E-3 * MWcout / sum(xcout_pc[1, :] ./ rho3[:]);
  rho_hout = 1E-3 * MWhout / sum(xhout_pc[1, :] ./ rho4[:]);
rho_c = (rho_cin + rho_cout)/2;
rho_h = (rho_hin + rho_hout)/2;
//=======================================================================================================
  for i in 1:Nc loop
    mu1[i] = OMChemSim.Files.TransportProperties.PhaseViscosity(C[i].LiqVis, C[i].VapVis, C[i].Tc, Tcm, xvapcin);
    mu2[i] = OMChemSim.Files.TransportProperties.PhaseViscosity(C[i].LiqVis, C[i].VapVis, C[i].Tc, Thm, xvaphin);
    mu3[i] = OMChemSim.Files.TransportProperties.PhaseViscosity(C[i].LiqVis, C[i].VapVis, C[i].Tc, Tcm, xvapcin);
    mu4[i] = OMChemSim.Files.TransportProperties.PhaseViscosity(C[i].LiqVis, C[i].VapVis, C[i].Tc, Thm, xvaphin);
  end for;
  mu_cin = sum(xcin_pc[1, :] .* mu1[:]);
  mu_hin = sum(xhin_pc[1, :] .* mu2[:]);
  mu_cout =sum(xcout_pc[1, :] .* mu3[:]);
  mu_hout =sum(xhout_pc[1, :] .* mu4[:]);
//mu_cin = 0.000801837023398036 ;
//mu_cout = 0.000603245481110247  ;
//mu_hin = 0.000350348400808961 ;
//mu_hout = 0.000545155323029587;
mu_c = (mu_cin + mu_cout)/2;
mu_h = (mu_hin + mu_hout)/2;
//==========================================================================================================
  for i in 1:Nc loop
    k1[i] = OMChemSim.Files.TransportProperties.PhaseConductivity(C[i].LiqK, C[i].VapK, C[i].Tc, Tcm, xvapcin);
    k2[i] = OMChemSim.Files.TransportProperties.PhaseConductivity(C[i].LiqK, C[i].VapK, C[i].Tc, Thm, xvaphin);
    k3[i] = OMChemSim.Files.TransportProperties.PhaseConductivity(C[i].LiqK, C[i].VapK, C[i].Tc, Tcm, xvapcin);
    k4[i] = OMChemSim.Files.TransportProperties.PhaseConductivity(C[i].LiqK, C[i].VapK, C[i].Tc, Thm, xvaphin);
  end for;
  k_cin = sum(xcin_pc[1, :] .* k1[:]);
  k_hin = sum(xhin_pc[1, :] .* k2[:]);
  k_cout = sum(xcout_pc[1, :] .* k3[:]);
  k_hout = sum(xhout_pc[1, :] .* k4[:]);
//k_cin =0.304;
//k_hin =0.11505;
//k_cout = 0.29663;
//k_hout = 0.12535;
  k_c = (k_cin + k_cout) / 2;
k_h = (k_hin + k_hout)/2;
//=========================================================================================================
  Atc = Af / Shells;
//=======================================================================================================
  Nt = Nts / n;
//=======================================================================================================
//Calculation of Corrected LMTD
  if TubeFluid_used == OMChemSim.Types.TubeSideFluid.Cold then
    R = (Thin - Thout) / (Tcout - Tcin);
    P = (Tcout - Tcin) / (Thin - Tcin);
  else
    Thout = P * (Tcin - Thin) + Thin;
    Tcout = Tcin - R * (Thout - Thin);
  end if;
//===================================================================================================
  if FlowDirection_used == OMChemSim.Types.FlowArrangement.CounterCurrent or n > 1.5 then
    Tdel3 = Thin -Tcout;
    Tdel4 = Thout - Tcin;
  else
    Tdel3 = Thin - Tcin;
    Tdel4 = Thout - Tcout;
  end if;
//==================================================================================================
//Where a trial step of the solver makes the temperatures cross, the difference is held at 1e-6 K instead of setting
//LMTDr to a constant: LMTDr then still tells the solver which way to go
  LMTDr = OMChemSim.Files.OtherFunctions.LogMean(max(Tdel3, 1e-6), max(Tdel4, 1e-6));  
//Mean temperature difference for the passes and its ratio to the log mean one, which is the usual correction factor F
  if CalcMode_used == OMChemSim.Types.ExchangerCalc.Design then
    //Heat capacity flows from the change of enthalpy, kept between 0.2 and 20 times their inlet values: while the
    //solver is still searching for the outlet temperatures they can be negative or very large
    LMTDc = OMChemSim.Files.OtherFunctions.ShellTubeMeanDT(Thin - Tcin, Uf * Af, max(0.2, min(20, Ch / (Fhin * Cph_p[1]))) * Fhin * Cph_p[1], max(0.2, min(20, Cc / (Fcin[1] * Cpc_p[1]))) * Fcin[1] * Cpc_p[1], Shells * nt, n, FlowDirection_used == OMChemSim.Types.FlowArrangement.CounterCurrent);
  else
    LMTDc = LMTDr;
  end if;
  F = LMTDc / LMTDr;

//=================================================================================================
if CalcMode_used == OMChemSim.Types.ExchangerCalc.Design then
Af = Shells * Nts * 3.14 * (Do * 1E-3) * (L - 2 * Do * 1E-3);
Uf =1/(f1+f2+f3+f4+f5);
LMTDf = LMTDc;
U =0;
A=0;
else
Uf = U;
Af = A;
LMTDf = LMTD;
end if;
//=====================================================================================================
//Specific Heat Routine for Hot-Inlet
//LiqCpId itself keeps to the fitted range and takes the ideal gas value for a dissolved gas (T >= Tc), as the streams do
for i in 1:Nc loop
Cph_pc[2, i] = ThermodynamicFunctions.LiqCpId(C[i].LiqCp, Thin, C[i].Tc, C[i].VapCp, C[i].LiqCpT);
Cph_pc[3, i] = ThermodynamicFunctions.VapCpId(C[i].VapCp, Thin);
end for;
//==================================================================================================
 for i in 2:3 loop
    Cph_p[i] = sum(xhin_pc[i, :] .* Cph_pc[i, :]);
  end for;
 Cph_p[1] = (1-xvaphin) * Cph_p[2] + xvaphin * Cph_p[3];  
 Cph_pc[1, :] = xhin_pc[1, :] .* Cph_p[1];
 Cphin = Cph_p[1]; 
 
//Specific Heat Routine for Cold-Inlet
for i in 1:Nc loop
Cpc_pc[2, i] = ThermodynamicFunctions.LiqCpId(C[i].LiqCp, Tcin, C[i].Tc, C[i].VapCp, C[i].LiqCpT);
Cpc_pc[3, i] = ThermodynamicFunctions.VapCpId(C[i].VapCp, Tcin);
end for;

 for i in 2:3 loop
    Cpc_p[i] = sum(xcin_pc[i, :] .* Cpc_pc[i, :]);
  end for;
 Cpc_p[1] = (1-xvapcin) * Cpc_p[2] + xvapcin * Cpc_p[3]; 
 Cpc_pc[1, :] = xcin_pc[1, :] .* Cpc_p[1];  
 Cpcin = Cpc_p[1];
//=====================================================================================================
//========================================================================================================
  Fmhin = Fhin * MWhin * 1E-3;
  Fmcin = Fcin[1] * MWcin*1E-3;
//=========================================================================================================
//==========================================================================================================
  MW_h = (MWhin+MWhout)/2;
  MW_c = (MWcin + MWcout)/2;
algorithm
  for i in 1:Nc loop
    MWhin  :=  MWhin  +  C[i].MW *   xhin_pc[1,i];
    MWhout :=  MWhout +  C[i].MW *   xhout_pc[1,i];
    MWcin  :=  MWcin  +  C[i].MW *   xcin_pc[1,i];
    MWcout :=  MWcout +  C[i].MW *   xcout_pc[1,i];
  end for;   

annotation(
    Documentation(info = "<html><head></head><body><div><div style=\"font-size: 12px;\">The&nbsp;<b>Heat Exchanger</b>&nbsp;is used to simulate the simultaneous heating and cooling process of two material streams.</div><div style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\"><br></span></div><div style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The heat exchanger model have following four material stream connection ports:</span></div><div><ul><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Hot Inlet</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Hot Outlet</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Cold Inlet</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Cold Outlet</span></font></li></ul></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\">Following calculation parameters must be provided to the heat exchanger:</div><div><ol style=\"font-size: 12px;\"><li>Heat Loss (<b>Qloss</b>)</li><li>Hot Fluid Pressure Drop (<b>Pdelh</b>)</li><li>Cold Fluid Pressure Drop&nbsp;(<b>Pdelc</b>)</li><li>Flow Direction&nbsp;(<b>FlowDirection</b>)</li><li>Calculation Mode&nbsp;(<b>CalcMode</b>)</li></ol><div style=\"font-size: 12px;\">The above variables have been declared of type&nbsp;<i>parameter Real&nbsp;</i>except the last two: <b>FlowDirection</b> is of type <a href=\"modelica://OMChemSim.Types.FlowArrangement\">OMChemSim.Types.FlowArrangement</a> (a drop-down list in OMEdit; default CounterCurrent) and <b>CalcMode</b> of type <a href=\"modelica://OMChemSim.Types.ExchangerCalc\">OMChemSim.Types.ExchangerCalc</a> (a drop-down list; default TwoValues):</div><div style=\"font-size: 12px;\"><div><br></div><div>Flow Direction (<b>FlowDirection</b>):</div><div><ol><li><b>CounterCurrent</b>: the hot and cold fluids flow in opposite directions</li><li><b>CoCurrent</b>: the hot and cold fluids flow in the same direction</li></ol><p>The older text option <b>Mode</b> (<i>\"CoCurrent\"</i> or <i>\"CounterCurrent\"</i>) still works in version 2.x and overrides FlowDirection when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><div>Calculation Mode (<b>CalcMode</b>):</div><ol><li><b>TwoValues</b>: two values are given in the equation section, and the others are calculated</li><li><b>Design</b>: the heat transfer coefficient and the area are calculated from the shell and tube geometry, and no other value is given</li></ol><div>With <b>TwoValues</b>, one of these pairs can be given, for example <code>B1.U = 300; B1.A = 275;</code>:</div><ul><li><b>U</b> (overall heat transfer coefficient, W/(m2.K)) and <b>A</b> (area, m2)</li><li><b>U</b> or <b>A</b>, and one of: <b>Qact</b> (heat transferred, W), <b>Thout</b> or <b>Tcout</b> (outlet temperature of the hot or cold stream, K), <b>Eff</b> (efficiency, % of the largest possible heat)</li></ul><div>The simulation stops with a message if the temperatures of the two streams would cross, or if the stream at In_Hot is colder than the one at In_Cold.</div><p>The older text option <b>Cmode</b> still works in version 2.x and overrides CalcMode when set: <i>\"Design\"</i>, or one of <i>\"Hot Fluid Outlet Temperature\"</i>, <i>\"Cold Fluid Outlet Temperature\"</i>, <i>\"Outlet Temperature\"</i>, <i>\"Outlet Temperature UA\"</i>, <i>\"Heat Transfer Area\"</i>, <i>\"Efficiency\"</i>, which all mean TwoValues. Any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p></div></div></div></div><div><br></div><div>When the Heat Exchanger is operated in <b>Design</b> mode, values for the following shell and tube side specifications needs to be entered:</div><div><br></div><b><u>Tube Side Specifications:</u></b><div><ol><li>Tube External Diameter (<b>Do</b>)</li><li>Tube Internal Diameter (<b>Di</b>)</li><li>Tube Length (<b>L</b>)</li><li>Tube Spacing (<b>Pt</b>)</li><li>Tube Passes per Shell (<b>n</b>)</li><li>Number of Tubes per Shell (<b>Nts</b>)</li><li>Tube Side Fouling Factor (<b>Tube_F</b>)</li><li>Tube Thermal Conductivity (<b>kt</b>)</li><li>Roughness (<b>Epsilon</b>)</li><li>Tube Layout (<b>TubePattern</b>)</li><li>Fluid in Tubes (<b>TubeFluid</b>)</li></ol><div><br></div></div><div><b><u>Shell Side Specifications:</u></b></div><div><ol><li>Shells in Series (<b>Shells</b>)</li><li>Shell Passes per Shell (<b>nt</b>)</li><li>Shell Internal Diameter (<b>Dsi</b>)</li><li>Baffle Cut (<b>Baffle_Cut</b>)</li><li>Baffle Spacing (<b>Baffle_Spacing</b>)</li><li>Shell Side Fouling Factor(<b>Shell_F</b>)</li></ol><div>All the above defined variables are of type <i>parameter Real </i>except the last two under tube side specifications, which are enumerations (drop-down lists in OMEdit):</div></div><div><br></div><div>Tube Layout (<b>TubePattern</b>), of type <a href=\"modelica://OMChemSim.Types.TubeLayout\">OMChemSim.Types.TubeLayout</a> (default Square):</div><div><ol><li>Triangle</li><li>RotatedTriangle</li><li>Square</li><li>RotatedSquare</li></ol><div>Fluid in Tubes (<b>TubeFluid</b>), of type <a href=\"modelica://OMChemSim.Types.TubeSideFluid\">OMChemSim.Types.TubeSideFluid</a> (default Cold):</div></div><div><ol><li><b>Cold</b>: cold fluid in the tubes</li><li><b>Hot</b>: hot fluid in the tubes</li></ol><p>The older text options <b>Layout</b> (<i>\"Triangle\"</i>, <i>\"Rotated Triangle\"</i>, <i>\"Square\"</i> or <i>\"Rotated Square\"</i>) and <b>Case</b> (<i>\"Cold in Tube\"</i> or <i>\"Hot in Tube\"</i>) still work in version 2.x and override TubePattern and TubeFluid when set; any other text is rejected. They are on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><div><span style=\"font-size: 12px;\">During simulation, all these values can specified directly under&nbsp;</span><b style=\"font-size: 12px;\">Shell and Tube Exchanger Properties</b><span style=\"font-size: 12px;\">&nbsp;by double clicking on the heat exchanger model instance. It is to be noted that <b>Shell and Tube Exchanger Properties</b> are to be specified only when <b>CalcMode</b> is <b>Design</b>.</span></div></div><div><span style=\"font-size: 12px;\"><br></span></div><div><span style=\"font-size: 12px;\"><br></span></div><div style=\"font-size: 12px;\"><b>Passes.</b> In Design mode the mean temperature difference follows from the shell and tube passes: <b>Shells</b> x <b>nt</b> shell passes in series, overall counter-current, each with <b>n</b> tube passes (default: one shell pass and two tube passes). <b>F</b> is the resulting correction factor of the logarithmic mean temperature difference; the exchanger gives a warning if it is below 0.75. With one tube pass (n = 1) the flow is purely counter-current or co-current, as FlowDirection says; with more tube passes FlowDirection makes no difference. The heat transfer area is that of all shells. The shell-side heat transfer coefficient and pressure drop are those of a shell with one pass, whatever nt.</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Liquids and gases.</b> In Design mode, viscosity, thermal conductivity and density are those of the phase in which each stream enters: the ChemSep liquid or low-pressure vapour correlations, and the ideal gas density for a gas (at the inlet pressure). The correlations for the heat transfer coefficients and pressure drops hold for a single phase. If a stream is two-phase, condenses or boils, or if a gas loses more than 20 % of its inlet pressure, the exchanger gives a warning and the Design results are rough estimates. With U and A given (the other modes), a stream may condense or boil. Design mode may fail to converge for an exchanger so oversized that a gas leaves within 1 or 2 K of the other stream; reduce the number of tubes then. The calculated pressure drops <b>Pdelt</b> and <b>Pdels</b> are results only: the outlet pressures follow from the specified <b>Pdelh</b> and <b>Pdelc</b>.</div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Efficiency.</b> <b>Eff</b> is the heat transferred in % of the largest possible heat <b>Qmax</b>. Qmax is the smaller of the heat that the hot stream gives off if it leaves at the inlet temperature of the cold stream, and the heat that the cold stream takes up if it leaves at the inlet temperature of the hot stream. Both streams are flashed at these temperatures and at their outlet pressures, so condensing and boiling are included. This needs a thermodynamic package, by default Raoult's law. If the streams use another package, redeclare <b>State</b> with the same one; otherwise Eff is wrong, and so is the heat if Eff is given. The other results do not depend on State:</div><pre>model StateSRK
  extends OMChemSim.Files.Models.MixtureState;
  extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
end StateSRK;
OMChemSim.UnitOperations.HeatExchanger B1(redeclare model State = StateSRK, ...);</pre><div style=\"font-size: 12px;\">The exchanger gives a warning if State is still Raoult's law and the enthalpy of an inlet stream shows that it uses an equation of state. It cannot detect other packages, such as NRTL, in this way.</div><div style=\"font-size: 12px;\"><br></div><div><span style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate a Heat Exchanger, go to&nbsp;</span><a href=\"modelica://OMChemSim.Examples.HeatExchanger\" style=\"font-size: 12px;\">Heat Exchanger Example</a><span style=\"font-size: 12px;\">.</span></div></body></html>"));
    end HeatExchanger;
