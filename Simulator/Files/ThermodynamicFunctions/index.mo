within Simulator.Files.ThermodynamicFunctions;

function index "Position of a text in a list"
  extends Modelica.Icons.Function;
  input String[:] comps;
  input String comp;
  output Integer i;
algorithm
  i := Modelica.Math.BooleanVectors.firstTrueIndex({k == comp for k in comps});
  annotation(
    Documentation(info = "<html><head></head><body><p>Position of the text <code>comp</code> in the list <code>comps</code>, or 0 if it is not in the list. The library itself uses <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.FindString\">FindString</a>.</p></body></html>"));
end index;
