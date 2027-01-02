within OMChemSim.GuessModels;

function KeepStartDerivative "Time derivative of KeepStart"
  extends Modelica.Icons.Function;
  input Real u;
  input Real du;
  output Real dy;
algorithm
  dy := du;
  annotation(
    Inline = false,
    Documentation(info = "<html><head></head><body><p>OpenModelica needs it to differentiate <a href=\"modelica://OMChemSim.GuessModels.KeepStart\">KeepStart</a>. Do not use it directly.</p></body></html>"));
end KeepStartDerivative;
