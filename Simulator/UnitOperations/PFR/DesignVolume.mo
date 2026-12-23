within Simulator.UnitOperations.PFR;

function DesignVolume "Volume of a PFR for a given conversion of the base component, in any rate basis"
  extends Modelica.Icons.Function;
  input Integer Nc "Number of components";
  input Integer Base_comp "Index of the base component";
  input Real DO_c[Nc] "Order of the reaction in each component";
  input Real Coef_c[Nc] "Stoichiometric coefficient of each component";
  input Real Fo_c[Nc](each unit = "mol/s") "Inlet molar flow of each component in the reacting phase";
  input Real Fv(unit = "m3/s") "Inlet volumetric flow of the reacting phase";
  input Real MW_c[Nc](each unit = "kg/kmol") "Molecular weight of each component";
  input Simulator.Types.KineticBasis Basis "Basis of the rate law";
  input Real k "Rate constant: -r_A in mol/(m3.s) = k * product of b_i^DO_i";
  input Real X "Conversion of the base component";
  input Real vm_c[Nc](each unit = "m3/mol") = zeros(Nc) "Molar volume of each component in the reacting phase: the volumetric flow changes by vm_c times the change in molar flow (zeros: constant volumetric flow)";
  output Real V(unit = "m3") "Reactor volume";
algorithm
  V := Modelica.Math.Nonlinear.quadratureLobatto(function Simulator.UnitOperations.PFR.DesignIntegrand(Nc = Nc, Base_comp = Base_comp, DO_c = DO_c, Coef_c = Coef_c, Fo_c = Fo_c, Fv = Fv, MW_c = MW_c, Basis = Basis, k = k, vm_c = vm_c), 0, X);
  annotation(
    Documentation(info = "<html><head></head><body><p>Reactor volume from the PFR design equation</p><p>V = F<sub>A0</sub> &int;<sub>0</sub><sup>X</sup> dX / (-r<sub>A</sub>)</p><p>where A is the base component, integrated with the adaptive Lobatto rule <a href=\"modelica://Modelica.Math.Nonlinear.quadratureLobatto\">quadratureLobatto</a> over the integrand <a href=\"modelica://Simulator.UnitOperations.PFR.DesignIntegrand\">DesignIntegrand</a>, in any rate basis.</p></body></html>"));
end DesignVolume;
