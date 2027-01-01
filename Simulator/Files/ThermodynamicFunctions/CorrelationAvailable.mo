within Simulator.Files.ThermodynamicFunctions;

function CorrelationAvailable "True when Correlation can evaluate these coefficients (data present, equation implemented, critical temperature given if the form needs it)"
  extends Modelica.Icons.Function;
  input Real coef[6] "{equation number, A, B, C, D, E}";
  input Boolean withTc "true if a critical temperature will be passed";
  output Boolean available;
protected
  Integer eq = integer(coef[1] + 0.5);
algorithm
  available := eq == 1 or eq == 2 or eq == 3 or eq == 4 or eq == 10 or eq == 16 or eq == 100 or eq == 101 or eq == 102 or eq == 103 or eq == 104 or eq == 105 or eq == 107 or eq == 115 or withTc and (eq == 106 or eq == 114 or eq == 116);
  annotation(
    Documentation(info = "<html><head></head><body><p>Use it before <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Correlation\">Correlation</a>, which stops for an equation that is not implemented. A component without data has the equation number 0, and the result is then false.</p></body></html>"));
end CorrelationAvailable;
