within Simulator.UnitOperations.PFR;

function RateBasisValues "Value of each component in the rate basis of a kinetic reaction, from the molar flows of the reacting phase"
  extends Modelica.Icons.Function;
  input Integer Nc "Number of components";
  input Simulator.Types.KineticBasis Basis "Basis of the rate law";
  input Real F_c[Nc](each unit = "mol/s") "Molar flow of each component in the reacting phase";
  input Real Fv(unit = "m3/s") "Volumetric flow of the reacting phase";
  input Real MW_c[Nc](each unit = "kg/kmol") "Molecular weight of each component";
  output Real b_c[Nc] "Value of each component in the rate basis: mol/m3, kg/m3 or a fraction";
algorithm
  if Basis == Simulator.Types.KineticBasis.MolarConcentration then
    b_c := F_c / Fv;
  elseif Basis == Simulator.Types.KineticBasis.MassConcentration then
    b_c := F_c .* MW_c * 1e-3 / Fv;
  elseif Basis == Simulator.Types.KineticBasis.MoleFraction then
    b_c := F_c / sum(F_c);
  else
    b_c := F_c .* MW_c / sum(F_c .* MW_c);
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Value b<sub>i</sub> of each component in the basis of the rate law, from the molar flows F<sub>i</sub> (mol/s) of the reacting phase, its volumetric flow Q (m<sup>3</sup>/s) and the molecular weights MW<sub>i</sub> (kg/kmol):</p><ul><li><b>MolarConcentration</b>: b<sub>i</sub> = F<sub>i</sub> / Q, in mol/m<sup>3</sup></li><li><b>MassConcentration</b>: b<sub>i</sub> = F<sub>i</sub> MW<sub>i</sub> / (1000 Q), in kg/m<sup>3</sup></li><li><b>MoleFraction</b>: b<sub>i</sub> = F<sub>i</sub> / &Sigma; F<sub>j</sub></li><li><b>MassFraction</b>: b<sub>i</sub> = F<sub>i</sub> MW<sub>i</sub> / &Sigma; F<sub>j</sub> MW<sub>j</sub></li></ul><p>The fractions need no density, so they stay exact when the number of moles changes along the reactor.</p></body></html>"));
end RateBasisValues;
