within Simulator.UnitOperations.PFR;

model DiscretisedPFR "Plug flow reactor solved along its length: N finite-volume cells in series, with the material and energy balances of each cell"
  extends Simulator.Files.Icons.PFR;
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Reactor Specifications", group = "Component Parameters"));
  parameter Integer N(min = 1) = 20 "Number of cells along the reactor" annotation(
    Dialog(tab = "Reactor Specifications", group = "Discretisation"));
  parameter Simulator.Types.AxialScheme Scheme = Simulator.Types.AxialScheme.Upwind "Rate used for each cell: at its outlet (upwind) or the average of its inlet and outlet (trapezoidal)" annotation(
    Dialog(tab = "Reactor Specifications", group = "Discretisation"));
  parameter Simulator.Types.ReactorMode OperatingMode = Simulator.Types.ReactorMode.Isothermal "Thermal mode: isothermal, outlet temperature Tdef (linear profile), adiabatic, or a specified heat duty (spread evenly along the reactor)" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real Tdef(unit = "K") = 298.15 "Outlet temperature, if OperatingMode = OutletTemperature" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Simulator.Types.ReactionPhase ReactingPhase = Simulator.Types.ReactionPhase.Vapour "Phase of the stream, which reacts: liquid or vapour (the cells are single-phase)" annotation(
    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Simulator.Types.KineticBasis RateBasis = Simulator.Types.KineticBasis.MolarConcentration "Basis of the concentrations in the rate law: molar or mass concentration, mole or mass fractions" annotation(
    Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real Pdel(unit = "Pa") = 0 "Pressure drop across the reactor, spread linearly along its length" annotation(
    Dialog(tab = "Reactor Specifications", group = "Calculation Parameters"));
  parameter Real Eguess_r[Nr](each unit = "1") = fill(0.1, Nr) "Guess of the extent of each reaction at the outlet, as a fraction of the feed's molar flow; used only for start values (a linear profile along the reactor)" annotation(
    Dialog(tab = "Initialization"));
  parameter Real Vguess(unit = "m3") = 1 "Volume guess, used only as start value" annotation(
    Dialog(tab = "Initialization"));
  extends Simulator.Files.Models.ReactionManager.KineticReaction(Nr = 1, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {0.005}, Ef_r = {0});
  extends GuessModels.InitialGuess;
  //==========================================================================
  //Inlet and outlet streams
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet stream temperature";
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet stream molar flow";
  Real Hin(unit = "kJ/kmol", start = Htotg) "Inlet stream molar enthalpy";
  Real Sin(unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real xin_pc[3, Nc](each unit = "1", each min = 0, each max = 1, start = {xg, xg, xg}) "Inlet stream mole fractions in each phase";
  Real xvapin(unit = "1", min = 0, max = 1, start = xvapg) "Inlet stream vapour fraction";
  Real Pout(unit = "Pa", min = 0, start = Pg) "Outlet stream pressure";
  Real Tout(unit = "K", min = 0, start = Tg) "Outlet stream temperature";
  Real Fout(unit = "mol/s", min = 0, start = Fg) "Outlet stream molar flow";
  Real Hout(unit = "kJ/kmol", start = Htotg) "Outlet stream molar enthalpy";
  Real Sout(unit = "kJ/(kmol.K)") "Outlet stream molar entropy";
  Real xout_pc[3, Nc](each unit = "1", each min = 0, each max = 1, start = {xg, xg, xg}) "Outlet stream mole fractions in each phase";
  Real xvapout(unit = "1", min = 0, max = 1, start = xvapg) "Outlet stream vapour fraction";
  //==========================================================================
  //Reactor
  Real V(unit = "m3", min = 0, start = Vguess) "Reactor volume";
  Real X(unit = "1") "Conversion of the base component of the first reaction";
  Real tr(unit = "s") "Residence time";
  Real Q(unit = "W") "Heat added to the reactor (negative when heat is removed)";
  //Cell faces z = 1 (inlet) to N + 1 (outlet)
  Real E_zr[N + 1, Nr](each unit = "1", start = {{Eguess_r[r] * (z - 1) / N for r in 1:Nr} for z in 1:N + 1}) "Extent of each reaction up to each cell face, as a fraction of the feed's molar flow";
  Real X_z[N + 1](each unit = "1") "Conversion of the base component of the first reaction at each cell face";
  Real F_zc[N + 1, Nc](each unit = "mol/s") "Molar flow of each component at each cell face";
  Real T_z[N + 1](each unit = "K", each min = 0, each start = Tg) "Temperature at each cell face";
  Real P_z[N + 1](each unit = "Pa", each min = 0, each start = Pg) "Pressure at each cell face";
  Real Fv_z[N + 1](each unit = "m3/s") "Volumetric flow at each cell face";
  Real b_zc[N + 1, Nc] "Value of each component in the rate basis at each cell face: mol/m3, kg/m3 or a fraction";
  Real kf_zr[N + 1, Nr] "Forward rate constant of each reaction at each cell face";
  Real kb_zr[N + 1, Nr] "Reverse rate constant of each reaction at each cell face";
  Real r_zr[N + 1, Nr](each unit = "mol/(m3.s)") "Net rate of each reaction (consumption of its base component) at each cell face";
  Real h_zc[N + 1, Nc](each unit = "kJ/kmol") "Ideal molar enthalpy of each component in the reacting phase at each cell face (without the heat of formation)";
  //Cells n = 1 to N
  Real xi_nr[N, Nr](each unit = "mol/s") "Base component of each reaction converted in each cell";
  Real Q_n[N](each unit = "W") "Heat added to each cell";
  //==========================================================================
  Simulator.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {0, -98}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-348, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-348, 2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {350, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {350, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
protected
  final parameter Integer A = BC_r[1] "Base component of the first reaction";
  final parameter Boolean vapour = ReactingPhase == Simulator.Types.ReactionPhase.Vapour "The stream is a vapour (otherwise a liquid)";
  constant Real R = 8.314 "Gas constant in J/(mol.K)";
equation
//Connectors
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
  Out.x_pc = xout_pc;
  Out.xvap = xvapout;
  En.Q = Q;
//Checks
  assert(ReactingPhase <> Simulator.Types.ReactionPhase.Mixture, "Discretised PFR: ReactingPhase = Mixture would need phase equilibrium in each cell, which is not available yet. For a single-phase feed choose Simulator.Types.ReactionPhase.Liquid or Vapour.");
  assert(if vapour then xvapin >= 1 - 1e-6 else xvapin <= 1e-6, "Discretised PFR: the feed must be a single-phase " + (if vapour then "vapour" else "liquid") + " (its vapour fraction is " + String(xvapin) + ").");
//Inlet face
  F_zc[1, :] = Fin * xin_pc[1, :];
  E_zr[1, :] = zeros(Nr);
  T_z[1] = Tin;
//Molar flows from the extents of the reactions
  for z in 2:N + 1 loop
    F_zc[z, :] = F_zc[1, :] + Fin * Coef_cr * (E_zr[z, :] ./ {abs(Coef_cr[BC_r[r], r]) for r in 1:Nr});
  end for;
  for z in 1:N + 1 loop
    X_z[z] = (F_zc[1, A] - F_zc[z, A]) / F_zc[1, A];
    P_z[z] = Pin - Pdel * (z - 1) / N;
  end for;
//Properties and rates at each face
  for z in 1:N + 1 loop
    if vapour then
      Fv_z[z] = sum(F_zc[z, :]) * R * T_z[z] / P_z[z];
      for j in 1:Nc loop
        h_zc[z, j] = Simulator.Files.ThermodynamicFunctions.HVapId(C[j].SH, C[j].VapCp, C[j].HOV, C[j].Tc, T_z[z]);
      end for;
    else
//component volumes add, with the Rackett densities (as in the PFR), in kg/m3
      Fv_z[z] = sum(F_zc[z, :] .* C[:].MW * 1e-3 ./ Simulator.Files.ThermodynamicFunctions.DensityRacket(Nc, T_z[z], P_z[z], C[:].Pc, C[:].Tc, C[:].Racketparam, C[:].AF, C[:].MW, {Simulator.Files.ThermodynamicFunctions.Psat(C[j].VP, T_z[z]) for j in 1:Nc}));
      for j in 1:Nc loop
        h_zc[z, j] = Simulator.Files.ThermodynamicFunctions.HLiqId(C[j].SH, C[j].VapCp, C[j].HOV, C[j].Tc, T_z[z]);
      end for;
    end if;
//(the same definitions as Simulator.UnitOperations.PFR.RateBasisValues)
    if RateBasis == Simulator.Types.KineticBasis.MolarConcentration then
      b_zc[z, :] = F_zc[z, :] / Fv_z[z];
    elseif RateBasis == Simulator.Types.KineticBasis.MassConcentration then
      b_zc[z, :] = F_zc[z, :] .* C[:].MW * 1e-3 / Fv_z[z];
    elseif RateBasis == Simulator.Types.KineticBasis.MoleFraction then
      b_zc[z, :] = F_zc[z, :] / sum(F_zc[z, :]);
    else
      b_zc[z, :] = F_zc[z, :] .* C[:].MW / sum(F_zc[z, :] .* C[:].MW);
    end if;
    for r in 1:Nr loop
      kf_zr[z, r] = Simulator.Files.Models.ReactionManager.Arhenious(Nr, Af_r[r], Ef_r[r], T_z[z]);
      kb_zr[z, r] = Simulator.Files.Models.ReactionManager.Arhenious(Nr, Ab_r[r], Eb_r[r], T_z[z]);
      r_zr[z, r] = kf_zr[z, r] * product({if abs(DO_cr[j, r]) > 0 then b_zc[z, j] ^ DO_cr[j, r] else 1 for j in 1:Nc}) - kb_zr[z, r] * product({if abs(RO_cr[j, r]) > 0 then b_zc[z, j] ^ RO_cr[j, r] else 1 for j in 1:Nc});
    end for;
  end for;
//Material and energy balances of each cell
  for n in 1:N loop
    xi_nr[n, :] = Fin * (E_zr[n + 1, :] - E_zr[n, :]);
    if Scheme == Simulator.Types.AxialScheme.Upwind then
      xi_nr[n, :] = V / N * r_zr[n + 1, :];
    else
      xi_nr[n, :] = V / N * (r_zr[n, :] + r_zr[n + 1, :]) / 2;
    end if;
//enthalpies in kJ/kmol = J/mol, so the flows give W; Hr_r is per mole of each reaction's base component converted
    sum(F_zc[n, :] .* h_zc[n, :]) + Q_n[n] = sum(F_zc[n + 1, :] .* h_zc[n + 1, :]) + sum(Hr_r .* xi_nr[n, :]);
  end for;
//Thermal mode
  if OperatingMode == Simulator.Types.ReactorMode.Isothermal then
    T_z[2:N + 1] = fill(Tin, N);
  elseif OperatingMode == Simulator.Types.ReactorMode.OutletTemperature then
    T_z[2:N + 1] = {Tin + (Tdef - Tin) * n / N for n in 1:N};
  elseif OperatingMode == Simulator.Types.ReactorMode.HeatDuty then
//the heat duty Q is specified by an equation or through the energy stream, and spread evenly
    Q_n[2:N] = fill(Q_n[1], N - 1);
  else
    Q_n = zeros(N);
  end if;
  Q = sum(Q_n);
//Outlet
  X = X_z[N + 1];
  tr = V / N * sum(1 ./ Fv_z[2:N + 1]);
  Pout = Pin - Pdel;
  Tout = T_z[N + 1];
  Fout = sum(F_zc[N + 1, :]);
  xout_pc[1, :] = F_zc[N + 1, :] / Fout;
  annotation(
    Documentation(info = "<html><head></head><body>
<p>The <b>discretised PFR</b> solves a plug flow reactor along its length. The reactor volume V is divided into N equal cells in series; each cell has a material balance for every component and an energy balance, and the temperature, volumetric flow, concentrations and rate are evaluated at the faces between cells. Unlike the <a href=\"modelica://Simulator.UnitOperations.PFR.PFR\">PFR</a>, whose design equation uses the inlet temperature, the rate here follows the temperature along the reactor, so adiabatic and heated reactors are calculated properly.</p>
<p>The volume V and the conversion X of the base component are both variables: specify the volume (for example <i>B1.V = 5</i>, the reactor is rated, as in DWSIM) or the conversion (<i>B1.X = 0.5</i>, the reactor is designed, as in the PFR).</p>
<h4>Cells</h4>
<p>In cell n each reaction j converts &xi;<sub>n,j</sub> = (V/N) r<sub>j</sub> of its base component B<sub>j</sub>, and the molar flows follow the stoichiometry, F<sub>i,n+1</sub> = F<sub>i,n</sub> + &Sigma;<sub>j</sub> (&nu;<sub>ij</sub>/|&nu;<sub>B<sub>j</sub>j</sub>|) &xi;<sub>n,j</sub>. The net rate of reaction j is r<sub>j</sub> = k<sub>f,j</sub> &prod; b<sub>i</sub><sup>DO<sub>ij</sub></sup> - k<sub>b,j</sub> &prod; b<sub>i</sub><sup>RO<sub>ij</sub></sup>, with both rate constants at the local temperature (the reverse term is zero unless a reverse Arrhenius constant Ab_r is given). The rate used for a cell is</p>
<ul><li><b>Upwind</b> (default): the rate at the cell's outlet, so the cells act as stirred tanks in series. It is robust; the error in the conversion falls as 1/N.</li>
<li><b>Trapezoidal</b>: the average of the rates at the cell's inlet and outlet. The error falls as 1/N<sup>2</sup>, but the profile can oscillate when a single cell converts most of its feed.</li></ul>
<p>In each cell, &Sigma; F<sub>i,n</sub> h<sub>i</sub>(T<sub>n</sub>) + Q<sub>n</sub> = &Sigma; F<sub>i,n+1</sub> h<sub>i</sub>(T<sub>n+1</sub>) + &Sigma;<sub>j</sub> &Delta;H<sub>r,j</sub> &xi;<sub>n,j</sub>, with ideal enthalpies of the reacting phase (ideal gas, or ideal liquid: ideal gas less the heat of vaporisation) and the heat of reaction from the ideal-gas heats of formation.</p>
<p>The unknowns along the reactor are the extents of the reactions at the cell faces, as fractions of the feed's molar flow; they start from a linear profile up to <b>Eguess_r</b> (tab Initialization; also <b>Vguess</b> for the volume). <b>X_z</b> is the conversion of the first reaction's base component along the reactor.</p>
<p>The pressure falls linearly from the inlet by <b>Pdel</b> at the outlet, and each face uses its own pressure (for the gas volume and the liquid densities).</p>
<h4>Parameters</h4>
<ul><li><b>N</b> and <b>Scheme</b>: number of cells and rate scheme (tab Reactor Specifications, group Discretisation)</li>
<li><b>OperatingMode</b> (<a href=\"modelica://Simulator.Types.ReactorMode\">Simulator.Types.ReactorMode</a>): <b>Isothermal</b>; <b>OutletTemperature</b> (the temperature changes linearly from the inlet to <b>Tdef</b>); <b>Adiabatic</b>; or <b>HeatDuty</b> (the heat duty Q is specified, by an equation or through the energy stream, and spread evenly along the reactor)</li>
<li><b>ReactingPhase</b>: <b>Liquid</b> or <b>Vapour</b>; the feed must be single-phase. Mixture would need phase equilibrium in every cell and is rejected for now.</li>
<li><b>RateBasis</b> (<a href=\"modelica://Simulator.Types.KineticBasis\">Simulator.Types.KineticBasis</a>): as in the PFR. In every basis the rate of the base component is in mol/(m<sup>3</sup>.s).</li>
<li><b>Pdel</b>: pressure drop across the reactor, spread linearly along its length (default 0)</li>
<li>Kinetics: any number of reactions <b>Nr</b>, reversible or not, with the parameters of the <a href=\"modelica://Simulator.Files.Models.ReactionManager.KineticReaction\">kinetic reaction</a>: base component, stoichiometric coefficients, forward orders, Arrhenius constant and activation energy, and for a reversible reaction the reverse orders RO_cr, Arrhenius constant Ab_r and activation energy Eb_r. X is the conversion of the first reaction's base component.</li></ul>
<h4>Assumptions</h4>
<ul><li>Single-phase stream with ideal properties: the vapour is an ideal gas and the liquid's component volumes add (Rackett densities at the local temperature, as in the PFR).</li>
<li>The pressure drop is given (Pdel) and linear along the reactor; it is not calculated from the flow (for example with the Ergun equation).</li>
<li>The outlet stream gets its enthalpy from its own thermodynamic package; for a non-ideal package it can differ slightly from the ideal enthalpies of the cells.</li></ul>
</body></html>"));
end DiscretisedPFR;
