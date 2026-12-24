package DiscretisedPFRChecks "Discretised PFR against exact solutions of its cells, the PFR's exact design volume, and the energy balance"
  extends Modelica.Icons.ExamplesPackage;

  partial model Isomerisation "n-butane -> isobutane in nitrogen, vapour at 400 K and 1 bar, 10 mol/s with 50 % n-butane, first order in molar concentration (no change in moles, constant volumetric flow)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Nbutane nb;
    parameter data.Isobutane ib;
    parameter data.Nitrogen n2;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {nb, ib, n2};
    parameter Integer N = 10;
    parameter Simulator.Types.AxialScheme scheme;
    parameter Real k = 0.1 "Rate constant in 1/s";
    parameter Real X = 0.5;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = N, Scheme = scheme, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}}, Af_r = {k}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Real Vexact(unit = "m3") "Exact volume of the N cells";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    S1.x_pc[1, :] = {0.5, 0, 0.5};
    S1.P = 1e5;
    S1.T = 400;
    S1.F_p[1] = 10;
    B.X = X;
    assert(abs(B.V - Vexact) < 1e-9 * Vexact, "Discretised PFR volume " + String(B.V) + " m3 differs from the exact volume of its cells " + String(Vexact) + " m3");
  end Isomerisation;

  model UpwindExact "Upwind, 10 cells: stirred tanks in series, V = N*Q/k*((1 - X)^(-1/N) - 1)"
    extends Isomerisation(scheme = Simulator.Types.AxialScheme.Upwind);
  equation
    Vexact = N * B.Fv_z[1] / k * ((1 - X) ^ (-1 / N) - 1);
  end UpwindExact;

  model TrapezoidalExact "Trapezoidal, 10 cells: (1 - X) = ((1 - a/2)/(1 + a/2))^N with a = k*V/(N*Q)"
    extends Isomerisation(scheme = Simulator.Types.AxialScheme.Trapezoidal);
  protected
    final parameter Real q = (1 - X) ^ (1 / N);
  equation
    Vexact = N * B.Fv_z[1] / k * 2 * (1 - q) / (1 + q);
  end TrapezoidalExact;

  partial model CrackingPair "Ethane -> ethylene + hydrogen in nitrogen, vapour at 1000 K and 1 bar, 10 mol/s with 50 % ethane, first order in molar concentration (the gas expands): PFR (design, X = 0.5) beside the discretised PFR"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane et;
    parameter data.Ethylene ey;
    parameter data.Hydrogen h2;
    parameter data.Nitrogen n2;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {et, ey, h2, n2};
    Simulator.UnitOperations.PFR.PFR P(C = C, Nc = Nc, Nr = 1, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Tdef = 1000, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}, {0}}, Af_r = {0.1}, Ef_r = {0});
    Simulator.UnitOperations.PFR.DiscretisedPFR D(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}, {0}}, Af_r = {0.1}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc), S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E1, E2;
  equation
    connect(S1.Out, P.In);
    connect(P.Out, S2.In);
    connect(E1.Out, P.En);
    connect(S3.Out, D.In);
    connect(D.Out, S4.In);
    connect(E2.Out, D.En);
    S1.x_pc[1, :] = {0.5, 0, 0, 0.5};
    S1.P = 1e5;
    S1.T = 1000;
    S1.F_p[1] = 10;
    S3.x_pc[1, :] = {0.5, 0, 0, 0.5};
    S3.P = 1e5;
    S3.T = 1000;
    S3.F_p[1] = 10;
    P.X_r[1] = 0.5;
  end CrackingPair;

  model CrackingDesign "Design mode (X = 0.5): trapezoidal with 20 cells gives the PFR's exact volume within the scheme's error"
    extends CrackingPair;
  equation
    D.X = 0.5;
    assert(abs(D.V - P.V) < 5e-4 * P.V, "Discretised PFR volume " + String(D.V) + " m3 differs from the PFR's " + String(P.V) + " m3");
  end CrackingDesign;

  model CrackingRating "Rating mode: given the PFR's volume, the discretised PFR gives its conversion 0.5"
    extends CrackingPair;
  equation
    D.V = P.V;
    assert(abs(D.X - 0.5) < 3e-4, "Discretised PFR conversion " + String(D.X) + " at the PFR's volume (0.5 expected)");
  end CrackingRating;

  model LiquidVsPFR "Ethylene oxide + water -> ethylene glycol, liquid at 300 K (the liquid contracts), molar concentration, k = 1e-3 1/s: trapezoidal with 20 cells gives the PFR's volume"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Water wat;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    Simulator.UnitOperations.PFR.PFR P(C = C, Nc = Nc, Nr = 1, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Tdef = 300, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {1e-3}, Ef_r = {0});
    Simulator.UnitOperations.PFR.DiscretisedPFR D(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {1e-3}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc), S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E1, E2;
  equation
    connect(S1.Out, P.In);
    connect(P.Out, S2.In);
    connect(E1.Out, P.En);
    connect(S3.Out, D.In);
    connect(D.Out, S4.In);
    connect(E2.Out, D.En);
    S1.x_pc[1, :] = {0.2, 0.8, 0};
    S1.P = 1e5;
    S1.T = 300;
    S1.F_p[1] = 100;
    S3.x_pc[1, :] = {0.2, 0.8, 0};
    S3.P = 1e5;
    S3.T = 300;
    S3.F_p[1] = 100;
    P.X_r[1] = 0.5;
    D.X = 0.5;
    assert(abs(D.V - P.V) < 2e-4 * P.V, "Discretised PFR volume " + String(D.V) + " m3 differs from the PFR's " + String(P.V) + " m3");
  end LiquidVsPFR;

  partial model Hydration "Ethylene oxide + water -> ethylene glycol, liquid at 300 K and 20 bar (stays liquid when it heats up), 100 mol/s with 20 % ethylene oxide, E = 50 kJ/mol (k = 1e-3 1/s near 300 K), conversion 0.5, trapezoidal"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Water wat;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    parameter Real rtol = 1e-6;
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
  equation
    S1.x_pc[1, :] = {0.2, 0.8, 0};
    S1.P = 20e5;
    S1.T = 300;
    S1.F_p[1] = 100;
  end Hydration;

  model Adiabatic "Adiabatic: the temperature rises along the reactor, the outlet stays liquid, and the cells' ideal enthalpies close the energy balance of the two streams"
    extends Hydration;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {5e5}, Ef_r = {50000});
    Real dH "Relative error of the energy balance of the streams";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.X = 0.5;
    dH = abs(S1.F_p[1] * S1.H_p[1] - S2.F_p[1] * S2.H_p[1] - sum(B.xi_nr * B.Hr_r)) / abs(sum(B.xi_nr * B.Hr_r));
    assert(S2.xvap < 1e-9, "The outlet was meant to stay liquid");
    assert(B.Tout > B.Tin + 20, "An exothermic adiabatic reactor should heat up: Tout = " + String(B.Tout) + " K");
    assert(dH < rtol, "Adiabatic energy balance of the streams does not close: relative error " + String(dH));
  end Adiabatic;

  model HeatDuty "Heat duty: with the duty of the isothermal reactor for the same conversion, the outlet leaves at the inlet temperature (although the profile differs)"
    extends Hydration;
    Simulator.UnitOperations.PFR.DiscretisedPFR B1(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, OperatingMode = Simulator.Types.ReactorMode.Isothermal, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {5e5}, Ef_r = {50000});
    Simulator.UnitOperations.PFR.DiscretisedPFR B2(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, OperatingMode = Simulator.Types.ReactorMode.HeatDuty, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {5e5}, Ef_r = {50000});
    Simulator.Examples.PFR.MS S3(C = C, Nc = Nc), S4(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E2;
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(E.Out, B1.En);
    connect(S3.Out, B2.In);
    connect(B2.Out, S4.In);
    connect(E2.Out, B2.En);
    S3.x_pc[1, :] = {0.2, 0.8, 0};
    S3.P = 20e5;
    S3.T = 300;
    S3.F_p[1] = 100;
    B1.X = 0.5;
    B2.X = 0.5;
    B2.Q = B1.Q;
    assert(abs(B2.Tout - B2.Tin) < 1e-6, "Heat duty of the isothermal run: Tout = " + String(B2.Tout) + " K, Tin = " + String(B2.Tin) + " K");
    assert(abs(B2.V - B1.V) > 1e-3 * B1.V, "With an even heat flux the temperature profile, and so the volume, should differ from the isothermal reactor's");
  end HeatDuty;

  model OutletTemperature "Outlet temperature 320 K (linear profile): the outlet leaves at 320 K and the duty closes the energy balance of the streams"
    extends Hydration;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Tdef = 320, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {5e5}, Ef_r = {50000});
    Real dQ "Relative error of the energy balance of the streams";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.X = 0.5;
    dQ = abs(B.Q - (S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1] + sum(B.xi_nr * B.Hr_r))) / abs(B.Q);
    assert(abs(B.Tout - 320) < 1e-9, "Outlet temperature " + String(B.Tout) + " K, 320 K expected");
    assert(dQ < rtol, "Duty does not close the energy balance of the streams: relative error " + String(dQ));
  end OutletTemperature;

  model MixtureVapourFeed "ReactingPhase = Mixture with an all-vapour feed: the whole stream is the vapour, so the volume is the upwind cells' exact volume"
    extends Isomerisation(scheme = Simulator.Types.AxialScheme.Upwind, B(ReactingPhase = Simulator.Types.ReactionPhase.Mixture));
  equation
    Vexact = N * B.Fv_z[1] / k * ((1 - X) ^ (-1 / N) - 1);
  end MixtureVapourFeed;

  model NoReactingPhase "ReactingPhase = Vapour with an all-liquid feed, volume 1 m3 (rating): there is no vapour to react in, so the conversion is zero"
    extends Hydration;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 10, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {1e-3}, Ef_r = {0});
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.V = 1;
    assert(abs(B.X) < 1e-12 and S2.xvap < 1e-9, "Vapour-phase reaction in a liquid stream: X = " + String(B.X));
  end NoReactingPhase;
  partial model Butanes "n-butane and isobutane in nitrogen, vapour at 400 K and 1 bar, 10 mol/s with 50 % n-butane, molar concentration"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Nbutane nb;
    parameter data.Isobutane ib;
    parameter data.Nitrogen n2;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {nb, ib, n2};
    parameter Real T(unit = "K") = 400;
    parameter Real P(unit = "Pa") = 1e5;
    parameter Real F(unit = "mol/s") = 10;
    constant Real R = 8.314;
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
  equation
    S1.x_pc[1, :] = {0.5, 0, 0.5};
    S1.P = P;
    S1.T = T;
    S1.F_p[1] = F;
  end Butanes;

  model PressureDropExact "Pressure drop of 0.5 bar, upwind, 10 cells, volume 2 m3 (rating): each cell sees the pressure at its outlet, so 1 - X = product of 1/(1 + k*(V/N)*P_n/(F*R*T))"
    extends Butanes;
    parameter Integer N = 10;
    parameter Real k = 0.1;
    parameter Real Pdel(unit = "Pa") = 0.5e5;
    parameter Real Vr(unit = "m3") = 2;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = N, Scheme = Simulator.Types.AxialScheme.Upwind, Pdel = Pdel, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}}, Af_r = {k}, Ef_r = {0});
    Real Xexact "Exact conversion of the N cells";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.V = Vr;
    Xexact = 1 - product({1 / (1 + k * Vr / N * (P - Pdel * n / N) / (F * R * T)) for n in 1:N});
    assert(abs(B.X - Xexact) < 1e-9, "Conversion with pressure drop " + String(B.X) + ", exact " + String(Xexact));
    assert(abs(S2.P - (P - Pdel)) < 1e-6, "Outlet pressure " + String(S2.P) + " Pa");
  end PressureDropExact;

  model PressureDropDesign "Pressure drop of 0.5 bar, trapezoidal, 20 cells, X = 0.5 (design): V = ln(1/(1 - X))*F*R*T/(k*(P - Pdel/2)), within the scheme's error (4e-4 here)"
    extends Butanes;
    parameter Real k = 0.1;
    parameter Real Pdel(unit = "Pa") = 0.5e5;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, Pdel = Pdel, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}}, Af_r = {k}, Ef_r = {0});
    Real Vexact(unit = "m3");
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.X = 0.5;
    Vexact = log(2) * F * R * T / (k * (P - Pdel / 2));
    assert(abs(B.V - Vexact) < 1e-3 * Vexact, "Volume with pressure drop " + String(B.V) + " m3, exact " + String(Vexact) + " m3");
  end PressureDropDesign;

  model ReversibleExact "n-butane <=> isobutane, kf = 0.1, kb = 0.05 1/s, upwind, 10 cells, volume 5 m3 (rating): F_A,N = F_Ae + (F_A0 - F_Ae)/(1 + a*(kf + kb))^N with a = (V/N)/Q and F_Ae = kb*F_A0/(kf + kb)"
    extends Butanes;
    parameter Integer N = 10;
    parameter Real kf = 0.1;
    parameter Real kb = 0.05;
    parameter Real Vr(unit = "m3") = 5;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = N, Scheme = Simulator.Types.AxialScheme.Upwind, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {1}, {0}}, DO_cr = {{1}, {0}, {0}}, RO_cr = {{0}, {1}, {0}}, Af_r = {kf}, Ef_r = {0}, Ab_r = {kb}, Eb_r = {0});
    Real Xexact "Exact conversion of the N cells";
  protected
    final parameter Real a = Vr / N / (F * R * T / P);
    final parameter Real FA0 = 0.5 * F;
    final parameter Real FAe = kb * FA0 / (kf + kb);
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.V = Vr;
    Xexact = 1 - (FAe + (FA0 - FAe) / (1 + a * (kf + kb)) ^ N) / FA0;
    assert(abs(B.X - Xexact) < 1e-9, "Reversible conversion " + String(B.X) + ", exact " + String(Xexact));
    assert(B.X < kf / (kf + kb), "The conversion must stay below the equilibrium conversion " + String(kf / (kf + kb)));
  end ReversibleExact;

  partial model Xylenes "o-xylene -> m-xylene -> p-xylene (the base component of the second reaction is not fed), pure o-xylene vapour at 600 K and 1 bar, 10 mol/s, first order in molar concentration, k1 = 0.2 and k2 = 0.1 1/s, volume 10 m3 (rating)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Oxylene ox;
    parameter data.Mxylene mx;
    parameter data.Pxylene px;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {ox, mx, px};
    parameter Real T(unit = "K") = 600;
    parameter Real P(unit = "Pa") = 1e5;
    parameter Real F(unit = "mol/s") = 10;
    parameter Real k1 = 0.2;
    parameter Real k2 = 0.1;
    parameter Real Vr(unit = "m3") = 10;
    constant Real R = 8.314;
    final parameter Real Q(unit = "m3/s") = F * R * T / P "Volumetric flow (no change in moles)";
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
  equation
    S1.x_pc[1, :] = {1, 0, 0};
    S1.P = P;
    S1.T = T;
    S1.F_p[1] = F;
  end Xylenes;

  model ConsecutiveExact "Upwind, 10 cells: F_A,n+1 = F_A,n/(1 + a*k1) and F_B,n+1 = (F_B,n + a*k1*F_A,n+1)/(1 + a*k2), with a = (V/N)/Q"
    extends Xylenes;
    parameter Integer N = 10;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = N, Scheme = Simulator.Types.AxialScheme.Upwind, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, Nr = 2, BC_r = {1, 2}, Coef_cr = {{-1, 0}, {1, -1}, {0, 1}}, DO_cr = {{1, 0}, {0, 1}, {0, 0}}, Af_r = {k1, k2}, Ef_r = {0, 0});
    Real FA[N + 1], FB[N + 1];
  protected
    final parameter Real a = Vr / N / Q;
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.V = Vr;
    FA[1] = F;
    FB[1] = 0;
    for n in 1:N loop
      FA[n + 1] = FA[n] / (1 + a * k1);
      FB[n + 1] = (FB[n] + a * k1 * FA[n + 1]) / (1 + a * k2);
    end for;
    assert(abs(B.F_zc[N + 1, 1] - FA[N + 1]) < 1e-9 * F and abs(B.F_zc[N + 1, 2] - FB[N + 1]) < 1e-9 * F, "Outlet o- and m-xylene " + String(B.F_zc[N + 1, 1]) + ", " + String(B.F_zc[N + 1, 2]) + " mol/s; exact " + String(FA[N + 1]) + ", " + String(FB[N + 1]));
    assert(abs(sum(B.F_zc[N + 1, :]) - F) < 1e-9 * F, "Isomerisation keeps the moles");
  end ConsecutiveExact;

  model ConsecutiveTrapezoidal "Trapezoidal, 20 cells, volume 5 m3, against the series solution F_B = F_A0*k1/(k2 - k1)*(exp(-k1*tau) - exp(-k2*tau)), tau = V/Q (the scheme's error is about N*(k1*tau/N)^3/12 = 1.7e-3 here)"
    extends Xylenes(Vr = 5);
    parameter Integer N = 20;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = N, Scheme = Simulator.Types.AxialScheme.Trapezoidal, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, Nr = 2, BC_r = {1, 2}, Coef_cr = {{-1, 0}, {1, -1}, {0, 1}}, DO_cr = {{1, 0}, {0, 1}, {0, 0}}, Af_r = {k1, k2}, Ef_r = {0, 0});
    Real FA, FB;
  protected
    final parameter Real tau(unit = "s") = Vr / Q;
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    B.V = Vr;
    FA = F * exp(-k1 * tau);
    FB = F * k1 / (k2 - k1) * (exp(-k1 * tau) - exp(-k2 * tau));
    assert(abs(B.F_zc[N + 1, 1] - FA) < 3e-3 * FA and abs(B.F_zc[N + 1, 2] - FB) < 3e-3 * FB, "Outlet o- and m-xylene " + String(B.F_zc[N + 1, 1]) + ", " + String(B.F_zc[N + 1, 2]) + " mol/s; series solution " + String(FA) + ", " + String(FB));
  end ConsecutiveTrapezoidal;

  model AdiabaticTwoReactions "Ethylene oxide + water -> ethylene glycol and ethylene oxide + ethylene glycol -> diethylene glycol (base component ethylene glycol, not fed), liquid at 300 K and 20 bar, E = 30 kJ/mol for both, adiabatic, volume 0.4 m3 (rating): both reactions run, every flow stays non-negative, and the energy balance of the streams closes with both heats of reaction"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Water wat;
    parameter data.Ethyleneglycol eg;
    parameter data.Diethyleneglycol deg;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg, deg};
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 20, Scheme = Simulator.Types.AxialScheme.Trapezoidal, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, Nr = 2, BC_r = {1, 3}, Coef_cr = {{-1, -1}, {-1, 0}, {1, -1}, {0, 1}}, DO_cr = {{1, 1}, {0, 0}, {0, 1}, {0, 0}}, Af_r = {167, 0.0167}, Ef_r = {30000, 30000});
    Real dH "Relative error of the energy balance of the streams";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    S1.x_pc[1, :] = {0.2, 0.8, 0, 0};
    S1.P = 20e5;
    S1.T = 300;
    S1.F_p[1] = 100;
    B.V = 0.4;
    dH = abs(S1.F_p[1] * S1.H_p[1] - S2.F_p[1] * S2.H_p[1] - sum(B.xi_nr * B.Hr_r)) / abs(sum(B.xi_nr * B.Hr_r));
    assert(B.X > 0.2 and B.X < 0.95, "Conversion of ethylene oxide " + String(B.X));
    assert(min(B.F_zc) >= 0 and B.F_zc[21, 4] > 1e-3, "Every flow should stay non-negative and some diethylene glycol should form");
    assert(dH < 1e-6, "Energy balance of the streams with two reactions does not close: relative error " + String(dH));
  end AdiabaticTwoReactions;

  model TwoPhaseLiquidReaction "Liquid-phase reaction in a two-phase stream: ethylene oxide + water -> ethylene glycol at 320 K and 1 atm, 100 mol/s with 40 % ethylene oxide (about a fifth vaporised), isothermal, conversion 0.5: each cell's flash splits the phases, the reaction runs in the liquid holdup, and the duty closes the energy balance of the streams"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Water wat;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 20, OperatingMode = Simulator.Types.ReactorMode.Isothermal, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {1e-3}, Ef_r = {0});
    Real dQ "Relative error of the energy balance of the streams";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    S1.x_pc[1, :] = {0.4, 0.6, 0};
    S1.P = 101325;
    S1.T = 320;
    S1.F_p[1] = 100;
    B.X = 0.5;
    dQ = abs(B.Q - (S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1] + sum(B.xi_nr * B.Hr_r))) / abs(B.Q);
    assert(S1.xvap > 0.1 and S1.xvap < 0.9, "The feed was meant to be two-phase: vapour fraction " + String(S1.xvap));
    assert(B.eps_z[1] > 0 and B.eps_z[1] < 1, "Liquid holdup at the inlet " + String(B.eps_z[1]));
    assert(min(B.S_z[:].xvap) >= -1e-9 and max(B.S_z[:].xvap) <= 1 + 1e-9, "Vapour fraction outside [0, 1] in a cell");
    assert(dQ < 1e-6, "Duty does not close the energy balance of the streams: relative error " + String(dQ));
  end TwoPhaseLiquidReaction;

  model BoilingAdiabatic "Adiabatic liquid-phase reaction that boils: ethylene oxide + water -> ethylene glycol, liquid at 300 K and 1 atm, 100 mol/s with 20 % ethylene oxide, E = 50 kJ/mol, volume 0.3 m3 (rating): the heat of reaction makes the stream boil in the reactor, the cells' flashes follow the phase change, and the energy balance of the streams closes"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Water wat;
    parameter data.Ethyleneglycol eg;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Simulator.UnitOperations.PFR.DiscretisedPFR B(C = C, Nc = Nc, N = 20, OperatingMode = Simulator.Types.ReactorMode.Adiabatic, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {5e5}, Ef_r = {50000});
    Real dH "Relative error of the energy balance of the streams";
  equation
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    connect(E.Out, B.En);
    S1.x_pc[1, :] = {0.2, 0.8, 0};
    S1.P = 101325;
    S1.T = 300;
    S1.F_p[1] = 100;
    B.V = 0.3;
    dH = abs(S1.F_p[1] * S1.H_p[1] - S2.F_p[1] * S2.H_p[1] - sum(B.xi_nr * B.Hr_r)) / abs(sum(B.xi_nr * B.Hr_r));
    assert(S1.xvap < 1e-9, "The feed was meant to be liquid");
    assert(S2.xvap > 1e-3, "The outlet was meant to boil: vapour fraction " + String(S2.xvap));
    assert(dH < 1e-6, "Adiabatic energy balance of the streams does not close: relative error " + String(dH));
  end BoilingAdiabatic;

  model PFRReversible "The PFR (design equation) has no reverse reactions: rejected"
    extends PFRChecks.LiquidFirstOrder(B(RO_cr = {{0}, {0}, {1}}, Ab_r = {1e-6}));
  end PFRReversible;

  model CSTRReversible "The CSTR has no reverse reactions: rejected"
    extends Simulator.Examples.CSTR.CSTRSimulation_Ex2(B1(Ab_r = {0.1}));
  end CSTRReversible;
end DiscretisedPFRChecks;
