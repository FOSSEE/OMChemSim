within Simulator.GuessModels;

function KeepStartDerivative "Time derivative of KeepStart"
  extends Modelica.Icons.Function;
  input Real u;
  input Real du;
  output Real dy;
algorithm
  dy := du;
  annotation(
    Inline = false);
end KeepStartDerivative;
