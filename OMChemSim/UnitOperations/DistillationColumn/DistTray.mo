within OMChemSim.UnitOperations.DistillationColumn;

  model DistTray "Model of a tray used in distillation column"
    import OMChemSim.Files.*;
    parameter Integer Nc(start = 2) "Number of components";
    parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    parameter Boolean Bin = true;
    parameter Boolean UseStartProfile = false "true: start from StartProfile, false: from the guesses of InitialGuess" annotation(Evaluate = true);
    parameter Real StartProfile[3, 3 + 2 * Nc] = zeros(3, 3 + 2 * Nc) "Start values of the stage above, this stage and the stage below: rows of OMChemSim.GuessModels.ColumnProfile";
    //Thermodynamic package variables, T, P, x_pc and the bubble and dew points
    extends OMChemSim.Files.Models.PhaseEquilibrium(P(start = Pg), T(min = 0, start = if UseStartProfile then StartProfile[2, 1] else Tg), x_pc(start = if UseStartProfile then {StartProfile[2, 4:3 + Nc], StartProfile[2, 4:3 + Nc], StartProfile[2, 4 + Nc:3 + 2 * Nc]} else {xguess, xguess, xguess}), Pdew(start = Pmax), Pbubl(start = Pmin));
    Real Fin(unit = "mol/s", min = 0, start = Fg) "Feed molar flow";
    Real xin_c[Nc](each unit = "1", each min = 0, each max = 1,start=xg) "Feed components mole fraction"; 
    Real Hin(unit = "kJ/kmol",start=Htotg) "Feed molar enthalpy"; 
    
    Real Fout(unit = "mol/s", min = 0, start = Fg) "Sidedraw molar flow";
    Real Fvap_s[2](each unit = "mol/s", each min = 0, start = if UseStartProfile then {StartProfile[3, 3], StartProfile[2, 3]} else {Fg, Fg}) "Vapor molar flow";
    Real Fliq_s[2](each unit = "mol/s", each min = 0, start = if UseStartProfile then {StartProfile[1, 2], StartProfile[2, 2]} else {Fg, Fg}) "Liquid molar flow";  
    Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Components mole fraction at sidedraw";
    Real xvap_sc[2, Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then {StartProfile[3, 4 + Nc:3 + 2 * Nc], StartProfile[2, 4 + Nc:3 + 2 * Nc]} else {yg, yg}) "Components vapor mole fraction";
    Real xliq_sc[2, Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then {StartProfile[1, 4:3 + Nc], StartProfile[2, 4:3 + Nc]} else {xg, xg}) "Components liquid mole fraction";
 
    Real Hvap_s[2](each unit = "kJ/kmol",each start=Hvapg) "Vapor molar enthalpy";
    Real Hliq_s[2](each unit = "kJ/kmol",each start=Hliqg) "Liquid molar enthalpy";
    Real Q(unit = "W") "Heat load";
    Real Hout(unit = "kJ/kmol",start=Htotg) "Side draw molar enthalpy";
    Real Hvapout_c[Nc](each unit = "kJ/kmol",each start=Hvapg) "Outlet components vapor molar enthalpy";
    Real Hliqout_c[Nc](each unit = "kJ/kmol",each start=Hliqg) "Outlet components liquid molar enthalpy";
    
    parameter Integer SideDraw = 0 "Side draw, set by the column: 0 none, 1 liquid, 2 vapour" annotation(Evaluate = true);
    replaceable OMChemSim.Files.Interfaces.matConn In(Nc = Nc) if Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    replaceable OMChemSim.Files.Interfaces.matConn In_Dmy(Nc = Nc, P = 0, T = 0, F = 0, x_pc = zeros(3, Nc), H = 0, S = 0, xvap = 0) if not Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn In_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn Out_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn Out_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn In_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.enConn En annotation(
      Placement(visible = true, transformation(origin = {100, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  extends GuessModels.InitialGuess;
  protected
    OMChemSim.Files.Interfaces.matConn Feed(Nc = Nc) "Feed of the tray: In, or the zero feed In_Dmy";
        
  equation
//connector equation
//Feed: Feed is connected to the feed connector In if the tray has a feed (Bin), otherwise to In_Dmy, which is all zeros
    connect(In, Feed);
    connect(In_Dmy, Feed);
    xin_c[:] = Feed.x_pc[1, :];
    Hin = Feed.H;
    Fin = Feed.F;
    
    Out.P = P;
    Out.H = Hout;
    In_Liq.F = Fliq_s[1];
    In_Liq.H = Hliq_s[1];
    In_Liq.x_c[:] = xliq_sc[1, :];
    Out_Liq.F = Fliq_s[2];
    Out_Liq.H = Hliq_s[2];
    Out_Liq.x_c[:] = xliq_sc[2, :];
    In_Vap.F = Fvap_s[1];
    In_Vap.H = Hvap_s[1];
    In_Vap.x_c[:] = xvap_sc[1, :];
    Out_Vap.F = Fvap_s[2];
    Out_Vap.H = Hvap_s[2];
    Out_Vap.x_c[:] = xvap_sc[2, :];
    En.Q = Q;
//Adjustment for thermodynamic packages
//The package is evaluated at the liquid leaving the stage, which is at its bubble point. The
//K-values gmabubl Psat / (philiqbubl P) then respond correctly to T at any temperature. K_c of the
//equation-of-state packages comes from a flash and is fixed at the bubble- or dew-point values
//outside the two-phase range, which misleads the solver when its temperature is some degrees off.
    x_pc[1, :] = xliq_sc[2, :];
   x_pc[2, :] = xliq_sc[2,:];
   x_pc[3, :] = xvap_sc[2,:];
//Bubble and dew point pressures: in PhaseEquilibrium
//molar balance
//Fin + Fvap_s[1] + Fliq_s[1] = Fout + Fvap_s[2] + Fliq_s[2];
    Fin .* xin_c[:] + Fvap_s[1] .* xvap_sc[1, :] + Fliq_s[1] .* xliq_sc[1, :] = Fout .* xout_c[:] + Fvap_s[2] .* xvap_sc[2, :] + Fliq_s[2] .* xliq_sc[2, :];
//equillibrium
    xvap_sc[2, :] = gmabubl_c[:] .* Pvap_c[:] ./ philiqbubl_c[:] / P .* xliq_sc[2, :];
//Without a bubble point (retrograde) all K-values are Pbubl / P, and at P = Pbubl the equations
//accept vapour = liquid, which is not a solution
    assert(not retrograde, "Distillation tray: at " + String(T) + " K and " + String(P / 1e5) + " bar the liquid has no bubble point, and vapour and liquid came out identical. This is a false solution: give better start values (tab Initialization of the column), or lower the pressure if it is above the critical pressure of the mixture.");
//raschford rice
//    xliq_sc[2,:] = ((Fin .* xin_c[:] + Fvap_s[1] .* xvap_sc[1, :] + Fliq_s[1] .* xliq_sc[1, :])./(Fin + Fvap_s[1] + Fliq_s[1])) ./(1 .+ (Fvap_s[2]/ (Fvap_s[2] + Fliq_s[2])) * (K[:] .- 1));
//  for i in 1:Nc loop
//    xvap_sc[2,i] = ((K[i]/(K[1])) * xliq_sc[2,i]) / (1 + (K[i] / (K[1])) * xliq_sc[2,i]);
//  end for;
//summation equation
    sum(xliq_sc[2, :]) = 1;
    sum(xvap_sc[2, :]) = 1;
// Enthalpy balance
    Fin * Hin + Fvap_s[1] * Hvap_s[1] + Fliq_s[1] * Hliq_s[1] = Fout * Hout + Fvap_s[2] * Hvap_s[2] + Fliq_s[2] * Hliq_s[2] + Q;
//enthalpy calculation
    for i in 1:Nc loop
      Hliqout_c[i] = ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
      Hvapout_c[i] = ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
    end for;
    Hliq_s[2] = sum(xliq_sc[2, :] .* Hliqout_c[:]) + Hres_p[2];
    Hvap_s[2] = sum(xvap_sc[2, :] .* Hvapout_c[:]) + Hres_p[3];
//sidedraw calculation
//The product stream calculates the enthalpy Hout from T, P and the composition, as for the distillate and the bottoms.
//KeepStart: with a plain Out.T = T the start values of the product stream would replace those of the column
    if SideDraw == 0 then
      xout_c[:] = zeros(Nc);
      Fout = 0;
      Hout = 0;
      Out.T = T;
      Out.F = Fout;
      Out.S = 0;
      Out.xvap = 0;
      Out.x_pc = zeros(3, Nc);
    else
      xout_c[:] = if SideDraw == 1 then xliq_sc[2, :] else xvap_sc[2, :];
      Out.T = OMChemSim.GuessModels.KeepStart(T);
      Out.F = OMChemSim.GuessModels.KeepStart(Fout);
      for i in 1:Nc loop
        Out.x_pc[1, i] = OMChemSim.GuessModels.KeepStart(xout_c[i]);
      end for;
    end if;
    annotation(
      Diagram(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      Icon(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      __OpenModelica_commandLineOptions = "",
      Documentation(info = "<html><head></head><body><p>Part of the <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistCol\">distillation column</a>. One equilibrium stage between the condenser and the reboiler.</p><p>The model contains the material balance of each component, the equilibrium between liquid and vapour, and the energy balance. The pressure is given by the column.</p><p><code>Bin = true</code>: the stage has a feed. The column sets the heat removed <b>Q</b> of every tray to 0, because it does not offer heat loads yet.</p><p><code>SideDraw</code> tells whether a part of the liquid (1) or of the vapour (2) leaves as the product <code>Out</code>. Its flow is <code>Fout</code>. The flows to the neighbouring stages, <code>Fliq_s[2]</code> and <code>Fvap_s[2]</code>, do not include it.</p></body></html>"));
  end DistTray;
