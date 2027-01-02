within OMChemSim.Files.ThermodynamicPackages;

model LeeKeslerPlocker "Lee-Kesler-Plocker property package"
  //====================================================================
  //  K_i = phi_liq,i / phi_vap,i, enthalpy, entropy and heat capacity departures, all from the
  //  Lee-Kesler-Plocker corresponding-states correlation (OMChemSim.Files.ThermodynamicFunctions.LeeKesler).
  //  Same structure as CubicEquationOfState: bubble and dew points and the flash are solved
  //  inside functions, so the stream's phase-region test agrees with its flash.
  //====================================================================
  import OMChemSim.Files.ThermodynamicFunctions.*;
  import OMChemSim.Files.ThermodynamicFunctions.LeeKesler.{flashKLKP, saturationLKP, departureLKP, heatCapacityLKP, upperBoundaryLKP};
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Real kij_c[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPLKP(Nc, C.CAS) "Binary interaction parameters (1 = none)";
  parameter Real Tc_c[Nc](each unit = "K") = C.Tc;
  parameter Real Pc_c[Nc](each unit = "Pa") = C.Pc;
  parameter Real Vc_c[Nc](each unit = "m3/mol") = C.Vc / 1000 "Critical volumes";
  parameter Real w_c[Nc] = C.AF "Acentric factors";
  parameter Real MW_c[Nc] = C.MW "Molar masses (g/mol)";
  parameter Boolean H2_c[Nc] = {Modelica.Utilities.Strings.isEqual(C[i].CAS, "1333-74-0") for i in 1:Nc} "Hydrogen: uses effective critical constants";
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
  Real Pbublc(unit = "Pa") "Bubble pressure from LKP";
  Real Pdewc(unit = "Pa") "Dew pressure from LKP";
  Real Kbubl_c[Nc], Kdew_c[Nc] "K-values at the bubble and dew points";
  Boolean bublok, dewok "Upper (bubble) and lower (dew) limits of the two-phase region found (false: none at this temperature, e.g. above the cricondentherm)";
  Boolean retrograde "The upper limit is a second dew point (temperature between the mixture critical point and the cricondentherm); Pbubl is then the upper dew pressure";
  Real HdepL(unit = "kJ/kmol"), HdepV(unit = "kJ/kmol") "Enthalpy departures from the ideal gas";
  Real SdepL(unit = "kJ/(kmol.K)"), SdepV(unit = "kJ/(kmol.K)") "Entropy departures from the ideal gas at T, P";
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  for i in 1:Nc loop
    Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
    gma_c[i] = 1;
  end for;
  K_c = flashKLKP(Nc, Tc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[1, i] for i in 1:Nc}, T, P, Pbubl, Kbubl_c, Pdew, Kdew_c);
  (Pbublc, Kbubl_c, bublok, retrograde) = upperBoundaryLKP(Nc, Tc_c, Pc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[1, i] for i in 1:Nc}, T);
  (Pdewc, Kdew_c, dewok) = saturationLKP(Nc, Tc_c, Pc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[1, i] for i in 1:Nc}, T, false);
  for i in 1:Nc loop
    gmabubl_c[i] = if bublok and not retrograde then Kbubl_c[i] * Pbublc / Pvap_c[i] else Pbublc / Pvap_c[i];
    philiqbubl_c[i] = 1;
    gmadew_c[i] = if dewok then Kdew_c[i] * Pdewc / Pvap_c[i] elseif bublok then Pbublc / Pvap_c[i] else 1e12 / Pvap_c[i];
    phivapdew_c[i] = 1;
  end for;
  (HdepL, SdepL) = departureLKP(Nc, Tc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[2, i] for i in 1:Nc}, T, P, true);
  (HdepV, SdepV) = departureLKP(Nc, Tc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
  Hres_p[1] = 0;
  Sres_p[1] = 0;
  Hres_p[2] = HdepL + sum(x_pc[2, i] * HV(C[i].HOV, C[i].Tc, T) for i in 1:Nc);
  Sres_p[2] = SdepL + sum(x_pc[2, i] * (HV(C[i].HOV, C[i].Tc, T) / T + Modelica.Constants.R * log(Pvap_c[i] / P)) for i in 1:Nc);
  Hres_p[3] = HdepV;
  Sres_p[3] = SdepV;
//Heat capacity: ideal gas + departure. The liquid correlation of the stream is taken out again
  Cpres_p[1] = 0;
  Cpres_p[2] = heatCapacityLKP(Nc, Tc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[2, i] for i in 1:Nc}, T, P, true) + sum(x_pc[2, i] * (VapCpId(C[i].VapCp, T) - LiqCpId(C[i].LiqCp, T, C[i].Tc, C[i].VapCp, C[i].LiqCpT)) for i in 1:Nc);
  Cpres_p[3] = heatCapacityLKP(Nc, Tc_c, Vc_c, w_c, MW_c, H2_c, kij_c, {x_pc[3, i] for i in 1:Nc}, T, P, false);
  annotation(
    Documentation(info = "<html><head></head><body><p>Lee-Kesler-Pl&ouml;cker (LKP) corresponding-states property package: fugacity coefficients of both phases, enthalpy, entropy and heat capacity departures from the Lee-Kesler correlation with the mixing rules of Pl&ouml;cker, Knapp and Prausnitz (1978) and binary interaction parameters from <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.BIPLKP\">BIPLKP</a> (pairs not in the table: k<sub>ij</sub> = 1). Hydrogen uses the effective critical constants of Gunn, Chueh and Prausnitz, which depend on temperature. Equations: <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.LeeKesler\">LeeKesler</a>.</p><p>K<sub>i</sub> = &phi;<sub>i</sub><sup>L</sup>/&phi;<sub>i</sub><sup>V</sup>; the liquid uses the smallest and the vapour the largest root of each reference fluid. Bubble and dew pressures come from the same model, so the stream's phase region agrees with its flash. The heat capacity is the temperature derivative of the enthalpy, also for the liquid.</p><p>LKP is meant for hydrocarbons and light gases, including hydrogen, at high pressure; it is not suited to polar or associating mixtures.</p><p>Many mixtures with hydrogen have no bubble point: they are in two phases at any pressure above the dew point. <code>Pbubl</code> is then 10<sup>12</sup> Pa.</p><p>Between the critical temperature of the mixture and its cricondentherm there is no bubble point but a second, upper dew point (retrograde condensation). <code>Pbubl</code> is then that upper dew pressure and <code>retrograde</code> is true, so the stream is two-phase between the two dew points. The single phase at or above it is reported as vapour. Within about 1 K of the cricondentherm the very narrow two-phase band may not be found, and the stream is then vapour.</p></body></html>"));
end LeeKeslerPlocker;
