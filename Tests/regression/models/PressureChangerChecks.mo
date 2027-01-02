package PressureChangerChecks "Pump, compressor and expander with the outlet given in the dialog (Spec)"
  import Given = OMChemSim.Types.PressureChangerSpec;

  partial model Liquid "Liquid benzene and toluene"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene ben;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {ben, tol};
    model MS = OMChemSim.Examples.Pump.MS;
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 100, z_feed = {0.5, 0.5});
  end Liquid;

  partial model Vapour "Benzene and toluene vapour"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene ben;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {ben, tol};
    model MS = OMChemSim.Examples.Expander.MS;
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 400, P_feed = 131325, F_feed = 100, z_feed = {0.5, 0.5});
  end Vapour;

  partial model Gas "Natural gas, Peng-Robinson / Lee-Kesler"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, prop};
    model MS = OMChemSim.Examples.Compressor.MSPRLK;
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 1000000, F_feed = 100, z_feed = {0.85, 0.1, 0.05});
  end Gas;

  model PumpSpecs "The same pump given by an equation, by the outlet pressure, the pressure increase and the power"
    extends Liquid;
    extends Modelica.Icons.Example;
    OMChemSim.UnitOperations.CentrifugalPump E(Nc = Nc, C = C, Eff = 0.75), P(Nc = Nc, C = C, Eff = 0.75, Spec = Given.OutletPressure, Pout_spec = 1000000), D(Nc = Nc, C = C, Eff = 0.75, Spec = Given.PressureChange, Pdel_spec = 898675), W(Nc = Nc, C = C, Eff = 0.75, Spec = Given.Power, Q_spec = 11771.021779115108);
    MS SE(Nc = Nc, C = C), SP(Nc = Nc, C = C), SD(Nc = Nc, C = C), SW(Nc = Nc, C = C);
  equation
    connect(S1.Out, E.In);
    connect(S1.Out, P.In);
    connect(S1.Out, D.In);
    connect(S1.Out, W.In);
    connect(E.Out, SE.In);
    connect(P.Out, SP.In);
    connect(D.Out, SD.In);
    connect(W.Out, SW.In);
    E.Pout = 1000000;
    assert(max(abs({P.Pout, D.Pout, W.Pout} / E.Pout .- 1)) < 1e-6, "Outlet pressures: " + String(P.Pout) + ", " + String(D.Pout) + ", " + String(W.Pout) + " Pa, expected " + String(E.Pout));
    assert(max(abs({P.Q, D.Q, W.Q} / E.Q .- 1)) < 1e-6 and max(abs({P.Tout, D.Tout, W.Tout} .- E.Tout)) < 1e-4, "The powers or outlet temperatures differ");
    assert(E.Q * (1) > 0, "Wrong sign of the power");
  end PumpSpecs;

  model CompressorSpecs "The same compressor given by an equation, by the outlet pressure, the pressure increase and the power"
    extends Gas;
    extends Modelica.Icons.Example;
    OMChemSim.Examples.Compressor.AdiabCompPRLK E(Nc = Nc, C = C, Eff = 0.75), P(Nc = Nc, C = C, Eff = 0.75, Spec = Given.OutletPressure, Pout_spec = 3000000), D(Nc = Nc, C = C, Eff = 0.75, Spec = Given.PressureChange, Pdel_spec = 2000000), W(Nc = Nc, C = C, Eff = 0.75, Spec = Given.Power, Q_spec = 399819.5079485158);
    MS SE(Nc = Nc, C = C), SP(Nc = Nc, C = C), SD(Nc = Nc, C = C), SW(Nc = Nc, C = C);
  equation
    connect(S1.Out, E.In);
    connect(S1.Out, P.In);
    connect(S1.Out, D.In);
    connect(S1.Out, W.In);
    connect(E.Out, SE.In);
    connect(P.Out, SP.In);
    connect(D.Out, SD.In);
    connect(W.Out, SW.In);
    E.Pout = 3000000;
    assert(max(abs({P.Pout, D.Pout, W.Pout} / E.Pout .- 1)) < 1e-6, "Outlet pressures: " + String(P.Pout) + ", " + String(D.Pout) + ", " + String(W.Pout) + " Pa, expected " + String(E.Pout));
    assert(max(abs({P.Q, D.Q, W.Q} / E.Q .- 1)) < 1e-6 and max(abs({P.Tout, D.Tout, W.Tout} .- E.Tout)) < 1e-4, "The powers or outlet temperatures differ");
    assert(E.Q * (1) > 0, "Wrong sign of the power");
  end CompressorSpecs;

  model ExpanderSpecs "The same expander given by an equation, by the outlet pressure, the pressure drop and the generated power"
    extends Vapour;
    extends Modelica.Icons.Example;
    OMChemSim.Examples.Expander.AdiabExp E(Nc = Nc, C = C, Eff = 0.75), P(Nc = Nc, C = C, Eff = 0.75, Spec = Given.OutletPressure, Pout_spec = 101325), D(Nc = Nc, C = C, Eff = 0.75, Spec = Given.PressureChange, Pdel_spec = 30000), W(Nc = Nc, C = C, Eff = 0.75, Spec = Given.Power, Q_spec = 64137.88482489067);
    MS SE(Nc = Nc, C = C), SP(Nc = Nc, C = C), SD(Nc = Nc, C = C), SW(Nc = Nc, C = C);
  equation
    connect(S1.Out, E.In);
    connect(S1.Out, P.In);
    connect(S1.Out, D.In);
    connect(S1.Out, W.In);
    connect(E.Out, SE.In);
    connect(P.Out, SP.In);
    connect(D.Out, SD.In);
    connect(W.Out, SW.In);
    E.Pout = 101325;
    assert(max(abs({P.Pout, D.Pout, W.Pout} / E.Pout .- 1)) < 1e-6, "Outlet pressures: " + String(P.Pout) + ", " + String(D.Pout) + ", " + String(W.Pout) + " Pa, expected " + String(E.Pout));
    assert(max(abs({P.Q, D.Q, W.Q} / E.Q .- 1)) < 1e-6 and max(abs({P.Tout, D.Tout, W.Tout} .- E.Tout)) < 1e-4, "The powers or outlet temperatures differ");
    assert(E.Q * (-1) > 0, "Wrong sign of the power");
  end ExpanderSpecs;

  model NoPressure "Expected to stop: the outlet pressure was not entered"
    extends Vapour;
    OMChemSim.Examples.Compressor.AdiabComp B1(Nc = Nc, C = C, Eff = 0.75, Spec = Given.OutletPressure);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end NoPressure;

  model NegativePower "Expected to stop: the generated power is entered as a positive number"
    extends Vapour;
    OMChemSim.Examples.Expander.AdiabExp B1(Nc = Nc, C = C, Eff = 0.75, Spec = Given.Power, Q_spec = -50000);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end NegativePower;
end PressureChangerChecks;
