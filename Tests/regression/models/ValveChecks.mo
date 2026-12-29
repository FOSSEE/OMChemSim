package ValveChecks "Valve with the outlet given in the dialog (Spec)"
  import Given = Simulator.Types.ValveSpec;

  partial model Feed "Liquid methanol, ethanol and water at 365 K and 2 atm"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    model MS = Simulator.Examples.Valve.MS;
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 365, P_feed = 202650, F_feed = 100, z_feed = {0.33, 0.33, 0.34});
  end Feed;

  model ThreeSpecs "The same valve given by an equation, by the outlet pressure and by the pressure drop"
    extends Feed;
    extends Modelica.Icons.Example;
    Simulator.UnitOperations.Valve E(C = C, Nc = Nc), P(C = C, Nc = Nc, Spec = Given.OutletPressure, Pout_spec = 120000), D(C = C, Nc = Nc, Spec = Given.PressureDrop, Pdel_spec = 82650);
    MS SE(Nc = Nc, C = C), SP(Nc = Nc, C = C), SD(Nc = Nc, C = C);
  equation
    connect(S1.Out, E.In);
    connect(S1.Out, P.In);
    connect(S1.Out, D.In);
    connect(E.Out, SE.In);
    connect(P.Out, SP.In);
    connect(D.Out, SD.In);
    E.Pout = 120000;
    assert(max(abs({P.Pout, D.Pout} .- E.Pout)) < 1e-3 and max(abs({P.Tout, D.Tout} .- E.Tout)) < 1e-6 and max(abs({P.xvapout, D.xvapout} .- E.xvapout)) < 1e-7, "The three outlets differ");
  end ThreeSpecs;

  model NoPressure "Expected to stop: the outlet pressure was not entered"
    extends Feed;
    Simulator.UnitOperations.Valve B1(C = C, Nc = Nc, Spec = Given.OutletPressure);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end NoPressure;

  model DropTooLarge "Expected to stop: pressure drop larger than the inlet pressure"
    extends Feed;
    Simulator.UnitOperations.Valve B1(C = C, Nc = Nc, Spec = Given.PressureDrop, Pdel_spec = 300000);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end DropTooLarge;
end ValveChecks;
