package CompoundSeparatorChecks "Compound separator: specification of each component (SepSpec_c) and the deprecated text option SepFact_c"
  extends Modelica.Icons.ExamplesPackage;

  model OldTextOptions "Compound separator example with SepSpec_c = {InletMolarPercent, MolarFlow} but the deprecated SepFact_c = {\"Molar_Flow\", \"Mass_Flow\"}: the text options must win, giving exactly the example's results"
    extends Simulator.Examples.CompoundSeparator.CompSepSimulation(B1(SepSpec_c = {Simulator.Types.SeparationSpec.InletMolarPercent, Simulator.Types.SeparationSpec.MolarFlow}, SepFact_c = {"Molar_Flow", "Mass_Flow"}));
  end OldTextOptions;

  model PartlyOldTextOption "SepFact_c = {\"Molar_Flow\", \"\"} with SepSpec_c = {InletMassPercent, MassFlow}: component 1 takes the text option, component 2 keeps SepSpec_c, giving exactly the example's results"
    extends Simulator.Examples.CompoundSeparator.CompSepSimulation(B1(SepSpec_c = {Simulator.Types.SeparationSpec.InletMassPercent, Simulator.Types.SeparationSpec.MassFlow}, SepFact_c = {"Molar_Flow", ""}));
  end PartlyOldTextOption;

  model MisspeltTextOption "SepFact_c = {\"Molar_Flow\", \"Mass flow\"}: left component 2 without its specification before (\"too few equations\"); must now be rejected"
    extends Simulator.Examples.CompoundSeparator.CompSepSimulation(B1(SepFact_c = {"Molar_Flow", "Mass flow"}));
  end MisspeltTextOption;
end CompoundSeparatorChecks;
