package SplitterChecks "Checks for the splitter's specification option and its total balance"
  model OldTextOption "The Splitter example set with the deprecated text option CalcType = \"Molar_Flow\" instead of SplitCalc: the outlet molar flows must equal the specification values"
    extends Simulator.Examples.Splitter.SplitterSimulation(B1(SplitCalc = Simulator.Types.SplitSpec.SplitRatio, CalcType = "Molar_Flow"));
  equation
    assert(max(abs(B1.Fout_c - B1.SpecVal_s)) < 1e-9, "CalcType = \"Molar_Flow\" did not set the outlet molar flows");
  end OldTextOption;

  model MisspeltTextOption "The deprecated text option with a typo (\"Molar_flow\"): the Splitter's assertion must reject it (OpenModelica does so while translating the model) instead of leaving the model an equation short"
    extends Simulator.Examples.Splitter.SplitterSimulation(B1(CalcType = "Molar_flow"));
  end MisspeltTextOption;

  partial model Base "Feed of 100 mol/s, to be split by the extending model"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {benz, tol};
    parameter Integer No = 2;
    parameter Simulator.Types.SplitSpec SplitCalc = Simulator.Types.SplitSpec.SplitRatio;
    Simulator.Examples.Splitter.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 100, z_feed = {0.5, 0.5});
    Simulator.UnitOperations.Splitter B1(Nc = Nc, C = C, No = No, SplitCalc = SplitCalc);
    Simulator.Examples.Splitter.MS Sout[No](each Nc = Nc, each C = C);
  equation
    connect(S1.Out, B1.In);
    for i in 1:No loop
      connect(B1.Out[i], Sout[i].In);
    end for;
  end Base;

  model WrongMolarFlows "Molar flows of 20 and 90 mol/s for a feed of 100 mol/s: must be rejected"
    extends Base(SplitCalc = Simulator.Types.SplitSpec.MolarFlow);
  equation
    B1.SpecVal_s = {20, 90};
  end WrongMolarFlows;

  model WrongRatios "Split ratios that add up to 0.6: must be rejected"
    extends Base;
  equation
    B1.SpecVal_s = {0.3, 0.3};
  end WrongRatios;

  model NegativeFlow "Split ratios of 1.2 and -0.2, which add up to 1: must be rejected"
    extends Base;
  equation
    B1.SpecVal_s = {1.2, -0.2};
  end NegativeFlow;

  model RoundedRatios "Three outlets with a split ratio of 0.3333 each: accepted"
    extends Base(No = 3);
  equation
    B1.SpecVal_s = {0.3333, 0.3333, 0.3333};
  end RoundedRatios;

  model MassFlowLastFromBalance "Mass flow of the first outlet given, the second one from the total balance"
    extends Base(SplitCalc = Simulator.Types.SplitSpec.MassFlow);
  equation
    B1.SpecVal_s[1] = 1702.5;
    sum(B1.Fout_c) = B1.Fin;
    assert(abs(Sout[1].Fm_p[1] + Sout[2].Fm_p[1] - S1.Fm_p[1]) < 1e-6 * S1.Fm_p[1], "The total mass is not conserved");
  end MassFlowLastFromBalance;
end SplitterChecks;
