package CSTRChecks "Checks for the CSTR model"
  model WithNRTL "CSTRBase combined with NRTL instead of Raoult's law (CSTR example 2 at 330 K, liquid-phase reaction): it must build, give activity coefficients other than 1 and conserve mass"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    model Reactor "CSTR with NRTL"
      extends Simulator.UnitOperations.CSTRBase;
      extends Simulator.Files.ThermodynamicPackages.NRTL;
    end Reactor;
    parameter data.Aceticacid aca;
    parameter data.Methanol meth;
    parameter data.Methylacetate mea;
    parameter data.Water wat;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};
    parameter Integer Nc = 4;
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Reactor B1(Af_r = {0.2}, BC_r = {1}, C = C, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Tdef = 330, V = 1);
  equation
    connect(B1.Out, S2.In);
    connect(S1.Out, B1.In);
    S1.T = 330;
    S1.P = 101325;
    S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
    S1.F_p[1] = 100;
//The database molecular weights balance this reaction to about 1 part in 1e6 (92.0939 vs 92.0938 g/mol)
    assert(abs(S2.Fm_p[1] - S1.Fm_p[1]) < 1e-5 * S1.Fm_p[1], "Mass is not conserved in the reactor");
    assert(max(abs(B1.gma_c .- 1)) > 1e-3, "Activity coefficients are all 1: the NRTL package is not used");
  end WithNRTL;
  model EOBase "Ethylene oxide + water -> ethylene glycol (CSTR example 1): feed and reactor, thermal mode and phase set by the models that extend it"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide e;
    parameter data.Water w;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {e, w, eg};
    parameter Real Tf = 320 "Feed temperature";
    parameter Real zEO = 0.4 "Ethylene oxide mole fraction in the feed";
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    replaceable Simulator.UnitOperations.CSTR B1(C = C, Nc = Nc, Pdel = 0, Tdef = 350, V = 1);
    //Residuals checked by the models that extend this one, from the streams rather than the reactor's own variables
    Real dH "Energy balance residual over the inlet flow x inlet enthalpy";
    Real dX "Conversion from the stream flows minus the reactor's conversion";
    Real Fmin "Smallest outlet component flow over the feed flow";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = Tf;
    S1.P = 101325;
    S1.x_pc[1, :] = {zEO, 1 - zEO, 0};
    S1.F_p[1] = 100;
    dH = (S1.F_p[1] * S1.H_p[1] + B1.Q - S2.F_p[1] * S2.H_p[1] - B1.Hr_r[1] * (S1.F_pc[1, 1] - S2.F_pc[1, 1])) / (S1.F_p[1] * abs(S1.H_p[1]));
    dX = (S1.F_pc[1, 1] - S2.F_pc[1, 1]) / S1.F_pc[1, 1] - B1.X;
    Fmin = min(S2.F_pc[1, :]) / S1.F_p[1];
  end EOBase;

  model AdiabaticMixture "CSTR example 1 run adiabatically: the same steady state from two different guesses, with energy and mass balances closed"
    extends Modelica.Icons.Example;
    extends EOBase(redeclare Simulator.UnitOperations.CSTR B1(OperatingMode = Simulator.Types.ReactorMode.Adiabatic));
    //Second reactor on an identical feed, started from a low conversion and a hot temperature
    Simulator.Examples.CSTR.MS S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.UnitOperations.CSTR B2(C = C, Nc = Nc, Pdel = 0, Tdef = 350, V = 1, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, Xguess = 0.05, Tguess = 400);
  equation
    connect(S3.Out, B2.In);
    connect(B2.Out, S4.In);
    S3.T = Tf;
    S3.P = 101325;
    S3.x_pc[1, :] = {zEO, 1 - zEO, 0};
    S3.F_p[1] = 100;
    assert(abs(dH) < 1e-8, "Energy balance not closed: " + String(dH));
    assert(abs(dX) < 1e-8, "Conversion inconsistent with the outlet flows");
    assert(Fmin >= 0, "Negative outlet flow");
    assert(abs(B1.X - B2.X) < 1e-6 and abs(B1.Tout - B2.Tout) < 1e-4, "Different steady states from different guesses: " + String(B1.X) + " and " + String(B2.X));
    assert(B1.xvap > 0.3 and B1.xvap < 0.7, "The outlet should be two-phase");
  end AdiabaticMixture;

  model AdiabaticLiquid "Adiabatic CSTR with the reaction in the liquid phase only, a dilute ethylene oxide feed at 300 K: the outlet boils"
    extends Modelica.Icons.Example;
    extends EOBase(Tf = 300, zEO = 0.1, redeclare Simulator.UnitOperations.CSTR B1(OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Liquid));
  equation
    assert(abs(dH) < 1e-8, "Energy balance not closed: " + String(dH));
    assert(abs(dX) < 1e-8, "Conversion inconsistent with the outlet flows");
    assert(Fmin >= 0, "Negative outlet flow");
    //Liquid-phase rate from the outlet liquid: k x_EO,liq rho_liq over the liquid share of the volume
    assert(abs(S1.F_pc[1, 1] * B1.X - 0.5 * S2.x_pc[2, 1] * B1.rholiq * B1.V * B1.Fvout_p[2] / B1.Fvout_p[1]) < 1e-8 * S1.F_pc[1, 1], "Liquid-phase rate inconsistent with the outlet");
    assert(B1.xvap > 1e-3 and B1.xvap < 0.5, "The outlet should be partly vapour");
  end AdiabaticLiquid;

  model LowSteadyState "CSTR example 1 at 350 K has three steady states (conversion 0.424 two-phase, 0.667, and 0.995 liquid, the one the example finds from the default Xguess = 0.9); a low Xguess gives the low one"
    extends Simulator.Examples.CSTR.CSTRSimulation_Ex1(B1(Xguess = 0.05));
    //Mixture-basis rate k F_EO / Fv from the outlet, times the volume, over the ethylene oxide fed: equals the conversion
    Real Xrate = 0.5 * S2.F_pc[1, 1] / B1.Fvout_p[1] * B1.V / S1.F_pc[1, 1];
    Real dX = (S1.F_pc[1, 1] - S2.F_pc[1, 1]) / S1.F_pc[1, 1] - B1.X "Conversion from the stream flows minus the reactor's";
  equation
    assert(abs(dX) < 1e-8, "Conversion inconsistent with the outlet flows");
    assert(abs(Xrate - B1.X) < 1e-8, "The steady state does not satisfy the mole balance");
    assert(B1.X > 0.4 and B1.X < 0.45 and B1.xvap > 0.2, "Expected the low, two-phase steady state: X = " + String(B1.X));
  end LowSteadyState;

  model TrainInArray "Three adiabatic CSTRs in series, declared as an array, against the same three as single reactors: OpenModelica 1.27 can read array slices passed to functions wrongly in arrays of components"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide e;
    parameter data.Water w;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {e, w, eg};
    Simulator.Examples.CSTR.MS S[4](each C = C, each Nc = Nc);
    Simulator.UnitOperations.CSTR R[3](each C = C, each Nc = Nc, each Pdel = 0, each Tdef = 350, each V = 1, each OperatingMode = Simulator.Types.ReactorMode.Adiabatic);
    Simulator.Examples.CSTR.MS T1(C = C, Nc = Nc), T2(C = C, Nc = Nc), T3(C = C, Nc = Nc), T4(C = C, Nc = Nc);
    Simulator.UnitOperations.CSTR B1(C = C, Nc = Nc, Pdel = 0, Tdef = 350, V = 1, OperatingMode = Simulator.Types.ReactorMode.Adiabatic);
    Simulator.UnitOperations.CSTR B2(C = C, Nc = Nc, Pdel = 0, Tdef = 350, V = 1, OperatingMode = Simulator.Types.ReactorMode.Adiabatic);
    Simulator.UnitOperations.CSTR B3(C = C, Nc = Nc, Pdel = 0, Tdef = 350, V = 1, OperatingMode = Simulator.Types.ReactorMode.Adiabatic);
  equation
    for k in 1:3 loop
      connect(S[k].Out, R[k].In);
      connect(R[k].Out, S[k + 1].In);
    end for;
    connect(T1.Out, B1.In);
    connect(B1.Out, T2.In);
    connect(T2.Out, B2.In);
    connect(B2.Out, T3.In);
    connect(T3.Out, B3.In);
    connect(B3.Out, T4.In);
    S[1].T = 320;
    S[1].P = 101325;
    S[1].F_p[1] = 100;
    S[1].x_pc[1, :] = {0.4, 0.6, 0};
    T1.T = 320;
    T1.P = 101325;
    T1.F_p[1] = 100;
    T1.x_pc[1, :] = {0.4, 0.6, 0};
    assert(max(abs({R[1].X - B1.X, R[2].X - B2.X, R[3].X - B3.X})) < 1e-8, "Conversions differ between the array and the single reactors");
    assert(max(abs({R[1].Tout - B1.Tout, R[2].Tout - B2.Tout, R[3].Tout - B3.Tout})) < 1e-5, "Outlet temperatures differ between the array and the single reactors");
    assert(max(abs({R[1].xvap - B1.xvap, R[2].xvap - B2.xvap, R[3].xvap - B3.xvap})) < 1e-8, "Vapour fractions differ between the array and the single reactors");
  end TrainInArray;

  model NoPhysicalSteadyState "Large adiabatic CSTR with water limiting but a rate of order 0 in water: no steady state with non-negative flows, so the reactor must stop with a message"
    extends Modelica.Icons.Example;
    extends EOBase(zEO = 0.7, redeclare Simulator.UnitOperations.CSTR B1(OperatingMode = Simulator.Types.ReactorMode.Adiabatic, V = 10));
  end NoPhysicalSteadyState;

  model AdiabaticNRTL "CSTRBase with NRTL (example 2 system, liquid-phase reaction) run adiabatically: activity coefficients depend on the liquid composition, which the phase split must follow"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    model Reactor "CSTR with NRTL"
      extends Simulator.UnitOperations.CSTRBase;
      extends Simulator.Files.ThermodynamicPackages.NRTL;
    end Reactor;
    model MSN "Material stream with NRTL"
      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.NRTL;
    end MSN;
    parameter data.Aceticacid aca;
    parameter data.Methanol meth;
    parameter data.Methylacetate mea;
    parameter data.Water wat;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};
    parameter Integer Nc = 4;
    MSN S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Reactor B1(Af_r = {0.2}, BC_r = {1}, C = C, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Tdef = 330, V = 0.01, Tguess = 340);
    Real dH "Energy balance residual from the streams";
  equation
    connect(B1.Out, S2.In);
    connect(S1.Out, B1.In);
    S1.T = 330;
    S1.P = 101325;
    S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
    S1.F_p[1] = 100;
    dH = (S1.F_p[1] * S1.H_p[1] - S2.F_p[1] * S2.H_p[1] - B1.Hr_r[1] * (S1.F_pc[1, 1] - S2.F_pc[1, 1])) / (S1.F_p[1] * abs(S1.H_p[1]));
    assert(abs(dH) < 1e-8, "Energy balance not closed: " + String(dH));
    assert(min(S2.F_pc[1, :]) >= 0 and B1.X > 1e-3, "No reaction or negative flows");
    assert(max(abs(B1.gma_c .- 1)) > 1e-3, "Activity coefficients are all 1: the NRTL package is not used");
  end AdiabaticNRTL;
end CSTRChecks;
