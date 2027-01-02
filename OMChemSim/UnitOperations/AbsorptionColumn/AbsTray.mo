within OMChemSim.UnitOperations.AbsorptionColumn;

model AbsTray "Model of a tray used in absorption column"
    import OMChemSim.Files.*;
    parameter Integer Nc(start = 2) "Number of components";
    parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
//The solver iterates on the deviations of the tray from an approximate profile, which AbsCol calculates from its feeds.
//They start at "no deviation", so the guesses on the tab Initialization hardly matter.
    input Real Prof[3 + 2 * Nc] "Approximate state of the tray: row of OMChemSim.GuessModels.AbsorberProfile";
    Real dT(start = 0) "Temperature: relative deviation from the profile" annotation(__OpenModelica_tearingSelect = TearingSelect.always);
    Real rL(start = 1) "Liquid flow: ratio to the profile" annotation(__OpenModelica_tearingSelect = TearingSelect.always);
    Real rV(start = 1) "Vapour flow: ratio to the profile" annotation(__OpenModelica_tearingSelect = TearingSelect.always);
    Real dx[Nc](each start = 0) "Liquid composition: deviation from the profile" annotation(__OpenModelica_tearingSelect = TearingSelect.always);
    //Thermodynamic package variables, T, P, x_pc and the bubble and dew points
    extends OMChemSim.Files.Models.PhaseEquilibrium(P(start = Pg), T(min = 0, start = Tg), x_pc(start = {xguess, xg, yg}), Pdew(start = Pmax), Pbubl(start = Pmin));
    Real Fvap_s[2](each min = 0, start={Fg,Fg});
    Real Fliq_s[2](each min = 0, start={Fliqg,Fliqg});
    Real xvap_sc[2, Nc](each min = 0, each max = 1, start = {yg, yg}) "Vapour compositions (start: guessed vapour composition, not the vapour fraction)";
    Real xliq_sc[2, Nc](each min = 0, each max = 1, start = {xg, xg}) "Liquid compositions (start: guessed liquid composition, not the liquid fraction)";
    Real Hvap_s[2](start={Hvapg,Hvapg}), Hliq_s[2](start={Hliqg,Hliqg}), Hvapout_c[Nc], Hliqout_c[Nc];

    OMChemSim.Files.Interfaces.trayConn In_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn Out_Liq(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn Out_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, 40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Files.Interfaces.trayConn In_Vap(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {50, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  
    extends GuessModels.InitialGuess(HalfVapourGuess = true);
  equation
//Deviations from the profile. With KeepStart, and with the deviations written out in the balances below, they stay the
//unknowns of the solver; otherwise OpenModelica replaces them by T and xliq_sc, which start from the guesses
    T = OMChemSim.GuessModels.KeepStart(Prof[1] * (1 + dT));
    Fliq_s[2] = Prof[2] * rL;
    Fvap_s[2] = Prof[3] * rV;
    for i in 1:Nc loop
      xliq_sc[2, i] = OMChemSim.GuessModels.KeepStart(Prof[3 + i] + dx[i]);
    end for;
//connector equation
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
    for i in 1:Nc loop
      Fvap_s[1] * xvap_sc[1, i] + Fliq_s[1] * xliq_sc[1, i] = Prof[3] * rV * xvap_sc[2, i] + Prof[2] * rL * Prof[3 + i] + Prof[2] * rL * dx[i];
    end for;
//equillibrium
    xvap_sc[2, :] = gmabubl_c[:] .* Pvap_c[:] ./ philiqbubl_c[:] / P .* xliq_sc[2, :];
//Without a bubble point (retrograde) all K-values are Pbubl / P, and at P = Pbubl the equations
//accept vapour = liquid, which is not a solution
    assert(not retrograde, "Absorption tray: at " + String(T) + " K and " + String(P / 1e5) + " bar the liquid has no bubble point, and vapour and liquid came out identical. This is a false solution: give better start values (tab Initialization of the column), or lower the pressure if it is above the critical pressure of the mixture.");
//raschford rice
//  xliq_sc[2, :] = ((Fvap_s[1] .* xvap_sc[1, :] + Fliq_s[1] .* xliq_sc[1, :])/(Fvap_s[1] + Fliq_s[1]))./(1 .+ (Fvap_s[1]/(Fliq_s[1] + Fvap_s[1])) .* (K[:] .- 1));
//  for i in 1:Nc loop
//    xvap_sc[2,i] = ((K[i]/(K[1])) * xliq_sc[2,i]) / (1 + (K[i] / (K[1])) * xliq_sc[2,i]);
//  end for;
//summation equation
    sum(xliq_sc[2, :]) = 1;
    sum(xvap_sc[2, :]) = 1;
// Enthalpy balance
    Fvap_s[1] * Hvap_s[1] + Fliq_s[1] * Hliq_s[1] = Fvap_s[2] * Hvap_s[2] + Fliq_s[2] * Hliq_s[2];
//enthalpy calculation
    for i in 1:Nc loop
      Hliqout_c[i] = ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Prof[1] + Prof[1] * dT);
      Hvapout_c[i] = ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Prof[1] + Prof[1] * dT);
    end for;
    Hliq_s[2] = sum(xliq_sc[2, :] .* Hliqout_c[:]) + Hres_p[2];
    Hvap_s[2] = sum(xvap_sc[2, :] .* Hvapout_c[:]) + Hres_p[3];
    annotation(
      Diagram(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      Icon(coordinateSystem(extent = {{-100, -40}, {100, 40}})),
      __OpenModelica_commandLineOptions = "",
      Documentation(info = "<html><head></head><body><p>Part of the <a href=\"modelica://OMChemSim.UnitOperations.AbsorptionColumn.AbsCol\">absorption column</a>. One equilibrium stage without a feed, side draw or heat duty.</p><p>The model contains the material balance of each component, the equilibrium between liquid and vapour, and the energy balance. The pressure is given by the column.</p><p>The solver iterates on the deviations from the approximate profile <code>Prof</code>, which the column calculates from its feeds (<a href=\"modelica://OMChemSim.GuessModels.AbsorberProfile\">AbsorberProfile</a>).</p></body></html>"));
  end AbsTray;
