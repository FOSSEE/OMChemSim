within Simulator.UnitOperations.PFR;

function PerformancePFR "Function to return the integral of the Integral function using an adaptive Lobatto rule"
  extends Modelica.Icons.Function;
  input Integer Nc "Number of components";
  input Integer Base_comp "Index of the base component";
  input Real DO_c[Nc] "Order of the reaction in each component";
  input Real Co_c[Nc] "Inlet concentration of each component";
  input Real Coef_c[Nc] "Stoichiometric coefficient of each component";
  input Real F "Inlet molar flow of the base component in the reacting phase";
  input Real k "Rate constant";
  input Real X "Conversion of the base component";
  output Real V "Reactor volume";
algorithm
  V := Modelica.Math.Nonlinear.quadratureLobatto(function Integral(Nc = Nc, Base_comp = Base_comp, DO_c = DO_c, Co_c = Co_c, Coef_c = Coef_c, Fao = F, k = k), 0, X);
  annotation(obsolete = "Obsolete, removed in version 3.0: the PFR now uses DesignVolume (correct for every rate basis); this one is only right for MolarConcentration",
    Documentation(info = "<html><head></head><body>This function using an adaptive Lobattor rule calls the <a href = \"modelica://Modelica.Math.Nonlinear.quadratureLobatto\">QuadratureLobatto</a> function and return the integral of the <a href = \"modelica://Simulator.UnitOperations.PFR.Integral\">Integral</a> function used in performace equation of a PFR:<p>V = F<sub>A0</sub> &int;<sub>0</sub><sup>X</sup> dX / (-r<sub>A</sub>)</p><p>where A is the base component.</p></body></html>"));
end PerformancePFR;
