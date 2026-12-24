package ColumnChecks "Distillation columns with equation-of-state packages; the K-values, product temperatures and duties of the references were checked in Python"
  model MSSRK extends Simulator.Streams.MaterialStream; extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong; end MSSRK;
  model CondSRK extends Simulator.UnitOperations.DistillationColumn.Cond; extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong; end CondSRK;
  model TraySRK extends Simulator.UnitOperations.DistillationColumn.DistTray; extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong; end TraySRK;
  model RebSRK extends Simulator.UnitOperations.DistillationColumn.Reb; extends Simulator.Files.ThermodynamicPackages.SoaveRedlichKwong; end RebSRK;
  model ColumnSRK
    extends Simulator.UnitOperations.DistillationColumn.DistCol(redeclare CondSRK condenser(Nc = Nc, C = C), redeclare RebSRK reboiler(Nc = Nc, C = C), redeclare TraySRK tray[Nt - 2](each Nc = Nc, each C = C));
  end ColumnSRK;

  model MSLKP extends Simulator.Streams.MaterialStream; extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker; end MSLKP;
  model CondLKP extends Simulator.UnitOperations.DistillationColumn.Cond; extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker; end CondLKP;
  model TrayLKP extends Simulator.UnitOperations.DistillationColumn.DistTray; extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker; end TrayLKP;
  model RebLKP extends Simulator.UnitOperations.DistillationColumn.Reb; extends Simulator.Files.ThermodynamicPackages.LeeKeslerPlocker; end RebLKP;
  model ColumnLKP
    extends Simulator.UnitOperations.DistillationColumn.DistCol(redeclare CondLKP condenser(Nc = Nc, C = C), redeclare RebLKP reboiler(Nc = Nc, C = C), redeclare TrayLKP tray[Nt - 2](each Nc = Nc, each C = C));
  end ColumnLKP;

  partial model Specifications "Propane/n-butane at 15 bar"
    import data = Simulator.Files.ChemsepDatabase;
    parameter Integer Nc = 2;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter data.GeneralProperties C[Nc] = {prop, but};
    parameter Real Pcol(unit = "Pa") = 1500000;
    Simulator.Streams.EnergyStream E1, E2;
  end Specifications;

  model PartialPR "Peng-Robinson, partial condenser"
    extends Specifications;
    Simulator.Examples.Distillation.MSPR S1(Nc = Nc, C = C, Pg = Pcol), S2(Nc = Nc, C = C, Pg = Pcol), S3(Nc = Nc, C = C, Pg = Pcol);
    Simulator.Examples.Distillation.DistColumnPR B1(Nc = Nc, C = C, Ni = 1, Nt = 10, InT_s = {5}, CondType = Simulator.Types.CondenserType.Partial, Pg = Pcol);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Cduty, E1.In);
    connect(B1.Rduty, E2.In);
    S1.P = Pcol;
    S1.T = 320;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 50;
  end PartialPR;

  model TotalSRK "SRK, total condenser, 12 stages (10 trays)"
    extends Specifications;
    MSSRK S1(Nc = Nc, C = C, Pg = Pcol), S2(Nc = Nc, C = C, Pg = Pcol), S3(Nc = Nc, C = C, Pg = Pcol);
    ColumnSRK B1(Nc = Nc, C = C, Ni = 1, Nt = 12, InT_s = {6}, Pg = Pcol);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Cduty, E1.In);
    connect(B1.Rduty, E2.In);
    S1.P = Pcol;
    S1.T = 320;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 50;
  end TotalSRK;

  model TotalLKP "Lee-Kesler-Plocker, total condenser"
    extends Specifications;
    MSLKP S1(Nc = Nc, C = C, Pg = Pcol), S2(Nc = Nc, C = C, Pg = Pcol), S3(Nc = Nc, C = C, Pg = Pcol);
    ColumnLKP B1(Nc = Nc, C = C, Ni = 1, Nt = 4, InT_s = {3}, Pg = Pcol);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Cduty, E1.In);
    connect(B1.Rduty, E2.In);
    S1.P = Pcol;
    S1.T = 320;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 50;
  end TotalLKP;

  model MSR extends Simulator.Streams.MaterialStream; extends Simulator.Files.ThermodynamicPackages.RaoultsLaw; end MSR;
  model CondR extends Simulator.UnitOperations.DistillationColumn.Cond; extends Simulator.Files.ThermodynamicPackages.RaoultsLaw; end CondR;
  model TrayR extends Simulator.UnitOperations.DistillationColumn.DistTray; extends Simulator.Files.ThermodynamicPackages.RaoultsLaw; end TrayR;
  model RebR extends Simulator.UnitOperations.DistillationColumn.Reb; extends Simulator.Files.ThermodynamicPackages.RaoultsLaw; end RebR;
  model ColumnR
    extends Simulator.UnitOperations.DistillationColumn.DistCol(redeclare CondR condenser(Nc = Nc, C = C), redeclare RebR reboiler(Nc = Nc, C = C), redeclare TrayR tray[Nt - 2](each Nc = Nc, each C = C));
  end ColumnR;

  partial model Multicomponent "Ethane, propane, n-butane and n-pentane at 16 bar, reflux ratio 2; only the pressure guess is set, and only on the column"
    import data = Simulator.Files.ChemsepDatabase;
    parameter Integer Nc = 4;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter data.Npentane pent;
    parameter data.GeneralProperties C[Nc] = {eth, prop, but, pent};
    parameter Real Pcol(unit = "Pa") = 1600000;
    Simulator.Streams.EnergyStream E1, E2;
  end Multicomponent;

  model FourComponentsRaoult "Raoult, total condenser, 30 stages"
    extends Multicomponent;
    MSR S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    ColumnR B1(Nc = Nc, C = C, Ni = 1, Nt = 30, InT_s = {15}, Pg = Pcol);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Cduty, E1.In);
    connect(B1.Rduty, E2.In);
    S1.P = Pcol;
    S1.T = 330;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.1, 0.3, 0.4, 0.2};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 60;
  end FourComponentsRaoult;

  model FourComponentsTwoFeedsSRK "SRK, partial condenser, 12 stages, two feeds"
    extends Multicomponent;
    MSSRK S1(Nc = Nc, C = C), S4(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    ColumnSRK B1(Nc = Nc, C = C, Ni = 2, Nt = 12, InT_s = {5, 8}, CondType = Simulator.Types.CondenserType.Partial, Pg = Pcol);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(S4.Out, B1.In_s[2]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Cduty, E1.In);
    connect(B1.Rduty, E2.In);
    S1.P = Pcol;
    S1.T = 330;
    S1.F_p[1] = 60;
    S1.x_pc[1, :] = {0.15, 0.45, 0.3, 0.1};
    S4.P = Pcol;
    S4.T = 360;
    S4.F_p[1] = 40;
    S4.x_pc[1, :] = {0.02, 0.08, 0.5, 0.4};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 60;
  end FourComponentsTwoFeedsSRK;

  model FourComponentsLKP "Lee-Kesler-Plocker, total condenser, 6 stages"
    extends Multicomponent;
    MSLKP S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    ColumnLKP B1(Nc = Nc, C = C, Ni = 1, Nt = 6, InT_s = {3}, Pg = Pcol);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Cduty, E1.In);
    connect(B1.Rduty, E2.In);
    S1.P = Pcol;
    S1.T = 330;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.1, 0.3, 0.4, 0.2};
    B1.condenser.P = Pcol;
    B1.reboiler.P = Pcol;
    B1.RR = 2;
    S3.F_p[1] = 60;
  end FourComponentsLKP;

  model NoStartProfile "The two-component column started from the same estimate on all stages (UseStartProfile = false)"
    extends PartialPR(B1(UseStartProfile = false));
  end NoStartProfile;
end ColumnChecks;
