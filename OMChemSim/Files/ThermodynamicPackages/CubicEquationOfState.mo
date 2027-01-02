within OMChemSim.Files.ThermodynamicPackages;

partial model CubicEquationOfState "Property package for a cubic equation of state (Peng-Robinson, Soave-Redlich-Kwong)"
  //====================================================================
  //  Common part of PengRobinson, PengRobinson1978 and SoaveRedlichKwong: each sets
  //  the kind of equation (eos) and the binary interaction parameters (kij_c).
  //  The equations themselves are in OMChemSim.Files.ThermodynamicFunctions.CubicEOS.
  //  K_i = phi_liq,i / phi_vap,i, both from the equation of state
  //  (van der Waals mixing rules).
  //  The bubble- and dew-point quantities are computed with the same model, so
  //  the phase-region test of the stream agrees with its flash K-values.
  //  Enthalpy and entropy of both phases are ideal gas + equation-of-state departure
  //  (or Lee-Kesler departure when LeeKeslerDepartures = true, for PR/LK);
  //  Hres_p and Sres_p carry the departure together with the terms that cancel the
  //  ideal-liquid part (heat of vaporisation, vapour pressure) of the stream's
  //  liquid component properties. Heat capacity is ideal (Cpres_p = 0).
  //====================================================================
  import OMChemSim.Files.ThermodynamicFunctions.*;
  import OMChemSim.Files.ThermodynamicFunctions.CubicEOS.{flashK, dewPoint, departure, heatCapacity, upperBoundary};
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter OMChemSim.Files.ThermodynamicFunctions.CubicEOS.Kind eos "Cubic equation of state";
  parameter Real kij_c[Nc, Nc] "Binary interaction parameters";
  parameter Real Tc_c[Nc](each unit = "K") = C.Tc;
  parameter Real Pc_c[Nc](each unit = "Pa") = C.Pc;
  parameter Real w_c[Nc] = C.AF "Acentric factors";
  parameter Boolean LeeKeslerDepartures = false "true: enthalpy and entropy departures from Lee-Kesler (PR/LK) instead of the equation of state";
  //====================================================================
  //Variables shared with the material stream
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1);
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure";
  Real Pdew(unit = "Pa", min = 0) "dew point pressure";
  Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3];
  Real gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  //Internal variables
  Real Pbublc(unit = "Pa") "Bubble pressure from the equation of state";
  Real Pdewc(unit = "Pa") "Dew pressure from the equation of state";
  Real Kbubl_c[Nc], Kdew_c[Nc] "K-values at the bubble and dew points";
  Boolean bublok, dewok "Upper (bubble) and lower (dew) limits of the two-phase region found (false: none at this temperature, e.g. above the cricondentherm)";
  Boolean retrograde "The upper limit is a second dew point (temperature between the mixture critical point and the cricondentherm); Pbubl is then the upper dew pressure";
  Real HdepL(unit = "kJ/kmol"), HdepV(unit = "kJ/kmol") "Enthalpy departures from the ideal gas";
  Real SdepL(unit = "kJ/(kmol.K)"), SdepV(unit = "kJ/(kmol.K)") "Entropy departures from the ideal gas at T, P";
  Real CpdepL(unit = "kJ/(kmol.K)"), CpdepV(unit = "kJ/(kmol.K)") "Heat capacity departures from the ideal gas";

equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  for i in 1:Nc loop
    Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
    gma_c[i] = 1;
  end for;
//Flash at T and P: K-values from an internal flash of the feed, so the stream's Rachford-Rice
//equation sees K-values that depend on z, T and P only (at the solution these are
//phi_liq(x)/phi_vap(y) for the stream's own x and y)
  K_c = flashK(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[1, i] for i in 1:Nc}, T, P, Pbubl, Kbubl_c, Pdew, Kdew_c);
//Bubble and dew points of the feed, solved inside a function so that the trivial solution
//(incipient phase = feed, both on the same root of the cubic) cannot be reached.
//The stream computes Pbubl = sum(gmabubl_c z Psat / philiqbubl_c) and
//Pdew = 1 / sum(z phivapdew_c / (gmadew_c Psat)); with the K-values at the saturation point
//these reproduce Pbublc and Pdewc.
  (Pbublc, Kbubl_c, bublok, retrograde) = upperBoundary(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[1, i] for i in 1:Nc}, T);
  (Pdewc, Kdew_c, dewok) = dewPoint(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[1, i] for i in 1:Nc}, T);
//Above the mixture critical temperature there is no bubble point; the two-phase region then ends at
//an upper dew point, which upperBoundary returns instead (retrograde = true). Without a dew point
//either (above the cricondentherm) the fluid is treated as vapour, and Pbublc is then 1e12.
//gmabubl_c must not refer to the dew point: a column stage only needs the bubble point, and would
//otherwise solve the dew point too at every step.
  for i in 1:Nc loop
    gmabubl_c[i] = if bublok and not retrograde then Kbubl_c[i] * Pbublc / Pvap_c[i] else Pbublc / Pvap_c[i];
    philiqbubl_c[i] = 1;
    gmadew_c[i] = if dewok then Kdew_c[i] * Pdewc / Pvap_c[i] elseif bublok then Pbublc / Pvap_c[i] else 1e12 / Pvap_c[i];
    phivapdew_c[i] = 1;
  end for;
//Enthalpy and entropy: ideal gas + departure. The stream's liquid component properties are
//ideal gas - heat of vaporisation (enthalpy) and ideal gas at Psat - heat of vaporisation / T
//(entropy), so those terms are added back here.
  if LeeKeslerDepartures then
    CpdepL = LeeKesler.heatCapacityLK(Nc, Tc_c, Pc_c, w_c, {x_pc[2, i] for i in 1:Nc}, T, P, true);
    CpdepV = LeeKesler.heatCapacityLK(Nc, Tc_c, Pc_c, w_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
    (HdepL, SdepL) = LeeKesler.departureLK(Nc, Tc_c, Pc_c, w_c, {x_pc[2, i] for i in 1:Nc}, T, P, true);
    (HdepV, SdepV) = LeeKesler.departureLK(Nc, Tc_c, Pc_c, w_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
  else
    CpdepL = heatCapacity(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[2, i] for i in 1:Nc}, T, P, true);
    CpdepV = heatCapacity(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
    (HdepL, SdepL) = departure(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[2, i] for i in 1:Nc}, T, P, true);
    (HdepV, SdepV) = departure(eos, Nc, Tc_c, Pc_c, w_c, kij_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
  end if;
  Hres_p[1] = 0;
  Sres_p[1] = 0;
  Hres_p[2] = HdepL + sum(x_pc[2, i] * HV(C[i].HOV, C[i].Tc, T) for i in 1:Nc);
  Sres_p[2] = SdepL + sum(x_pc[2, i] * (HV(C[i].HOV, C[i].Tc, T) / T + Modelica.Constants.R * log(Pvap_c[i] / P)) for i in 1:Nc);
  Hres_p[3] = HdepV;
  Sres_p[3] = SdepV;
//Heat capacity: ideal gas + departure. The liquid correlation of the stream is taken out again
  Cpres_p[1] = 0;
  Cpres_p[2] = CpdepL + sum(x_pc[2, i] * (VapCpId(C[i].VapCp, T) - LiqCpId(C[i].LiqCp, T, C[i].Tc, C[i].VapCp, C[i].LiqCpT)) for i in 1:Nc);
  Cpres_p[3] = CpdepV;
  annotation(
    Documentation(info = "<html><head></head><body><p>Common part of the cubic equation-of-state property packages <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a>, <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson1978\">PengRobinson1978</a> and <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong\">SoaveRedlichKwong</a> and <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler\">PengRobinsonLeeKesler</a>. A package that extends it sets <code>eos</code> and the binary interaction parameters <code>kij_c</code>, and <code>LeeKeslerDepartures = true</code> takes the enthalpy, entropy and heat capacity departures from Lee-Kesler (<a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinsonLeeKesler\">PengRobinsonLeeKesler</a>); the equations are in <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.CubicEOS\">CubicEOS</a>.</p><p>K<sub>i</sub> = &phi;<sub>i</sub><sup>L</sup> / &phi;<sub>i</sub><sup>V</sup>. The liquid uses the smallest real root of the cubic above B and the vapour the largest; where the cubic has a single real root both phases use it. Bubble and dew pressures are computed from the same equation of state, so the stream's phase region agrees with its flash.</p><p>Enthalpy, entropy and heat capacity of both phases are ideal gas plus the equation-of-state departure. The heat capacity is the temperature derivative of the enthalpy, also for the liquid, so it can differ from the liquid heat capacity correlation of ChemSep, above all for polar components. DWSIM's heat capacities for Peng-Robinson and SRK are lower: its formula leaves out a part of the second derivative of a(T), and its SRK uses volume terms of Peng-Robinson.</p><p>Between the critical temperature of the mixture and its cricondentherm there is no bubble point but a second, upper dew point (retrograde condensation). <code>Pbubl</code> is then that upper dew pressure and <code>retrograde</code> is true, so the stream is two-phase between the two dew points. The single phase at or above it is reported as vapour. Within about 1 K of the cricondentherm the very narrow two-phase band may not be found, and the stream is then vapour.</p></body></html>"));
end CubicEquationOfState;
