within Simulator.Files.OtherFunctions;

function FeedFlow "Molar flow of a feed from the molar or mass flow given in its dialog"
  extends Modelica.Icons.Function;
  input Real F(unit = "mol/s") "Molar flow";
  input Real Fm(unit = "g/s") "Mass flow";
  input Boolean MassFlow "true: Fm is given, false: F";
  input Real x[:](each unit = "1") "Mole fractions";
  input Real MW[size(x, 1)](each unit = "kg/kmol") "Molar masses";
  output Real Fmol(unit = "mol/s") "Molar flow";
algorithm
  assert(MassFlow or F > 0, "Feed stream: enter the molar flow F_feed (mol/s), greater than 0.");
  assert(not MassFlow or Fm > 0, "Feed stream: enter the mass flow Fm_feed (g/s), greater than 0.");
  Fmol := if MassFlow then Fm / sum(x .* MW) else F;
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a <a href=\"modelica://Simulator.Streams.MaterialStream\">MaterialStream</a> with <code>IsFeed = true</code>. Stops with a message if the flow is missing.</p></body></html>"));
end FeedFlow;
