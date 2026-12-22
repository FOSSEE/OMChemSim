package CondenserChecks "Checks for the condenser type option of the distillation and shortcut columns"
  model DistColumnOldTextOption "Distillation example 1 (partial condenser) set with the deprecated text option Ctype = \"Partial\" and CondType = Total: the text option must win, giving the partial condenser's vapour distillate at 362.46 K"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex1(B1(CondType = Simulator.Types.CondenserType.Total, Ctype = "Partial"));
  equation
    assert(B1.Dist.xvap > 0.999 and abs(B1.condenser.T - 362.4611) < 1e-3, "Ctype = \"Partial\" did not give the partial condenser of example 1");
  end DistColumnOldTextOption;

  model DistColumnMisspeltTextOption "Deprecated text option with a typo (\"partial\"): the column's assertion must reject it instead of leaving the condenser an equation short"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex1(B1(Ctype = "partial"));
  end DistColumnMisspeltTextOption;

  model ShortcutOldTextOption "ShortcutChecks.Partial set with Ctype = \"Partial\" and CondType = Total: the text option must win, giving the partial condenser's 353.84 K"
    extends ShortcutChecks.Partial(B1(CondType = Simulator.Types.CondenserType.Total, Ctype = "Partial"));
  equation
    assert(abs(B1.Tcond - 353.839822) < 1e-4, "Ctype = \"Partial\" did not give the partial condenser");
  end ShortcutOldTextOption;

  model ShortcutMisspeltTextOption "Deprecated text option with a typo (\"Parital\"): the shortcut column's assertion must reject it"
    extends ShortcutChecks.Partial(B1(Ctype = "Parital"));
  end ShortcutMisspeltTextOption;
end CondenserChecks;
