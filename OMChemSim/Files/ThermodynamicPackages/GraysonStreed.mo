within OMChemSim.Files.ThermodynamicPackages;

model GraysonStreed "Grayson-Streed (Chao-Seader) property package"
  //====================================================================
  //  K_i = nu_i * gamma_i / phi_i
  //    nu_i    : pure-liquid fugacity coefficient, Grayson-Streed correlation
  //              (special coefficients for hydrogen and methane)
  //    gamma_i : liquid activity coefficient, regular-solution theory
  //    phi_i   : vapour fugacity coefficient, Redlich-Kwong equation of state
  //  The bubble- and dew-point quantities are computed with the same model, so
  //  the phase-region test of the stream agrees with its flash K-values.
  //  Enthalpy, entropy and heat capacity: ideal gas + Lee-Kesler departure.
  //====================================================================
  import OMChemSim.Files.ThermodynamicFunctions.*;
  import OMChemSim.Files.ThermodynamicFunctions.LeeKesler.{departureLK, heatCapacityLK};
  import OMChemSim.Files.ThermodynamicFunctions.GraysonStreed.{activity, flash, upperBoundary, dewPoint};
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Real W_c[Nc] = C.ChaoSeadAF "Acentric factor for the Chao-Seader correlation (ChemSep)";
  parameter Real SP_c[Nc] = C.ChaoSeadSP "Solubility parameter in (J/m3)^0.5 (ChemSep)";
  parameter Real V_c[Nc](each unit = "cm3/mol") = C.ChaoSeadLV * 1000 "Liquid molar volume (ChemSep, converted from m3/kmol)";
  parameter Real T_c[Nc] = C.Tc;
  parameter Real Pc_c[Nc] = C.Pc;
  parameter Real AF_c[Nc] = C.AF "Acentric factors for the Lee-Kesler departures";
  parameter Integer Kind_c[Nc] = {if Modelica.Utilities.Strings.isEqual(C[i].CAS, "1333-74-0") then 1 elseif Modelica.Utilities.Strings.isEqual(C[i].CAS, "74-82-8") then 2 else 0 for i in 1:Nc} "Correlation set: 0 general, 1 hydrogen, 2 methane";
  final parameter String NoData = MissingComponents(Nc, C.name, {SP_c[i] > 0 and V_c[i] > 0 for i in 1:Nc}) "Components without Chao-Seader data";
  //====================================================================
  //Variables shared with the material stream
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1);
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure";
  Real Pdew(unit = "Pa", min = 0) "dew point pressure";
  Boolean retrograde "Pbubl is an upper dew point: the single phase at or above it is vapour";
  Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3];
  Real gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  //Internal variables
  Real Kbubl_c[Nc], Kdew_c[Nc] "K-values at the bubble and dew point of the feed";
  Real Pbublc(unit = "Pa"), Pdewc(unit = "Pa") "Upper limit of the two-phase region (bubble point, or upper dew point if retrograde) and dew point of the feed x_pc[1, :] at T";
  Real HdepL, HdepV "Enthalpy departures of liquid and vapour", SdepL, SdepV "Entropy departures";
  Boolean bublok, dewok "Upper limit and dew point found";
initial equation
//Only a warning, as for pairs without interaction parameters. In an array (the trays of a column) only the first element gives it
  assert(not OMChemSim.Files.OtherFunctions.FirstOfArray(getInstanceName()) or NoData == "", "Grayson-Streed: no Chao-Seader data for " + NoData + ". Zeros are used, and the results can be far off. Enter values in W_c, SP_c and V_c, or use another package.", AssertionLevel.warning);
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  for i in 1:Nc loop
    Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
  end for;
//Flash at T and P: K-values from an internal flash of the feed, so that they depend on z, T and P only
  gma_c = activity(Nc, V_c, SP_c, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  K_c = flash(Nc, T_c, Pc_c, W_c, SP_c, V_c, Kind_c, {x_pc[1, i] for i in 1:Nc}, T, P, Pbubl, Kbubl_c, Pdew, Kdew_c);
//Bubble and dew points of the feed by a search inside a function, which needs no start values.
//The stream computes Pbubl = sum(gmabubl_c z Psat / philiqbubl_c) and
//Pdew = 1 / sum(z phivapdew_c / (gmadew_c Psat)); with the K-values at the saturation point
//these reproduce Pbublc and Pdewc. Without an upper limit or a dew point they are 1e12 Pa.
//gmabubl_c must not refer to the dew point: a column stage only needs the bubble point, and would
//otherwise solve the dew point too at every step.
  (Pbublc, Kbubl_c, bublok, retrograde) = upperBoundary(Nc, T_c, Pc_c, W_c, SP_c, V_c, Kind_c, {x_pc[1, i] for i in 1:Nc}, T);
  (Pdewc, Kdew_c, dewok) = dewPoint(Nc, T_c, Pc_c, W_c, SP_c, V_c, Kind_c, {x_pc[1, i] for i in 1:Nc}, T);
  for i in 1:Nc loop
    gmabubl_c[i] = if bublok and not retrograde then Kbubl_c[i] * Pbublc / Pvap_c[i] else Pbublc / Pvap_c[i];
    philiqbubl_c[i] = 1;
    gmadew_c[i] = Kdew_c[i] * Pdewc / Pvap_c[i];
    phivapdew_c[i] = 1;
  end for;
//Enthalpy, entropy and heat capacity: ideal gas + Lee-Kesler departure, as in DWSIM. The stream's liquid component
//properties are ideal gas - heat of vaporisation (enthalpy), ideal gas at Psat - heat of vaporisation / T (entropy)
//and the liquid correlation (heat capacity), so those terms are taken out again here.
  (HdepL, SdepL) = departureLK(Nc, T_c, Pc_c, AF_c, {x_pc[2, i] for i in 1:Nc}, T, P, true);
  (HdepV, SdepV) = departureLK(Nc, T_c, Pc_c, AF_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
  Hres_p[1] = 0;
  Sres_p[1] = 0;
  Cpres_p[1] = 0;
  Hres_p[2] = HdepL + sum(x_pc[2, i] * HV(C[i].HOV, C[i].Tc, T) for i in 1:Nc);
  Sres_p[2] = SdepL + sum(x_pc[2, i] * (HV(C[i].HOV, C[i].Tc, T) / T + Modelica.Constants.R * log(Pvap_c[i] / P)) for i in 1:Nc);
  Cpres_p[2] = heatCapacityLK(Nc, T_c, Pc_c, AF_c, {x_pc[2, i] for i in 1:Nc}, T, P, true) + sum(x_pc[2, i] * (VapCpId(C[i].VapCp, T) - LiqCpId(C[i].LiqCp, T, C[i].Tc, C[i].VapCp, C[i].LiqCpT)) for i in 1:Nc);
  Hres_p[3] = HdepV;
  Sres_p[3] = SdepV;
  Cpres_p[3] = heatCapacityLK(Nc, T_c, Pc_c, AF_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
  annotation(
    Documentation(info = "<html><head></head><body>
<p>Grayson-Streed (Chao-Seader) property package: K<sub>i</sub> = &nu;<sub>i</sub>&middot;&gamma;<sub>i</sub>/&phi;<sub>i</sub>.</p>
<ul>
<li>&nu;<sub>i</sub>: pure-liquid fugacity coefficient from the Grayson-Streed correlation, with its own coefficients for hydrogen (CAS 1333-74-0) and methane (CAS 74-82-8).</li>
<li>&gamma;<sub>i</sub>: regular-solution activity coefficient, ln&gamma;<sub>i</sub> = V<sub>i</sub>(&delta;<sub>i</sub> &minus; &delta;&#772;)<sup>2</sup>/(RT), &delta;&#772; the volume-fraction average.</li>
<li>&phi;<sub>i</sub>: vapour fugacity coefficient from the Redlich-Kwong equation of state.</li>
</ul>
<p>The acentric factor, solubility parameter and liquid volume default to the ChemSep Chao-Seader data (ChaoSeadAF, ChaoSeadSP in (J/m<sup>3</sup>)<sup>0.5</sup>, ChaoSeadLV); W_c, SP_c and V_c (cm<sup>3</sup>/mol) can be overridden.</p>
<p>Bubble and dew point pressures come from the same model, so the phase-region test agrees with the flash. They are found by a search in pressure (<a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.GraysonStreed\">GraysonStreed functions</a>), which needs no initial guesses. Many mixtures with hydrogen have no bubble point; <code>Pbubl</code> is then 10<sup>12</sup> Pa. Above the critical temperature <code>Pbubl</code> can be an upper dew point (<code>retrograde</code> is true).</p>
<p>Enthalpy, entropy and heat capacity are those of the ideal gas plus the departures of the Lee-Kesler (1975) correlation for each phase, as in DWSIM (<a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.LeeKesler\">LeeKesler</a>, the same as in PengRobinsonLeeKesler). They use the ordinary acentric factors (AF), not those of the Chao-Seader data.</p>
<p>53 components of the database have no solubility parameter or no liquid volume. The package gives a warning for them, because the results can be far off.</p>
<p>Range: hydrocarbons, with hydrogen and light gases, up to about 700 K (800 &deg;F) and 207 bar (3000 psia), but not above 0.8 of the critical pressure of the mixture, and with the liquid below 0.93 of its pseudo-critical temperature (mole fraction average of the critical temperatures). The lower limit is about 200 K (-100 &deg;F). The package does not check these limits. It is not meant for polar components.</p>
</body></html>"));
end GraysonStreed;
