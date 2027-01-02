within OMChemSim.GuessModels;

model GuessInput "Guesses of pressure and flow"

  parameter Real Pg(unit = "Pa") = 101325 "Pressure guess, used only for start values" annotation(Dialog(tab = "Initialization"));
  parameter Real Fg(unit = "mol/s") = 60 "Flow guess, used only for start values" annotation(Dialog(tab = "Initialization"));
  annotation(
    Documentation(info = "<html><head></head><body><p>The guesses of pressure and flow. See <a href=\"modelica://OMChemSim.GuessModels.InitialGuess\">InitialGuess</a>.</p></body></html>"));
end GuessInput;
