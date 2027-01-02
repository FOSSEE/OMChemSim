within OMChemSim.Files.ThermodynamicPackages;

model Wilson "Wilson activity coefficient property package"
  //  Modified Raoult's law, K_i = gamma_i Psat_i / P, with gamma from the Wilson equation
  //  and an ideal vapour. Liquid molar volumes are fixed at 298.15 K (see WilsonVolume).
  //  The Wilson equation cannot predict two liquid phases.
  import OMChemSim.Files.ThermodynamicFunctions.*;
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Real A_cc[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPWilson(Nc, C.CAS) "Interaction parameters A_ij (cal/mol)";
  parameter Real V_c[Nc](each unit = "m3/mol") = {OMChemSim.Files.ThermodynamicFunctions.WilsonVolume(C[i].LiqDen, C[i].Tc, C[i].Pc, C[i].Tb, C[i].AF, C[i].Racketparam) for i in 1:Nc} "Liquid molar volumes";
  parameter Boolean Poynting = false "true: multiply the vapour pressures by the Poynting factors exp(V (P - Psat) / RT)" annotation(
    Evaluate = true,
    choices(checkBox = true));
  final parameter String NoParameters = MissingPairs(Nc, C.name, A_cc) "Pairs without interaction parameters";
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
initial equation
//Only a warning: pairs without parameters are common, and their effect can be small
//In an array (the trays of a column) only the first element gives it
  assert(not OMChemSim.Files.OtherFunctions.FirstOfArray(getInstanceName()) or NoParameters == "", "Wilson: no interaction parameters for " + NoParameters + ". For these pairs A_cc = 0 is used, so only the liquid volumes count. Enter values in A_cc if you have them.", AssertionLevel.warning);
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  retrograde = false;
  for i in 1:Nc loop
    Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
  end for;
  gma_c = gammaWilson(Nc, A_cc, V_c, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  gmabubl_c = gammaWilson(Nc, A_cc, V_c, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
//Dew point by a search inside a function, which needs no start values from the stream
  (gmadew_c, xliqdew_c) = GammaPhi.dewPoint(GammaPhi.Model.Wilson, Nc, A_cc, zeros(Nc, Nc), V_c, ones(Nc), {x_pc[1, i] for i in 1:Nc}, Pvap_c, T, cpoy_c);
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
  K_c = GammaPhi.flash(GammaPhi.Model.Wilson, Nc, A_cc, zeros(Nc, Nc), V_c, ones(Nc), {x_pc[1, i] for i in 1:Nc}, Ppoy_c, T, P, Pbubl, gmabubl_c, Pdew, gmadew_c);
  Cpres_p = zeros(3);
  Hres_p = zeros(3);
  Sres_p = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body><p>Wilson activity coefficient model with an ideal vapour (modified Raoult's law):</p><p>K<sub>i</sub> = &gamma;<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P</p><p>ln &gamma;<sub>i</sub> = 1 - ln(&Sigma;<sub>j</sub> x<sub>j</sub>&Lambda;<sub>ij</sub>) - &Sigma;<sub>k</sub> x<sub>k</sub>&Lambda;<sub>ki</sub> / &Sigma;<sub>j</sub> x<sub>j</sub>&Lambda;<sub>kj</sub>,&nbsp;&nbsp;&Lambda;<sub>ij</sub> = (V<sub>j</sub>/V<sub>i</sub>) exp(-A<sub>ij</sub>/RT)</p><p>Interaction parameters A<sub>ij</sub> (cal/mol) come from <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.BIPWilson\">BIPWilson</a> (ChemSep wilson.ipd); pairs not in the table get A<sub>ij</sub> = 0 and give a warning. The liquid molar volumes V<sub>i</sub> are fixed at 298.15 K, as in DWSIM (<a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.WilsonVolume\">WilsonVolume</a>). Both can be changed through the parameters <code>A_cc</code> and <code>V_c</code>.</p><p>The Wilson equation cannot describe two liquid phases: use NRTL or UNIQUAC for partially miscible liquids. Enthalpy and entropy are those of the ideal-gas and liquid correlations (no excess enthalpy), as in the NRTL and UNIQUAC packages.</p><p>Reference: G. M. Wilson, Vapor-liquid equilibrium. XI. A new expression for the excess free energy of mixing, J. Am. Chem. Soc. 86 (1964) 127-130.</p><p>With <b>Poynting</b> = true, each vapour pressure is multiplied by the Poynting factor exp(V<sub>i</sub>(P - P<sub>i</sub><sup>sat</sup>)/RT). Set it in every model that extends the package, for example <font face=\"Courier New\">extends OMChemSim.Files.ThermodynamicPackages.Wilson(Poynting = true)</font>. It is off by default: its effect is small at low pressure, and the vapour is taken as ideal, which is normally the larger error. DWSIM applies it by default, with |P - P<sub>i</sub><sup>sat</sup>| (see <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.PoyntingCF\">PoyntingCF</a>).</p></body></html>"));
end Wilson;
