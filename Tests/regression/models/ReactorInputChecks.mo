package ReactorInputChecks "Checks for the reactors' input: several equilibrium reactions, feeds without reactants, defaults, and mistakes that must be rejected"
  model TwoEquilibriumReactions "Methanol synthesis and water-gas shift together, adiabatic: both equilibrium constants and the energy balance over both reactions must hold"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Hydrogen hyd;
    parameter data.Carbonmonoxide com;
    parameter data.Methanol meth;
    parameter data.Water wat;
    parameter data.Carbondioxide co2;
    parameter Integer Nc = 5;
    parameter data.GeneralProperties C[Nc] = {hyd, com, meth, wat, co2};
    Simulator.Examples.EquilibriumReactor.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 500, F_feed = 100, z_feed = {0.4, 0.2, 0, 0.4, 0});
    Simulator.Examples.EquilibriumReactor.MS S2(Nc = Nc, C = C);
    Simulator.UnitOperations.EquilibriumReactor B1(Nc = Nc, C = C, Nr = 2, Coef_cr = {{-2, 1}, {-1, -1}, {1, 0}, {0, -1}, {0, 1}}, Kg = {0.5, 2}, OperatingMode = Simulator.Types.ReactorMode.Adiabatic);
    Real Hin "Inlet enthalpy flow with the elements as reference, W";
    Real Hout "Outlet enthalpy flow with the elements as reference, W";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    Hin = S1.F_p[1] * (S1.H_p[1] + sum(S1.x_pc[1, i] * C[i].IGHF * 1e-3 for i in 1:Nc));
    Hout = S2.F_p[1] * (S2.H_p[1] + sum(S2.x_pc[1, i] * C[i].IGHF * 1e-3 for i in 1:Nc));
    assert(abs(S2.x_pc[1, 3] / (S2.x_pc[1, 1] ^ 2 * S2.x_pc[1, 2]) - 0.5) < 1e-5, "First equilibrium constant not met");
    assert(abs(S2.x_pc[1, 5] * S2.x_pc[1, 1] / (S2.x_pc[1, 2] * S2.x_pc[1, 4]) - 2) < 1e-5, "Second equilibrium constant not met");
    assert(abs(Hout - Hin) < 1e-6 * abs(Hin), "Energy balance not closed: " + String(Hin) + " W in, " + String(Hout) + " W out");
  end TwoEquilibriumReactions;

  model EquilibriumProductFeed "Pure methanol as feed, same elements as 100 mol/s of a stoichiometric feed: the reaction must run backwards to the same outlet as from the reactants"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Hydrogen hyd;
    parameter data.Carbonmonoxide com;
    parameter data.Methanol meth;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {hyd, com, meth};
    Simulator.Examples.EquilibriumReactor.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 366.5, F_feed = 100 / 3, z_feed = {0, 0, 1});
    Simulator.Examples.EquilibriumReactor.MS S2(Nc = Nc, C = C);
    Simulator.UnitOperations.EquilibriumReactor B1(Nc = Nc, C = C, Nr = 1, Coef_cr = {{-2}, {-1}, {1}}, Kg = {0.5});
    Simulator.Examples.EquilibriumReactor.MS S3(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 366.5, F_feed = 100, z_feed = {2 / 3, 1 / 3, 0});
    Simulator.Examples.EquilibriumReactor.MS S4(Nc = Nc, C = C);
    Simulator.UnitOperations.EquilibriumReactor B2(Nc = Nc, C = C, Nr = 1, Coef_cr = {{-2}, {-1}, {1}}, Kg = {0.5});
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(S3.Out, B2.In);
    connect(B2.Out, S4.In);
    assert(abs(S2.F_p[1] - S4.F_p[1]) < 1e-4, "Outlet flow from the product (" + String(S2.F_p[1]) + ") and from the reactants (" + String(S4.F_p[1]) + ") differ");
    assert(max(abs(S2.x_pc[1, :] - S4.x_pc[1, :])) < 1e-6, "Outlet compositions from the product and from the reactants differ");
  end EquilibriumProductFeed;

  model CSTRDefaults "Isothermal CSTR without Tdef and Pdel: outlet at the temperature and pressure of the feed"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide e;
    parameter data.Water w;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {e, w, eg};
    Simulator.Examples.CSTR.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 320, F_feed = 100, z_feed = {0.4, 0.6, 0});
    Simulator.Examples.CSTR.MS S2(Nc = Nc, C = C);
    Simulator.UnitOperations.CSTR B1(Nc = Nc, C = C, V = 1);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    assert(abs(S2.T - 320) < 1e-9 and abs(S2.P - 101325) < 1e-6, "Outlet not at the temperature and pressure of the feed");
  end CSTRDefaults;

  model ConversionInPercent "Conversion of 30 instead of 0.3: must be rejected"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(X_r = {30}));
  end ConversionInPercent;

  model ConversionTooHigh "90 % conversion of ethanol, of which only 2/3 can react with the acetic acid in the feed: must be rejected"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(BC_r = {4}, X_r = {0.9}));
  end ConversionTooHigh;

  model ConversionBaseIsProduct "Ethyl acetate, a product, as base component: ran without any reaction before; must now be rejected"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(BC_r = {1}));
  end ConversionBaseIsProduct;

  model Unbalanced "Two moles of ethanol instead of one: the stoichiometry check must notice (the reactor warns and continues)"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(Coef_cr = {{1}, {1}, {-1}, {-2}}));
  equation
    assert(B1.Schk_r[1] < 0.5, "The unbalanced reaction was not noticed");
  end Unbalanced;

  model PFRFullConversion "PFR with 100 % conversion in a first-order reaction, which needs an infinite volume: must be rejected"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide e;
    parameter data.Water w;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {e, w, eg};
    Simulator.Examples.PFR.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 100000, T_feed = 300, F_feed = 100, z_feed = {0.2, 0.8, 0});
    Simulator.Examples.PFR.MS S2(Nc = Nc, C = C);
    Simulator.UnitOperations.PFR.PFR B1(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    B1.X_r[1] = 1;
  end PFRFullConversion;
end ReactorInputChecks;
