within OMChemSim.UnitOperations.DistillationColumn;

  model Reb "Model of a reboiler used in distillation column"
    import OMChemSim.Files.*;
    parameter Integer Nc(start = 2) "Number of components";
    parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    parameter Boolean Bin = false;
    parameter Boolean UseStartProfile = false "true: start from StartProfile, false: from the guesses of InitialGuess" annotation(Evaluate = true);
    parameter Real StartProfile[3, 3 + 2 * Nc] = zeros(3, 3 + 2 * Nc) "Start values of the stage above, this stage and the stage below: rows of OMChemSim.GuessModels.ColumnProfile";
    //Thermodynamic package variables, T, P, x_pc and the bubble and dew points
    extends OMChemSim.Files.Models.PhaseEquilibrium(P(start = Pg), T(min = 0, start = if UseStartProfile then StartProfile[2, 1] else Tg), x_pc(start = if UseStartProfile then {StartProfile[2, 4:3 + Nc], StartProfile[2, 4:3 + Nc], StartProfile[2, 4 + Nc:3 + 2 * Nc]} else fill(1 / (Nc + 1), 3, Nc)), Pdew(start = sum(C[:].Pc) / Nc), Pbubl(start = sum(C[:].Pc) / Nc));
    Real Fin(unit = "mol/s", min = 0, start = Fg) "Feed molar flow";
    Real Hin(unit = "kJ/kmol",start=Htotg) "Feed molar enthalpy";
    Real Hliqin(unit = "kJ/kmol",start=Hliqg) "Inlet liquid molar enthalpy";
    Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xguess) "Feed components mole fraction"; 
    Real Fliqin(unit = "mol/s", min = 0, start = if UseStartProfile then StartProfile[1, 2] else Fg) "Inlet liquid molar flow";
    Real xliqin_c[Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then StartProfile[1, 4:3 + Nc] else xg) "Inlet liquid component mole fraction";
   
    Real Fout(unit = "mol/s", min = 0, start = if UseStartProfile then StartProfile[2, 2] else Fg) "Side draw molar flow";
    Real Fvapout(unit = "mol/s", min = 0, start = if UseStartProfile then StartProfile[2, 3] else Fvapg) "Outlet vapor molar flow";
    Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then StartProfile[2, 4:3 + Nc] else xg) "Side draw mole fraction";
    Real xvapout_c[Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then StartProfile[2, 4 + Nc:3 + 2 * Nc] else fill(xvapg, Nc)) "Outlet vapor component mole fraction";
    Real Hvapout(unit = "kJ/kmol",start=Hvapg) "Outlet vapor molar enthalpy";
    Real Hvapout_c[Nc](each unit = "kJ/kmol") "Outlet vapor component molar enthalpy";
    Real Q(unit = "W") "Heat load";
    Real Hout(unit = "kJ/kmol") "Side draw molar enthalpy";

   
    replaceable OMChemSim.Files.Interfaces.matConn In(Nc = Nc) if Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    replaceable OMChemSim.Files.Interfaces.matConn In_Dmy(Nc = Nc, P = 0, T = 0, x_pc = zeros(3, Nc), F = 0, H = 0, S = 0, xvap = 0) if not Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn In_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn Out_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.enConn En annotation(
      Placement(visible = true, transformation(origin = {100, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    
    extends GuessModels.InitialGuess;
    protected
      OMChemSim.Files.Interfaces.matConn Feed(Nc = Nc) "Feed: In, or the zero feed In_Dmy";
    
  equation
//connector equation
//Feed: Feed is connected to the feed connector In if there is a feed (Bin), otherwise to In_Dmy, which is all zeros
    connect(In, Feed);
    connect(In_Dmy, Feed);
    xin_c[:] = Feed.x_pc[1, :];
    Hin = Feed.H;
    Fin = Feed.F;
    Out.P = P;
//KeepStart: with a plain Out.T = T the start values of the product stream would replace those of the column
    Out.T = OMChemSim.GuessModels.KeepStart(T);
    for i in 1:Nc loop
      Out.x_pc[1, i] = OMChemSim.GuessModels.KeepStart(xout_c[i]);
    end for;
    Out.F = OMChemSim.GuessModels.KeepStart(Fout);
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
//Without a bubble point (retrograde) all K-values are Pbubl / P, and at P = Pbubl the equations
//accept vapour = liquid, which is not a solution
    assert(not retrograde, "Reboiler: at " + String(T) + " K and " + String(P / 1e5) + " bar the liquid has no bubble point, and vapour and liquid came out identical. This is a false solution: give better start values (tab Initialization of the column), or lower the pressure if it is above the critical pressure of the mixture.");
//summation equation
//    sum(xvapout_c[:]) = 1;
    sum(xout_c[:]) = 1;
    for i in 1:Nc loop
      Hvapout_c[i] = OMChemSim.Files.ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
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
      __OpenModelica_commandLineOptions = "",
      Documentation(info = "<html><head></head><body><p>Part of the <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistCol\">distillation column</a>. The reboiler is the last stage.</p><p>The bottoms <code>Out</code> is a liquid at its bubble point, and the vapour to the column is in equilibrium with it (partial reboiler).</p><p>The model contains the material balance of each component, the equilibrium between liquid and vapour, and the energy balance. The pressure is given by the column.</p><p><b>Q</b> (W) is the heat <i>removed</i>, so it is negative. The reboiler can have a feed (<code>Bin = true</code>).</p></body></html>"));
  end Reb;
