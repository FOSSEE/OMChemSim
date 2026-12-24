within Simulator.Files.ThermodynamicPackages;

model Wilson "Wilson activity coefficient property package"
  //  Modified Raoult's law, K_i = gamma_i Psat_i / P, with gamma from the Wilson equation
  //  and an ideal vapour. Liquid molar volumes are fixed at 298.15 K (see WilsonVolume).
  //  The Wilson equation cannot predict two liquid phases.
  import Simulator.Files.ThermodynamicFunctions.*;
  parameter Integer Nc "Number of components";
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
  parameter Real A_cc[Nc, Nc] = Simulator.Files.ThermodynamicFunctions.BIPWilson(Nc, C.CAS) "Interaction parameters A_ij (cal/mol)";
  parameter Real V_c[Nc](each unit = "m3/mol") = {Simulator.Files.ThermodynamicFunctions.WilsonVolume(C[i].LiqDen, C[i].Tc, C[i].Pc, C[i].Tb, C[i].AF, C[i].Racketparam) for i in 1:Nc} "Liquid molar volumes";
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
  Real xliqdew_c[Nc] "Liquid in equilibrium with the vapour x_pc[1, :] at its dew point";
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  retrograde = false;
  for i in 1:Nc loop
    Pvap_c[i] = Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
    xliqdew_c[i] = x_pc[1, i] * Pdew / (gmadew_c[i] * Pvap_c[i]);
  end for;
  gma_c = gammaWilson(Nc, A_cc, V_c, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  gmabubl_c = gammaWilson(Nc, A_cc, V_c, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  gmadew_c = gammaWilson(Nc, A_cc, V_c, xliqdew_c, {x_pc[1, i] for i in 1:Nc}, T);
  philiqbubl_c = ones(Nc);
  phivapdew_c = ones(Nc);
  K_c = gma_c .* Pvap_c / P;
  Cpres_p = zeros(3);
  Hres_p = zeros(3);
  Sres_p = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body><p>Wilson activity coefficient model with an ideal vapour (modified Raoult's law):</p><p>K<sub>i</sub> = &gamma;<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P</p><p>ln &gamma;<sub>i</sub> = 1 - ln(&Sigma;<sub>j</sub> x<sub>j</sub>&Lambda;<sub>ij</sub>) - &Sigma;<sub>k</sub> x<sub>k</sub>&Lambda;<sub>ki</sub> / &Sigma;<sub>j</sub> x<sub>j</sub>&Lambda;<sub>kj</sub>,&nbsp;&nbsp;&Lambda;<sub>ij</sub> = (V<sub>j</sub>/V<sub>i</sub>) exp(-A<sub>ij</sub>/RT)</p><p>Interaction parameters A<sub>ij</sub> (cal/mol) come from <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.BIPWilson\">BIPWilson</a> (ChemSep wilson.ipd); pairs not in the table get A<sub>ij</sub> = 0. The liquid molar volumes V<sub>i</sub> are fixed at 298.15 K, as in DWSIM (<a href=\"modelica://Simulator.Files.ThermodynamicFunctions.WilsonVolume\">WilsonVolume</a>). Both can be changed through the parameters <code>A_cc</code> and <code>V_c</code>.</p><p>The Wilson equation cannot describe two liquid phases: use NRTL or UNIQUAC for partially miscible liquids. Enthalpy and entropy are those of the ideal-gas and liquid correlations (no excess enthalpy), as in the NRTL and UNIQUAC packages.</p><p>Reference: G. M. Wilson, Vapor-liquid equilibrium. XI. A new expression for the excess free energy of mixing, J. Am. Chem. Soc. 86 (1964) 127-130.</p></body></html>"));
end Wilson;
