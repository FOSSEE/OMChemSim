within OMChemSim.Files.ThermodynamicPackages;

model UNIFAC "UNIFAC activity coefficient property package"
  //  Modified Raoult's law, K_i = gamma_i Psat_i / P, with gamma from the UNIFAC group contribution method
  //  and an ideal vapour. One liquid phase only.
  import OMChemSim.Files.ThermodynamicFunctions.*;
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Integer Ng "Number of different groups in the mixture";
  parameter Real nu_cg[Nc, Ng] "Number of groups of each kind in each component";
  parameter Real R_g[Ng] "Volume parameters of the groups";
  parameter Real Q_g[Ng] "Surface area parameters of the groups";
  parameter Real a_gg[Ng, Ng](each unit = "K") "Interaction parameters a_mn between the groups";
  parameter Boolean Poynting = false "true: multiply the vapour pressures by the Poynting factors exp(V (P - Psat) / RT)" annotation(
    Evaluate = true,
    choices(checkBox = true));
  final parameter Real groups[Nc + 2 + Ng, Ng] = cat(1, nu_cg, {R_g}, {Q_g}, a_gg) "All group parameters, as gammaUNIFAC needs them";
  //====================================================================
  //Variables shared with the material stream
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1);
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure";
  Real Pdew(unit = "Pa", min = 0) "Dew point pressure";
  Boolean retrograde "Pbubl is an upper dew point: never with this package";
  Real K_c[Nc], gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  Real Cpres_p[3] "Residual heat capacity", Hres_p[3] "Residual enthalpy", Sres_p[3] "Residual entropy";
  //====================================================================
  Real cpoy_c[Nc](each unit = "1/Pa") "V / RT for the Poynting correction";
  Real Ppoy_c[Nc](each unit = "Pa") "Vapour pressures times the Poynting factors at P";
  Real xliqdew_c[Nc] "Liquid in equilibrium with the vapour x_pc[1, :] at its dew point";
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  retrograde = false;
  for i in 1:Nc loop
    Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
  end for;
//Without liquid (x_pc[2, :] = 0) the function uses the feed composition: gma_c stays defined
  gma_c = gammaUNIFAC(Nc, groups, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  gmabubl_c = gammaUNIFAC(Nc, groups, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
//Dew point by a search inside a function, which needs no start values from the stream
  (gmadew_c, xliqdew_c) = GammaPhi.dewPoint(GammaPhi.Model.UNIFAC, Nc, zeros(Nc, Nc), zeros(Nc, Nc), ones(Nc), ones(Nc), {x_pc[1, i] for i in 1:Nc}, Pvap_c, T, cpoy_c, groups);
//Poynting correction: Pbubl and Pdew are calculated from Psat / philiqbubl_c and Psat / phivapdew_c
  if Poynting then
    cpoy_c = {PoyntingExponent(C[i].LiqDen, C[i].Tc, T) for i in 1:Nc};
    Ppoy_c = Pvap_c .* PoyntingCF(Nc, cpoy_c, Pvap_c, P);
    philiqbubl_c = 1 ./ PoyntingCF(Nc, cpoy_c, Pvap_c, GammaPhi.bubblePressure(Nc, {x_pc[1, i] for i in 1:Nc}, gmabubl_c, Pvap_c, cpoy_c));
    phivapdew_c = 1 ./ PoyntingCF(Nc, cpoy_c, Pvap_c, GammaPhi.dewPressure(Nc, {x_pc[1, i] for i in 1:Nc}, gmadew_c, Pvap_c, cpoy_c));
  else
    cpoy_c = zeros(Nc);
    Ppoy_c = Pvap_c;
    philiqbubl_c = ones(Nc);
    phivapdew_c = ones(Nc);
  end if;
//Flash at T and P inside a function: K_c depends on the feed composition, T and P only
  K_c = GammaPhi.flash(GammaPhi.Model.UNIFAC, Nc, zeros(Nc, Nc), zeros(Nc, Nc), ones(Nc), ones(Nc), {x_pc[1, i] for i in 1:Nc}, Ppoy_c, T, P, Pbubl, gmabubl_c, Pdew, gmadew_c, groups);
  Cpres_p = zeros(3);
  Hres_p = zeros(3);
  Sres_p = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body><p>UNIFAC group contribution method with an ideal vapour (modified Raoult's law):</p><p>K<sub>i</sub> = &gamma;<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P</p><p>UNIFAC estimates the activity coefficients from the groups of atoms in the molecules, so it needs no measurements of the mixture. Use it if NRTL, Wilson and UNIQUAC have no parameters for a pair of components.</p><p>The groups are not part of the component data and must be entered: their number <b>Ng</b>, how many of them each component has (<b>nu_cg</b>, one row for each component), their volumes <b>R_g</b> and surface areas <b>Q_g</b>, and the interaction parameters <b>a_gg</b> in K. The published tables of the original UNIFAC method contain them. For example, for ethanol (CH<sub>3</sub>, CH<sub>2</sub>, OH) and water (H<sub>2</sub>O):</p><pre>extends OMChemSim.Files.ThermodynamicPackages.UNIFAC(
  Ng = 4,
  nu_cg = {{1, 1, 1, 0}, {0, 0, 0, 1}},
  R_g = {0.9011, 0.6744, 1.0, 0.92},
  Q_g = {0.848, 0.54, 1.2, 1.4},
  a_gg = {{0, 0, 986.5, 1318}, {0, 0, 986.5, 1318},
          {156.4, 156.4, 0, 353.5}, {300, 300, -229.1, 0}});</pre><p>The activity coefficients are calculated by <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.gammaUNIFAC\">gammaUNIFAC</a>, the dew point and the flash in <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.GammaPhi\">GammaPhi</a>. A split into two liquid phases is not calculated. Enthalpy, entropy and heat capacity are ideal (no residual terms). <b>Poynting</b> works as in <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.UNIQUAC\">UNIQUAC</a>.</p></body></html>"));
end UNIFAC;
