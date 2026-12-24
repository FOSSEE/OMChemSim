within Simulator.UnitOperations.DistillationColumn;

  model Reb "Model of a reboiler used in distillation column"
    import Simulator.Files.*;
    parameter Integer Nc "Number of components";
    parameter ChemsepDatabase.GeneralProperties C[Nc];
    parameter Boolean Bin = false;
    //Thermodynamic package variables, T, P, x_pc and the bubble and dew points
    extends Simulator.Files.Models.PhaseEquilibrium(P(start = Pg), T(min = 0, start = Tg), x_pc(each start = 1 / (Nc + 1)), Pdew(start = sum(C[:].Pc) / Nc), Pbubl(start = sum(C[:].Pc) / Nc));
    Real Fin(unit = "mol/s", min = 0, start = Fg) "Feed molar flow";
    Real Hin(unit = "kJ/kmol",start=Htotg) "Feed molar enthalpy";
    Real Hliqin(unit = "kJ/kmol",start=Hliqg) "Inlet liquid molar enthalpy";
    Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xguess) "Feed components mole fraction"; 
    Real Fliqin(unit = "mol/s", min = 0, start =Fg) "Inlet liquid molar flow";
    Real xliqin_c[Nc](each unit = "1", each min = 0, each max = 1,start=xg) "Inlet liquid component mole fraction";
   
    Real Fout(unit = "mol/s", min = 0, start = Fg) "Side draw molar flow";
    Real Fvapout(unit = "mol/s", min = 0, start =Fvapg) "Outlet vapor molar flow";
    Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Side draw mole fraction";
    Real xvapout_c[Nc](each unit = "1", each min = 0, each max = 1, each start=xvapg) "Outlet vapor component mole fraction";
    Real Hvapout(unit = "kJ/kmol",start=Hvapg) "Outlet vapor molar enthalpy";
    Real Hvapout_c[Nc](each unit = "kJ/kmol") "Outlet vapor component molar enthalpy";
    Real Q(unit = "W") "Heat load";
    Real Hout(unit = "kJ/kmol") "Side draw molar enthalpy";

   
    replaceable Simulator.Files.Interfaces.matConn In(Nc = Nc) if Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    replaceable Simulator.Files.Interfaces.matConn In_Dmy(Nc = Nc, P = 0, T = 0, x_pc = zeros(3, Nc), F = 0, H = 0, S = 0, xvap = 0) if not Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.trayConn In_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.trayConn Out_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.enConn En annotation(
      Placement(visible = true, transformation(origin = {100, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    
    extends GuessModels.InitialGuess;
    protected
      Simulator.Files.Interfaces.matConn Feed(Nc = Nc) "Feed: In, or the zero feed In_Dmy";
    
  equation
//connector equation
//Feed: Feed is connected to the feed connector In if there is a feed (Bin), otherwise to In_Dmy, which is all zeros
    connect(In, Feed);
    connect(In_Dmy, Feed);
    xin_c[:] = Feed.x_pc[1, :];
    Hin = Feed.H;
    Fin = Feed.F;
    Out.P = P;
    Out.T = T;
    Out.x_pc[1, :] = xout_c;
    Out.F = Fout;
    Out.H = Hout;
    In_Liq.F = Fliqin;
    In_Liq.H = Hliqin;
    In_Liq.x_c[:] = xliqin_c[:];
    Out_Vap.F = Fvapout;
    Out_Vap.H = Hvapout;
    Out_Vap.x_c[:] = xvapout_c[:];
    En.Q = Q;
//Adjustment for thermodynamic packages
//The package is evaluated at the bottoms, which is at its bubble point. The
//K-values gmabubl Psat / (philiqbubl P) then respond correctly to T at any temperature. K_c of the
//equation-of-state packages comes from a flash and is fixed at the bubble- or dew-point values
//outside the two-phase range, which misleads the solver when its temperature is some degrees off.
    x_pc[1, :] = xout_c[:];
     x_pc[2, :] = xout_c[:];
//This equation is temporarily valid since this is only "partial" reboiler. Rewrite equation when "total" reboiler functionality is added
    x_pc[3, :] = xvapout_c[:];
//Bubble and dew point pressures: in PhaseEquilibrium
//molar balance
//  Fin + Fliqin = Fout + Fvapout;
    for i in 1:Nc loop
      Fin .* xin_c[i] + Fliqin .* xliqin_c[i] = Fout .* xout_c[i] + Fvapout .* xvapout_c[i];
    end for;
//equillibrium
    xvapout_c[:] = gmabubl_c[:] .* Pvap_c[:] ./ philiqbubl_c[:] / P .* xout_c[:];
//summation equation
//    sum(xvapout_c[:]) = 1;
    sum(xout_c[:]) = 1;
    for i in 1:Nc loop
      Hvapout_c[i] = Simulator.Files.ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
    end for;
    Hvapout = sum(xvapout_c[:] .* Hvapout_c[:]) + Hres_p[3];
// bubble point of the bottoms with the K-values of the thermodynamic package
// (with Raoult's law, K = Psat/P, this is P = sum(x Psat))
    sum(xvapout_c[:]) = 1;
//    Fout = 10;
    Fin * Hin + Fliqin * Hliqin = Fout * Hout + Fvapout * Hvapout + Q;
    annotation(
      Diagram(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      Icon(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      __OpenModelica_commandLineOptions = "");
  end Reb;
