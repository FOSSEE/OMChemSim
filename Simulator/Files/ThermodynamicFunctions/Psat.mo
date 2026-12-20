within Simulator.Files.ThermodynamicFunctions;

  function Psat "Function to compute vapor pressure at given temperature"
    extends Modelica.Icons.Function;
    input Real VP[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Pvap(unit = "Pa") "Vapor pressure";
  algorithm
    //Equation 101 is written out so that the solver can differentiate it symbolically
    Pvap := if VP[1] == 101 then exp(VP[2] + VP[3] / T + VP[4] * log(T) + VP[5] .* T .^ VP[6]) else Simulator.Files.ThermodynamicFunctions.Correlation(VP, T);
    annotation(Inline = true);
  end Psat;
