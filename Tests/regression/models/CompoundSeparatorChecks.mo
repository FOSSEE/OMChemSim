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

  partial model Percent "The feed of the example, with the separation given in percent of the inlet flows"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {benz, tol};
    parameter Integer SepStrm = 1;
    Simulator.Examples.CompoundSeparator.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 298.15, P_feed = 101325, F_feed = 100, z_feed = {0.5, 0.5});
    Simulator.Examples.CompoundSeparator.MS S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    Simulator.UnitOperations.CompoundSeparator B1(Nc = Nc, C = C, SepStrm = SepStrm, SepSpec_c = {Simulator.Types.SeparationSpec.InletMolarPercent, Simulator.Types.SeparationSpec.InletMassPercent});
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out1, S2.In);
    connect(B1.Out2, S3.In);
  end Percent;

  model PerfectSplit "All the benzene to Out2 and all the toluene to Out1: could not be compiled before"
    extends Percent(SepStrm = 2);
  equation
    B1.SepVal_c = {100, 0};
    assert(max(abs(S2.F_pc[1, :] - {0, 50})) < 1e-9 and max(abs(S3.F_pc[1, :] - {50, 0})) < 1e-9, "Wrong component flows");
  end PerfectSplit;

  model AllToOneOutlet "Everything to Out1: Out2 has no flow"
    extends Percent;
  equation
    B1.SepVal_c = {100, 100};
    assert(abs(S2.F_p[1] - 100) < 1e-9 and abs(S3.F_p[1]) < 1e-9, "Wrong flows");
  end AllToOneOutlet;

  model TooMuchPercent "Expected to stop: 120 % of the benzene in the inlet"
    extends Percent;
  equation
    B1.SepVal_c = {120, 50};
  end TooMuchPercent;
end CompoundSeparatorChecks;
