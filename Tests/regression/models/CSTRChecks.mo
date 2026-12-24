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

  model ReversibleExact "n-butane <=> isobutane in nitrogen, vapour at 400 K and 1 bar, first order both ways, kf = 0.1 and kb = 0.05 1/s, 5 m3: F_A = (F_A0 + a kb (F_A0 + F_B0))/(1 + a (kf + kb)) with a = V/Q. B1 is fed n-butane; B2 is fed mostly isobutane, so its reaction runs backwards (negative conversion)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Nbutane nb;
    parameter data.Isobutane ib;
    parameter data.Nitrogen n2;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {nb, ib, n2};
    parameter Real kf = 0.1, kb = 0.05, F = 10, T = 400, P = 1e5, V = 5;
    parameter Real z1[Nc] = {0.5, 0, 0.5}, z2[Nc] = {0.1, 0.4, 0.5};
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc), S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.UnitOperations.CSTR B1(C = C, Nc = Nc, Pdel = 0, Tdef = T, V = V, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Coef_cr = {{-1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}}, RO_cr = {{0}, {1}, {0}}, Af_r = {kf}, Ab_r = {kb});
    Simulator.UnitOperations.CSTR B2(C = C, Nc = Nc, Pdel = 0, Tdef = T, V = V, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Coef_cr = {{-1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}}, RO_cr = {{0}, {1}, {0}}, Af_r = {kf}, Ab_r = {kb});
    Real FA1 "Exact n-butane flow from B1", FA2 "Exact n-butane flow from B2";
  protected
    final parameter Real a = V / (F * 8.314 * T / P);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(S3.Out, B2.In);
    connect(B2.Out, S4.In);
    S1.T = T;
    S1.P = P;
    S1.F_p[1] = F;
    S1.x_pc[1, :] = z1;
    S3.T = T;
    S3.P = P;
    S3.F_p[1] = F;
    S3.x_pc[1, :] = z2;
    FA1 = F * (z1[1] + a * kb * (z1[1] + z1[2])) / (1 + a * (kf + kb));
    FA2 = F * (z2[1] + a * kb * (z2[1] + z2[2])) / (1 + a * (kf + kb));
    assert(abs(S2.F_pc[1, 1] - FA1) < 1e-8 * F, "B1: n-butane " + String(S2.F_pc[1, 1]) + " mol/s, exact " + String(FA1));
    assert(abs(S4.F_pc[1, 1] - FA2) < 1e-8 * F, "B2: n-butane " + String(S4.F_pc[1, 1]) + " mol/s, exact " + String(FA2));
    assert(B1.X > 0 and B1.X < kf / (kf + kb), "B1 must stay below the equilibrium conversion");
    assert(B2.X < 0, "The reaction in B2 must run backwards");
  end ReversibleExact;

  model ConsecutiveReversibleExact "o-xylene <=> m-xylene <=> p-xylene, vapour at 600 K and 1 bar, pure o-xylene fed (the second reaction's base component, m-xylene, is not fed), first order both ways, 10 m3: the outlet solves the linear balances (I - a K) F = F0 with a = V/Q"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Oxylene ox;
    parameter data.Mxylene mx;
    parameter data.Pxylene px;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {ox, mx, px};
    parameter Real k1 = 0.2, k1b = 0.08, k2 = 0.1, k2b = 0.15, F = 10, T = 600, P = 1e5, V = 10;
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.UnitOperations.CSTR B1(C = C, Nc = Nc, Pdel = 0, Tdef = T, V = V, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Nr = 2, BC_r = {1, 2}, Coef_cr = {{-1, 0}, {1, -1}, {0, 1}}, DO_cr = {{1, 0}, {0, 1}, {0, 0}}, RO_cr = {{0, 0}, {1, 0}, {0, 1}}, Af_r = {k1, k2}, Ef_r = {0, 0}, Ab_r = {k1b, k2b});
    final parameter Real a = V / (F * 8.314 * T / P);
    final parameter Real Fex[3] = Modelica.Math.Matrices.solve({{1 + a * k1, -a * k1b, 0}, {-a * k1, 1 + a * (k1b + k2), -a * k2b}, {0, -a * k2, 1 + a * k2b}}, {F, 0, 0}) "Exact outlet flows";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = T;
    S1.P = P;
    S1.F_p[1] = F;
    S1.x_pc[1, :] = {1, 0, 0};
    assert(max(abs(S2.F_pc[1, :] - Fex)) < 1e-8 * F, "Outlet flows differ from the exact ones: m-xylene " + String(S2.F_pc[1, 2]) + ", exact " + String(Fex[2]));
    assert(abs(B1.X - (1 - Fex[1] / F)) < 1e-8, "Conversion of o-xylene " + String(B1.X));
  end ConsecutiveReversibleExact;

  model AgainstPFRCell "Ethane <=> ethylene + hydrogen and 2 ethylene <=> 1-butene in nitrogen, vapour fed at 1100 K and 1 bar, adiabatic, 2 m3 (moles and volumetric flow change, second-order terms, a stoichiometric coefficient of 2): one upwind cell of the discretised PFR is a stirred tank, so both reactors must agree"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane c2;
    parameter data.Ethylene c2e;
    parameter data.Hydrogen h2;
    parameter data.Onebutene c4e;
    parameter data.Nitrogen n2;
    parameter Integer Nc = 5;
    parameter data.GeneralProperties C[Nc] = {c2, c2e, h2, c4e, n2};
    parameter Integer Nr = 2;
    parameter Integer BC[Nr] = {1, 2};
    parameter Real nu[Nc, Nr] = {{-1, 0}, {1, -2}, {1, 0}, {0, 1}, {0, 0}};
    parameter Real DO[Nc, Nr] = {{1, 0}, {0, 2}, {0, 0}, {0, 0}, {0, 0}};
    parameter Real RO[Nc, Nr] = {{0, 0}, {1, 0}, {1, 0}, {0, 1}, {0, 0}};
    parameter Real Af[Nr] = {5e4, 50}, Ef[Nr] = {1e5, 6e4}, Ab[Nr] = {0.5, 20}, Eb[Nr] = {2e4, 4e4}, V = 2;
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc), S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.UnitOperations.CSTR B1(C = C, Nc = Nc, Pdel = 0, Tdef = 1100, V = V, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Nr = Nr, BC_r = BC, Coef_cr = nu, DO_cr = DO, RO_cr = RO, Af_r = Af, Ef_r = Ef, Ab_r = Ab, Eb_r = Eb, Tguess = 1000, Xguess = 0.3);
    Simulator.UnitOperations.PFR.DiscretisedPFR B2(C = C, Nc = Nc, N = 1, Scheme = Simulator.Types.AxialScheme.Upwind, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Nr = Nr, BC_r = BC, Coef_cr = nu, DO_cr = DO, RO_cr = RO, Af_r = Af, Ef_r = Ef, Ab_r = Ab, Eb_r = Eb, Tguess = 1000);
    Real dH "Energy balance residual of the CSTR's streams over the heat of reaction";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(S3.Out, B2.In);
    connect(B2.Out, S4.In);
    S1.T = 1100;
    S1.P = 1e5;
    S1.F_p[1] = 10;
    S1.x_pc[1, :] = {0.5, 0, 0, 0, 0.5};
    S3.T = 1100;
    S3.P = 1e5;
    S3.F_p[1] = 10;
    S3.x_pc[1, :] = {0.5, 0, 0, 0, 0.5};
    B2.V = V;
    //Extents from the stream flows: hydrogen forms only in reaction 1, 1-butene only in reaction 2 (2 mol of base component each)
    dH = (S1.F_p[1] * S1.H_p[1] - S2.F_p[1] * S2.H_p[1] - B1.Hr_r[1] * S2.F_pc[1, 3] - B1.Hr_r[2] * 2 * S2.F_pc[1, 4]) / abs(B1.Hr);
    assert(max(abs(S2.F_pc[1, :] - S4.F_pc[1, :])) < 1e-7 * 10, "Outlet flows differ: ethane " + String(S2.F_pc[1, 1]) + " and " + String(S4.F_pc[1, 1]));
    assert(abs(S2.T - S4.T) < 1e-5, "Outlet temperatures differ: " + String(S2.T) + " and " + String(S4.T));
    assert(abs(dH) < 1e-7, "Energy balance not closed: " + String(dH));
    assert(B1.X > 0.05 and S2.F_pc[1, 4] > 1e-3 and S2.T < 1095, "Both reactions should run and cool the stream");
  end AgainstPFRCell;

  model BoilingTwoReactions "Ethylene oxide + water -> ethylene glycol and ethylene oxide + ethylene glycol -> diethylene glycol (base component not fed), in the liquid phase, adiabatic at 1 atm: the outlet boils, both rates follow from its liquid, and the streams' energy balance closes"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide e;
    parameter data.Water w;
    parameter data.Ethyleneglycol eg;
    parameter data.Diethyleneglycol deg;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {e, w, eg, deg};
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.UnitOperations.CSTR B1(C = C, Nc = Nc, Pdel = 0, Tdef = 350, V = 1, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Nr = 2, BC_r = {1, 3}, Coef_cr = {{-1, -1}, {-1, 0}, {1, -1}, {0, 1}}, DO_cr = {{1, 1}, {0, 0}, {0, 1}, {0, 0}}, Af_r = {0.5, 1e-4}, Ef_r = {0, 0}, Tguess = 340);
    Real dH "Energy balance residual of the streams over the heat of reaction";
    Real xi1 = S1.F_pc[1, 2] - S2.F_pc[1, 2] "Extent of reaction 1 (water consumed)", xi2 = S2.F_pc[1, 4] "Extent of reaction 2 (diethylene glycol formed)";
    Real VL = B1.V * B1.Fvout_p[2] / B1.Fvout_p[1] "Liquid volume";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = 300;
    S1.P = 101325;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.1, 0.9, 0, 0};
    dH = (S1.F_p[1] * S1.H_p[1] - S2.F_p[1] * S2.H_p[1] - B1.Hr_r[1] * xi1 - B1.Hr_r[2] * xi2) / abs(B1.Hr);
    assert(abs(dH) < 1e-7, "Energy balance not closed: " + String(dH));
    assert(abs(xi1 - 0.5 * S2.x_pc[2, 1] * B1.rholiq * VL) < 1e-7 * 100, "Rate of reaction 1 inconsistent with the outlet liquid");
    assert(abs(xi2 - 1e-4 * S2.x_pc[2, 1] * S2.x_pc[2, 3] * B1.rholiq ^ 2 * VL) < 1e-7 * 100, "Rate of reaction 2 inconsistent with the outlet liquid");
    assert(abs(S1.F_pc[1, 1] - S2.F_pc[1, 1] - xi1 - xi2) < 1e-7 * 100, "Ethylene oxide balance not closed");
    assert(min(S2.F_pc[1, :]) >= 0 and xi2 > 1e-2 and S2.xvap > 1e-3 and S2.xvap < 0.5, "Both reactions should run in a partly vapour outlet");
  end BoilingTwoReactions;

  model EquilibriumLimit "Reversible esterification with NRTL, liquid phase, in a very large reactor: the outlet liquid must be at chemical equilibrium, C_ester C_water/(C_acid C_methanol) = kf/kb"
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
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};
    parameter Real kf = 1e-6, kb = 2e-7;
    MSN S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Reactor B1(C = C, Nc = Nc, Pdel = 0, Tdef = 330, V = 1e6, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {1}, {0}, {0}}, RO_cr = {{0}, {0}, {1}, {1}}, Af_r = {kf}, Ef_r = {0}, Ab_r = {kb}, Xguess = 0.7);
    Real K = S2.x_pc[2, 3] * S2.x_pc[2, 4] / (S2.x_pc[2, 1] * S2.x_pc[2, 2]) "Mass-action ratio of the outlet liquid";
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    S1.T = 330;
    S1.P = 5e5;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
    assert(abs(K / (kf / kb) - 1) < 1e-4, "Mass-action ratio " + String(K) + ", equilibrium constant " + String(kf / kb));
  end EquilibriumLimit;

  model LiquidDensityAboveTc "CSTR example 3 at 399.9 and 400.3 K, on either side of the critical temperature of the dissolved dimethyl ether (400.1 K): the liquid density and the conversion must not jump (Dens changes to the ideal gas density there)"
    extends Modelica.Icons.Example;
    Simulator.Examples.CSTR.CSTRSimulation_Ex3 A(B1(Tdef = 399.9)), B(B1(Tdef = 400.3));
  equation
    assert(A.B1.xvap <= 0 and B.B1.xvap <= 0 and A.S2.F_pc[1, 5] > 1, "The outlet should be liquid with dissolved dimethyl ether");
    assert(abs(A.B1.rholiq / B.B1.rholiq - 1) < 5e-3, "Liquid density jumps: " + String(A.B1.rholiq) + " and " + String(B.B1.rholiq) + " mol/m3");
    assert(abs(A.B1.X - B.B1.X) < 5e-3, "Conversion jumps: " + String(A.B1.X) + " and " + String(B.B1.X));
  end LiquidDensityAboveTc;

  model BaseComponentNotFed "The first reaction's base component is not in the feed, so its conversion is not defined: the CSTR must stop with a message"
    extends Modelica.Icons.Example;
    extends EOBase(zEO = 0);
  end BaseComponentNotFed;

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
