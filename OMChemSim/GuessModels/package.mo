within OMChemSim;
package GuessModels "Start values for the solver"
  extends Modelica.Icons.UtilitiesPackage;
  annotation(
    Documentation(info = "<html><head></head><body><p>Start values for the solver. They do not change the solution, but decide whether it is found. The streams and unit operations extend <a href=\"modelica://OMChemSim.GuessModels.InitialGuess\">InitialGuess</a>; its parameters are on the tab <b>Initialization</b>. <a href=\"modelica://OMChemSim.GuessModels.ColumnProfile\">ColumnProfile</a> and <a href=\"modelica://OMChemSim.GuessModels.AbsorberProfile\">AbsorberProfile</a> calculate an approximate profile of a column from its feeds.</p></body></html>"));
end GuessModels;
