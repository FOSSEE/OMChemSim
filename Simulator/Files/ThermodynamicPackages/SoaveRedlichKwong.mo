within Simulator.Files.ThermodynamicPackages;

model SoaveRedlichKwong "Soave-Redlich-Kwong equation of state property package"
  //Soave-Redlich-Kwong (1972) with binary interaction parameters from BIPSRK.
  extends Simulator.Files.ThermodynamicPackages.CubicEquationOfState(final eos = Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind.SRK, kij_c = Simulator.Files.ThermodynamicFunctions.BIPSRK(Nc, C.CAS));
  annotation(
    Documentation(info = "<html><head></head><body><p>Soave-Redlich-Kwong equation of state with van der Waals mixing rules and binary interaction parameters from <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.BIPSRK\">BIPSRK</a>.</p><p>P = RT/(V - b) - a(T)/[V(V + b)]</p><p>a<sub>i</sub> = 0.42748 R<sup>2</sup>T<sub>c,i</sub><sup>2</sup>/P<sub>c,i</sub> [1 + m<sub>i</sub>(1 - &radic;T<sub>r,i</sub>)]<sup>2</sup>, b<sub>i</sub> = 0.08664 RT<sub>c,i</sub>/P<sub>c,i</sub>, m = 0.48 + 1.574&omega; - 0.176&omega;<sup>2</sup>.</p><p>ln &phi;<sub>i</sub> = b<sub>i</sub>/b (Z - 1) - ln(Z - B) - A/B (2&Sigma;<sub>j</sub>x<sub>j</sub>a<sub>ij</sub>/a - b<sub>i</sub>/b) ln(1 + B/Z)</p><p>H<sup>R</sup> = RT(Z - 1) + (T da/dT - a)/b ln(1 + B/Z),&nbsp;&nbsp;S<sup>R</sup> = R ln(Z - B) + (da/dT)/b ln(1 + B/Z)</p><p>Reference: G. Soave, Equilibrium constants from a modified Redlich-Kwong equation of state, Chem. Eng. Sci. 27 (1972) 1197-1203. Equations: see <a href=\"modelica://Simulator.Files.ThermodynamicPackages.CubicEquationOfState\">CubicEquationOfState</a>.</p></body></html>"));
end SoaveRedlichKwong;
