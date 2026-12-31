package ColumnInputChecks "Checks for the columns' input: specifications that must work, and mistakes that must be rejected with a message"
  model ThreeStages "Smallest distillation column: condenser, one tray and reboiler"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex1(B1(Nt = 3, InT_s = {2}));
  end ThreeStages;

  model FlowAndPurity "Distillate flow and bottoms purity given, the reflux ratio is calculated; the component balance must close"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {benz, tol};
    Simulator.Examples.Distillation.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 298.15, F_feed = 100, z_feed = {0.5, 0.5});
    Simulator.Examples.Distillation.MS S2(Nc = Nc, C = C);
    Simulator.Examples.Distillation.MS S3(Nc = Nc, C = C);
    Simulator.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 12, Ni = 1, InT_s = {7});
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    S2.F_p[1] = 50;
    S3.x_pc[1, 1] = 0.05;
    assert(abs(S2.x_pc[1, 1] - 0.95) < 1e-6, "Benzene balance not closed");
  end FlowAndPurity;

  model FeedStageTooHigh "Feed on stage 6 of a column with 4 stages: must be rejected"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex1(B1(InT_s = {6}));
  end FeedStageTooHigh;

  model TwoFeedsOneStage "Two feeds on the same stage: must be rejected"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex5(B1(InT_s = {3, 3}));
  end TwoFeedsOneStage;

  model TwoStages "Distillation column without a tray: must be rejected"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex1(B1(Nt = 2, InT_s = {2}));
  end TwoStages;

  model SideDraw "Side draw, which the column does not have: must be rejected"
    extends Simulator.Examples.Distillation.DistillationSimulation_Ex1(B1(Nout = 1));
  end SideDraw;

  model ShortcutKeysSwapped "Light and heavy key swapped: must be rejected"
    extends Simulator.Examples.ShortcutColumn.ShortcutSimulation(B1(HKey = 1, LKey = 2));
  end ShortcutKeysSwapped;

  model ShortcutImpossiblePurity "More of the light key in the bottoms than in the feed: must be rejected"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {benz, tol};
    Simulator.Examples.ShortcutColumn.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 370, F_feed = 100, z_feed = {0.5, 0.5});
    Simulator.Examples.ShortcutColumn.MS S2(Nc = Nc, C = C);
    Simulator.Examples.ShortcutColumn.MS S3(Nc = Nc, C = C);
    Simulator.Examples.ShortcutColumn.Shortcut B1(Nc = Nc, C = C, HKey = 2, LKey = 1);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out1, S2.In);
    connect(B1.Out2, S3.In);
    B1.Pcond = 101325;
    B1.Preb = 101325;
    B1.x_pc[2, B1.LKey] = 0.6;
    B1.x_pc[3, B1.HKey] = 0.01;
    B1.RR = 2;
  end ShortcutImpossiblePurity;

  model AbsorberFeedsSwapped "Gas at the top and solvent at the bottom: must be rejected"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Acetone acet;
    parameter data.Air air;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {acet, air, wat};
    Simulator.Examples.Absorption.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 325, F_feed = 30, z_feed = {0, 0, 1});
    Simulator.Examples.Absorption.MS S2(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 335, F_feed = 30, z_feed = {0.5, 0.5, 0});
    Simulator.Examples.Absorption.MS S3(Nc = Nc, C = C);
    Simulator.Examples.Absorption.MS S4(Nc = Nc, C = C);
    Simulator.Examples.Absorption.AbsColumn B1(Nc = Nc, C = C, Nt = 10);
  equation
    connect(S1.Out, B1.In_Bot);
    connect(S2.Out, B1.In_Top);
    connect(B1.Out_Top, S3.In);
    connect(B1.Out_Bot, S4.In);
  end AbsorberFeedsSwapped;

  model AbsorberOneStage "Absorption column with a single stage: must be rejected"
    extends Simulator.Examples.Absorption.AbsorptionSimulation(B1(Nt = 1));
  end AbsorberOneStage;
end ColumnInputChecks;
