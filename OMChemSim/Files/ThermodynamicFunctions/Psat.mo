within OMChemSim.Files.ThermodynamicFunctions;

  function Psat "Function to compute vapor pressure at given temperature"
    extends Modelica.Icons.Function;
    input Real VP[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Pvap(unit = "Pa") "Vapor pressure";
  algorithm
    //Equation 101 is written out so that the solver can differentiate it symbolically
    Pvap := if VP[1] == 101 then exp(VP[2] + VP[3] / T + VP[4] * log(T) + VP[5] .* T .^ VP[6]) else OMChemSim.Files.ThermodynamicFunctions.Correlation(VP, T);
    annotation(Inline = true,
      Documentation(info = "<html><head></head><body><p>Vapour pressure of a pure component, usually from equation 101: P<sup>sat</sup> = exp(A + B/T + C ln T + D T<sup>E</sup>). Above the critical temperature, the curve is extrapolated.</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end Psat;
