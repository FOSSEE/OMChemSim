package UNIQUACUnitChecks "UNIQUAC in units with a heat duty Q, which had the same name as a parameter of the package"
  model MS
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC;
  end MS;

  model Condenser
    extends Simulator.UnitOperations.DistillationColumn.Cond;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC;
  end Condenser;

  model Tray
    extends Simulator.UnitOperations.DistillationColumn.DistTray;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC;
  end Tray;

  model Reboiler
    extends Simulator.UnitOperations.DistillationColumn.Reb;
    extends Simulator.Files.ThermodynamicPackages.UNIQUAC;
  end Reboiler;

  model DistColumn
    extends Simulator.UnitOperations.DistillationColumn.DistCol(
      redeclare Condenser condenser(Nc = Nc, C = C),
      redeclare Reboiler reboiler(Nc = Nc, C = C),
      redeclare Tray tray[Nt - 2](each Nc = Nc, each C = C));
  end DistColumn;

  model Column "Methanol/water column as in Examples.Distillation.MethanolWater_Wilson: the products must be close to those with Wilson"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {meth, wat};
    MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 330, F_feed = 100, z_feed = {0.5, 0.5});
    MS S2(Nc = Nc, C = C);
    MS S3(Nc = Nc, C = C);
    DistColumn B1(Nc = Nc, C = C, Nt = 12, Ni = 1, InT_s = {7});
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 1.5;
    S3.F_p[1] = 50;
    assert(abs(S2.x_pc[1, 1] - 0.98) < 0.01 and abs(S2.T - 338.0) < 0.5 and abs(S3.T - 369.5) < 1.5, "Products differ from those with Wilson: " + String(S2.x_pc[1, 1]) + ", " + String(S2.T) + " K, " + String(S3.T) + " K");
  end Column;
end UNIQUACUnitChecks;
