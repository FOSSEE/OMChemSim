within OMChemSim.UnitOperations.DistillationColumn;

  model Cond "Model of a condenser used in distillation column"
    import OMChemSim.Files.*;
    parameter Integer Nc(start = 2) "Number of components";
    parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    parameter Boolean Bin = false;
    parameter Boolean UseStartProfile = false "true: start from StartProfile, false: from the guesses of InitialGuess" annotation(Evaluate = true);
    parameter Real StartProfile[3, 3 + 2 * Nc] = zeros(3, 3 + 2 * Nc) "Start values of the stage above, this stage and the stage below: rows of OMChemSim.GuessModels.ColumnProfile";
    //Thermodynamic package variables, T, P, x_pc and the bubble and dew points
    extends OMChemSim.Files.Models.PhaseEquilibrium(P(start = Pg), T(min = 0, start = if UseStartProfile then StartProfile[2, 1] else Tg), x_pc(start = if UseStartProfile then {StartProfile[2, 4:3 + Nc], StartProfile[2, 4:3 + Nc], StartProfile[2, 4 + Nc:3 + 2 * Nc]} else {xguess, xguess, xguess}), Pdew(start = Pmax), Pbubl(start = Pmin));
    Real Fin(unit = "mol/s", min = 0, start =Fg) "Feed molar flow rate";
    Real xin_c[Nc](each unit = "1", each min = 0, each max = 1, start=xg) "Feed components mole fraction"; 
    Real xvapin_c[Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then StartProfile[3, 4 + Nc:3 + 2 * Nc] else fill(xvapg, Nc)) "Inlet components vapor molar fraction"; 
    Real Hin(unit = "kJ/kmol",start=Htotg) "Feed inlet molar enthalpy";
   
    Real Fout(unit = "mol/s", min = 0, start = if UseStartProfile then StartProfile[3, 3] - StartProfile[2, 2] else Fg) "Side draw molar flow";
    Real Fvapin(unit = "mol/s", min = 0, start = if UseStartProfile then StartProfile[3, 3] else Fg) "Inlet vapor molar flow";
    Real Fliqout(unit = "mol/s", min = 0, start = if UseStartProfile then StartProfile[2, 2] else Fg) "Outlet liquid molar flow";
    Real xout_c[Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then StartProfile[2, 4 + Nc:3 + 2 * Nc] else xg) "Side draw components mole fraction";
    Real xliqout_c[Nc](each unit = "1", each min = 0, each max = 1, start = if UseStartProfile then StartProfile[2, 4:3 + Nc] else fill(xliqg, Nc)) "Outlet components liquid mole fraction";
    
    Real Hvapin(unit = "kJ/kmol",start=Hvapg) "Inlet vapor molar enthalpy";
    Real Hliqout(unit = "kJ/kmol",start=Hliqg) "Outlet liquid molar enthalpy";
    Real Q(unit = "W") "Heat load";
    Real Hout(unit = "kJ/kmol",start=Htotg) "Side draw molar enthalpy";
    Real Hliqout_c[Nc](each unit = "kJ/kmol") "Outlet liquid components molar enthalpy";
    
    
    //String sideDrawType(start = "Null");
    //L or V
    parameter OMChemSim.Types.CondenserType CondType = OMChemSim.Types.CondenserType.Total "Condenser type: total (liquid distillate) or partial (vapour distillate)";
    parameter String Ctype = "" "Deprecated, removed in version 3.0: use CondType. If set, it overrides CondType: ''Total'' or ''Partial''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
  protected
    final parameter OMChemSim.Types.CondenserType CondType_used = if Ctype == "Total" then OMChemSim.Types.CondenserType.Total elseif Ctype == "Partial" then OMChemSim.Types.CondenserType.Partial else CondType "CondType, or the value given by the deprecated Ctype" annotation(Evaluate = true);
  public
    replaceable OMChemSim.Files.Interfaces.matConn In(Nc = Nc) if Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.matConn In_Dmy(Nc = Nc, P = 0, T = 0, x_pc = zeros(3, Nc), F = 0, H = 0, S = 0, xvap = 0) if not Bin annotation(
      Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn Out_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn In_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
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
    Out_Liq.F = Fliqout;
    Out_Liq.H = Hliqout;
    Out_Liq.x_c[:] = xliqout_c[:];
    In_Vap.F = Fvapin;
    In_Vap.H = Hvapin;
    In_Vap.x_c[:] = xvapin_c[:];
    En.Q = Q;
//Adjustment for thermodynamic packages
//The package is evaluated at the reflux, which is at its bubble point. The
//K-values gmabubl Psat / (philiqbubl P) then respond correctly to T at any temperature. K_c of the
//equation-of-state packages comes from a flash and is fixed at the bubble- or dew-point values
//outside the two-phase range, which misleads the solver when its temperature is some degrees off.
    x_pc[1, :] = xliqout_c[:];
     x_pc[2, :] = xliqout_c[:];
     x_pc[3, :] = gmabubl_c[:] .* Pvap_c[:] ./ philiqbubl_c[:] / P .* x_pc[2, :];
//Bubble and dew point pressures: in PhaseEquilibrium
//molar balance
//Fin + Fvapin = Fout + Fliqout;
    Fin .* xin_c[:] + Fvapin .* xvapin_c[:] = Fout .* xout_c[:] + Fliqout .* xliqout_c[:];
//equillibrium
    assert(Ctype == "" or Ctype == "Total" or Ctype == "Partial", "Condenser: Ctype = \"" + Ctype + "\" is not one of \"Total\", \"Partial\". Better: leave Ctype empty and set CondType = OMChemSim.Types.CondenserType.Total or Partial.");
    if CondType_used == OMChemSim.Types.CondenserType.Partial then
      xout_c[:] = gmabubl_c[:] .* Pvap_c[:] ./ philiqbubl_c[:] / P .* xliqout_c[:];
    else
      xout_c[:] = xliqout_c[:];
    end if;
//Without a bubble point (retrograde) all K-values are Pbubl / P, and at P = Pbubl the equations
//accept vapour = liquid, which is not a solution
    assert(not retrograde, "Condenser: at " + String(T) + " K and " + String(P / 1e5) + " bar the liquid has no bubble point, and vapour and liquid came out identical. This is a false solution: give better start values (tab Initialization of the column), or lower the pressure if it is above the critical pressure of the mixture.");
//summation equation
//  sum(xliqout_c[:]) = 1;
    sum(xout_c[:]) = 1;
// Enthalpy balance
    Fin * Hin + Fvapin * Hvapin = Fout * Hout + Fliqout * Hliqout + Q;
//Temperature calculation: bubble point of the liquid (total condenser) or dew point of the
//vapour distillate (partial condenser), both with the thermodynamic package of the column.
//With Raoult's law (K = Psat/P) these are P = sum(x Psat) and 1/P = sum(y/Psat).
//Total condenser: Pbubl and not sum(K x) = 1, because the equation-of-state packages return the
//K-values of the bubble point for any subcooled liquid, so that sum is 1 at every temperature below it.
//Written as a ratio because it solves much faster than P = Pbubl (residual of order 1, not 1e5).
    if CondType_used == OMChemSim.Types.CondenserType.Total then
      Pbubl / P = 1;
    else
      sum(xliqout_c[:]) = 1;
    end if;
// outlet liquid molar enthalpy calculation
    for i in 1:Nc loop
      Hliqout_c[i] = OMChemSim.Files.ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
    end for;
    Hliqout = sum(xliqout_c[:] .* Hliqout_c[:]) + Hres_p[2];
    annotation(
      Diagram(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      Icon(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      __OpenModelica_commandLineOptions = "",
      Documentation(info = "<html><head></head><body><p>Part of the <a href=\"modelica://OMChemSim.UnitOperations.DistillationColumn.DistCol\">distillation column</a>. The condenser is stage 1.</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th>CondType</th><th>Distillate <code>Out</code></th></tr><tr><td>Total</td><td>Liquid at its bubble point, with the composition of the reflux</td></tr><tr><td>Partial</td><td>Vapour in equilibrium with the reflux</td></tr></table><p>The model contains the material balance of each component, the equilibrium between liquid and vapour, and the energy balance. The pressure is given by the column.</p><p><b>Q</b> (W) is the heat removed. The condenser can have a feed (<code>Bin = true</code>).</p></body></html>"));
  end Cond;
