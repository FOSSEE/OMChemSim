within Simulator.UnitOperations.PFR;

function Integral "Function to define the integral part used in the performance equation of a plug flow reactor"
  extends Modelica.Math.Nonlinear.Interfaces.partialScalarFunction;
  input Integer Nc "Number of components";
  input Integer Base_comp "Index of the base component";
  input Real DO_c[Nc] "Order of the reaction in each component";
  input Real Co_c[Nc] "Inlet concentration of each component";
  input Real Coef_c[Nc] "Stoichiometric coefficient of each component";
  input Real Fao "Inlet molar flow of the base component";
  input Real k "Rate constant";
protected
  Real Rate "Rate of consumption of the base component at conversion u";
algorithm
// -r_A = k * product of C_i^DO_i, with C_i = C_i0 + (nu_i/|nu_A|) * C_A0 * u (constant density)
  Rate := k;
  for i in 1:Nc loop
    if DO_c[i] <> 0 then
      Rate := Rate * (Co_c[i] + Coef_c[i] / abs(Coef_c[Base_comp]) * Co_c[Base_comp] * u) ^ DO_c[i];
    end if;
  end for;
  y := Fao / Rate;
  annotation(obsolete = "Obsolete, removed in version 3.0: the PFR now uses DesignIntegrand (correct for every rate basis); this one is only right for MolarConcentration",
    Documentation(info = "<html><head></head><body>Integrand F<sub>A0</sub>/(-r<sub>A</sub>) of the PFR performance equation, as a function of the conversion u of the base component A. Each concentration follows the stoichiometry, C<sub>i</sub> = C<sub>i0</sub> + (&nu;<sub>i</sub>/|&nu;<sub>A</sub>|) C<sub>A0</sub> u, at constant density, and -r<sub>A</sub> = k &prod; C<sub>i</sub><sup>DO<sub>i</sub></sup>.</body></html>"));
end Integral;
