within Simulator.UnitOperations.PFR;

function DesignIntegrand "Integrand F_A0/(-r_A) of the PFR design equation at conversion u of the base component, in any rate basis"
  extends Modelica.Math.Nonlinear.Interfaces.partialScalarFunction;
  input Integer Nc "Number of components";
  input Integer Base_comp "Index of the base component";
  input Real DO_c[Nc] "Order of the reaction in each component";
  input Real Coef_c[Nc] "Stoichiometric coefficient of each component";
  input Real Fo_c[Nc](each unit = "mol/s") "Inlet molar flow of each component in the reacting phase";
  input Real Fv(unit = "m3/s") "Inlet volumetric flow of the reacting phase (constant along the reactor)";
  input Real MW_c[Nc](each unit = "kg/kmol") "Molecular weight of each component";
  input Simulator.Types.KineticBasis Basis "Basis of the rate law";
  input Real k "Rate constant: -r_A in mol/(m3.s) = k * product of b_i^DO_i";
protected
  Real F_c[Nc](each unit = "mol/s") "Molar flow of each component in the reacting phase at conversion u";
  Real b_c[Nc] "Value of each component in the rate basis at conversion u";
  Real Rate(unit = "mol/(m3.s)") "Rate of consumption of the base component at conversion u";
algorithm
  F_c := Fo_c + Coef_c / abs(Coef_c[Base_comp]) * Fo_c[Base_comp] * u;
  b_c := Simulator.UnitOperations.PFR.RateBasisValues(Nc, Basis, F_c, Fv, MW_c);
  Rate := k;
  for i in 1:Nc loop
    if DO_c[i] <> 0 then
      Rate := Rate * b_c[i] ^ DO_c[i];
    end if;
  end for;
  y := Fo_c[Base_comp] / Rate;
  annotation(
    Documentation(info = "<html><head></head><body><p>Integrand F<sub>A0</sub>/(-r<sub>A</sub>) of the PFR design equation, as a function of the conversion u of the base component A.</p><p>The molar flows follow the stoichiometry exactly, F<sub>i</sub> = F<sub>i0</sub> + (&nu;<sub>i</sub>/|&nu;<sub>A</sub>|) F<sub>A0</sub> u, and each component's value in the rate basis is taken from them with <a href=\"modelica://Simulator.UnitOperations.PFR.RateBasisValues\">RateBasisValues</a>. The rate is -r<sub>A</sub> = k &prod; b<sub>i</sub><sup>DO<sub>i</sub></sup> in mol/(m<sup>3</sup>.s). The volumetric flow is taken as constant (the inlet value), so the concentration bases assume constant density; the mole and mass fractions need no density and are exact.</p></body></html>"));
end DesignIntegrand;
