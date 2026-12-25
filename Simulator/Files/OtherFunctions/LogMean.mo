within Simulator.Files.OtherFunctions;

function LogMean "Logarithmic mean of two positive numbers, also when they are equal"
  extends Modelica.Icons.Function;
  input Real a "First number, > 0";
  input Real b "Second number, > 0";
  output Real m "(a - b)/log(a/b)";
protected
  Real d = (a - b) / (a + b);
algorithm
//(a - b)/log(a/b) is 0/0 at a = b: use its series there (relative error below 1e-13)
  if abs(d) < 1e-3 then
    m := (a + b) / 2 * (1 - d ^ 2 / 3 - 4 * d ^ 4 / 45);
  else
    m := (a - b) / log(a / b);
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Logarithmic mean, as used for the mean temperature difference of a heat exchanger. For nearly equal numbers, where the usual formula becomes 0/0, it uses the series (a + b)/2 (1 - d<sup>2</sup>/3 - 4 d<sup>4</sup>/45) with d = (a - b)/(a + b).</p></body></html>"));
end LogMean;
