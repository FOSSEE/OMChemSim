package MixerChecks "Checks for the mixer's outlet pressure option"
  model OldTextOption "The Mixer example set with the deprecated text option outPress = \"Inlet_Average\" instead of PressureCalc: must give the same outlet pressure, the average of the six inlets"
    extends Simulator.Examples.Mixer.MixerSimulation(B1(PressureCalc = Simulator.Types.OutletPressure.InletMinimum, outPress = "Inlet_Average"));
  equation
    assert(abs(B1.Pout - sum(B1.Pin) / B1.NI) < 1e-6, "outPress = \"Inlet_Average\" did not give the average inlet pressure");
  end OldTextOption;

  model MisspeltTextOption "The deprecated text option with a typo (\"Inlet_Averge\"): the Mixer's assertion must reject it (OpenModelica does so while translating the model) instead of silently using another option"
    extends Simulator.Examples.Mixer.MixerSimulation(B1(outPress = "Inlet_Averge"));
  end MisspeltTextOption;
end MixerChecks;
