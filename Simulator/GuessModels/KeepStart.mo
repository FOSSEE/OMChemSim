within Simulator.GuessModels;

function KeepStart "Returns its argument: an equation y = KeepStart(u) that keeps the start values of y and u apart"
  extends Modelica.Icons.Function;
  input Real u;
  output Real y;
algorithm
  y := u;
  annotation(
    Inline = false,
    derivative = KeepStartDerivative,
    Documentation(info = "<html><head></head><body><p>OpenModelica merges two variables linked by <code>y = u</code> into one, with only one of their start values. A distillation column's temperatures and compositions at the ends would then start from the guesses of the product streams, not from those of the column. Written as <code>y = KeepStart(u)</code> they stay two variables with the same value, each with its own start value.</p></body></html>"));
end KeepStart;
