within Simulator.Files.OtherFunctions;

function FeedFractions "Mole fractions of a feed from the mole or mass fractions given in its dialog"
  extends Modelica.Icons.Function;
  input Real z[:](each unit = "1") "Mole or mass fractions";
  input Real MW[size(z, 1)](each unit = "kg/kmol") "Molar masses";
  input Boolean MassFractions "true: z are mass fractions";
  output Real x[size(z, 1)](each unit = "1") "Mole fractions";
protected
  Real n[size(z, 1)];
algorithm
  assert(min(z) >= 0, "Feed stream: z_feed contains a negative fraction.");
//Fractions rounded to four decimals are accepted, e.g. three times 0.3333; the rest is normalised away
  assert(abs(sum(z) - 1) < 1.5e-4, "Feed stream: the fractions z_feed add up to " + String(sum(z)) + ", not to 1. Enter one fraction for each component of C.");
  n := if MassFractions then z ./ MW else z;
  x := n / sum(n);
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a <a href=\"modelica://Simulator.Streams.MaterialStream\">MaterialStream</a> with <code>IsFeed = true</code>. Stops with a message if a fraction is negative or if they do not add up to 1.</p></body></html>"));
end FeedFractions;
