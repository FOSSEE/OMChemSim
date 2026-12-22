within Simulator.GuessModels;

model GuessInput 

  parameter Real Pg(unit = "Pa") = 101325 "Pressure guess, used only for start values" annotation(Dialog(tab = "Initialization"));
  parameter Real Fg(unit = "mol/s") = 60 "Flow guess, used only for start values" annotation(Dialog(tab = "Initialization"));

end GuessInput;
