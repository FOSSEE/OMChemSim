within Simulator.Files.OtherFunctions;

function FeedComponents "Mole fractions of a feed from the flows of its components given in its dialog"
  extends Modelica.Icons.Function;
  input Real F[:](each unit = "mol/s") "Molar flow of each component";
  output Real x[size(F, 1)](each unit = "1") "Mole fractions";
algorithm
  assert(min(F) >= 0, "Feed stream: the flow of a component (Fc_feed or Fmc_feed) is negative.");
  assert(sum(F) > 0, "Feed stream: enter the flow of each component, Fc_feed (mol/s) or Fmc_feed (g/s) as selected in FlowSpec; at least one must be greater than 0.");
  x := F / sum(F);
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a <a href=\"modelica://Simulator.Streams.MaterialStream\">MaterialStream</a> with <code>IsFeed = true</code>. Stops with a message if a flow is negative or if all are missing.</p></body></html>"));
end FeedComponents;
