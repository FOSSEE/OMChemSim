package SplitterChecks "Checks for the splitter's specification option"
  model OldTextOption "The Splitter example set with the deprecated text option CalcType = \"Molar_Flow\" instead of SplitCalc: the outlet molar flows must equal the specification values"
    extends Simulator.Examples.Splitter.SplitterSimulation(B1(SplitCalc = Simulator.Types.SplitSpec.SplitRatio, CalcType = "Molar_Flow"));
  equation
    assert(max(abs(B1.Fout_c - B1.SpecVal_s)) < 1e-9, "CalcType = \"Molar_Flow\" did not set the outlet molar flows");
  end OldTextOption;

  model MisspeltTextOption "The deprecated text option with a typo (\"Molar_flow\"): the Splitter's assertion must reject it (OpenModelica does so while translating the model) instead of leaving the model an equation short"
    extends Simulator.Examples.Splitter.SplitterSimulation(B1(CalcType = "Molar_flow"));
  end MisspeltTextOption;
end SplitterChecks;
