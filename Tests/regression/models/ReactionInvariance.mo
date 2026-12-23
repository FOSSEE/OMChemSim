package ReactionInvariance "Tests: reactor results must not depend on how the same reaction is written"
  extends Modelica.Icons.ExamplesPackage;

  // Each test simulates the SAME physical reactor three times:
  //   a: reference description of the reaction
  //   b: a different component chosen as base component
  //   c: all stoichiometric coefficients multiplied by 2
  // Duties, outlet flows and volumes must be identical. An assert stops the
  // simulation (so the regression test FAILs) when they are not.

  model CSTR "Methanol + acetic acid esterification (CSTR Ex2): base and scaling invariance"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Aceticacid aca;
    parameter data.Methanol meth;
    parameter data.Methylacetate mea;
    parameter data.Water wat;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};
    parameter Real rtol = 1e-6 "Relative tolerance of the invariance checks";

    // a: base = acetic acid (index 1), coefficients -1/-1/1/1
    Simulator.UnitOperations.CSTR Ba(Af_r = {0.2}, BC_r = {1}, C = C, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Tdef = 360, V = 10);
    // b: base = methanol (index 2); equimolar feed, so the same extent
    Simulator.UnitOperations.CSTR Bb(Af_r = {0.2}, BC_r = {2}, C = C, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Tdef = 360, V = 10);
    // c: the same reaction written as 2 AcOH + 2 MeOH -> 2 MeOAc + 2 H2O
    Simulator.UnitOperations.CSTR Bc(Af_r = {0.2}, BC_r = {1}, C = C, Coef_cr = {{-2}, {-2}, {2}, {2}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Tdef = 360, V = 10);
    Simulator.Examples.CSTR.MS Sa1(C = C, Nc = Nc), Sa2(C = C, Nc = Nc);
    Simulator.Examples.CSTR.MS Sb1(C = C, Nc = Nc), Sb2(C = C, Nc = Nc);
    Simulator.Examples.CSTR.MS Sc1(C = C, Nc = Nc), Sc2(C = C, Nc = Nc);
    Real dQ_base "Relative duty difference, base swapped";
    Real dQ_scale "Relative duty difference, coefficients doubled";
    Real dF_base "Largest outlet flow difference / total flow, base swapped";
    Real dF_scale "Largest outlet flow difference / total flow, coefficients doubled";
  equation
    connect(Sa1.Out, Ba.In); connect(Ba.Out, Sa2.In);
    connect(Sb1.Out, Bb.In); connect(Bb.Out, Sb2.In);
    connect(Sc1.Out, Bc.In); connect(Bc.Out, Sc2.In);
    Sa1.T = 360; Sa1.P = 101325; Sa1.x_pc[1, :] = {0.5, 0.5, 0, 0}; Sa1.F_p[1] = 100;
    Sb1.T = 360; Sb1.P = 101325; Sb1.x_pc[1, :] = {0.5, 0.5, 0, 0}; Sb1.F_p[1] = 100;
    Sc1.T = 360; Sc1.P = 101325; Sc1.x_pc[1, :] = {0.5, 0.5, 0, 0}; Sc1.F_p[1] = 100;
    dQ_base = abs(Bb.Q - Ba.Q) / max(abs(Ba.Q), 1);
    dQ_scale = abs(Bc.Q - Ba.Q) / max(abs(Ba.Q), 1);
    dF_base = max(abs(Sb2.F_pc[1, :] - Sa2.F_pc[1, :])) / Sa2.F_p[1];
    dF_scale = max(abs(Sc2.F_pc[1, :] - Sa2.F_pc[1, :])) / Sa2.F_p[1];
    assert(dQ_base < rtol, "CSTR duty depends on the choice of base component: Q = " + String(Ba.Q) + " W (base 1) vs " + String(Bb.Q) + " W (base 2)");
    assert(dQ_scale < rtol, "CSTR duty depends on the scaling of the stoichiometric coefficients: Q = " + String(Ba.Q) + " W vs " + String(Bc.Q) + " W (coefficients x2)");
    assert(dF_base < rtol, "CSTR outlet flows depend on the choice of base component");
    assert(dF_scale < rtol, "CSTR outlet flows depend on the scaling of the stoichiometric coefficients");
  end CSTR;

  model PFR "Ethylene glycol from ethylene oxide (PFR example): base and scaling invariance"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    parameter Real rtol = 1e-6 "Relative tolerance of the invariance checks";

    // a: base = ethylene oxide (index 1), EO + H2O -> EG
    Simulator.UnitOperations.PFR.PFR Ba(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 90.56, ReactingPhase = Simulator.Types.ReactionPhase.Mixture, Tdef = 360, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}});
    // b: base = water (index 2); the same ethylene-oxide conversion is specified
    Simulator.UnitOperations.PFR.PFR Bb(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 90.56, ReactingPhase = Simulator.Types.ReactionPhase.Mixture, Tdef = 360, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {2}, Coef_cr = {{-1}, {-1}, {1}});
    // c: 2 EO + 2 H2O -> 2 EG
    Simulator.UnitOperations.PFR.PFR Bc(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 90.56, ReactingPhase = Simulator.Types.ReactionPhase.Mixture, Tdef = 360, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-2}, {-2}, {2}});
    Simulator.Examples.PFR.MS Sa1(C = C, Nc = Nc), Sa2(C = C, Nc = Nc);
    Simulator.Examples.PFR.MS Sb1(C = C, Nc = Nc), Sb2(C = C, Nc = Nc);
    Simulator.Examples.PFR.MS Sc1(C = C, Nc = Nc), Sc2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream Ea, Eb, Ec;
    Real dQ_base, dQ_scale, dF_base, dF_scale, dV_base, dV_scale;
  equation
    connect(Ea.Out, Ba.En); connect(Sa1.Out, Ba.In); connect(Ba.Out, Sa2.In);
    connect(Eb.Out, Bb.En); connect(Sb1.Out, Bb.In); connect(Bb.Out, Sb2.In);
    connect(Ec.Out, Bc.En); connect(Sc1.Out, Bc.In); connect(Bc.Out, Sc2.In);
    Sa1.x_pc[1, :] = {0.2, 0.8, 0}; Sa1.P = 100000; Sa1.T = 360; Sa1.F_p[1] = 100;
    Sb1.x_pc[1, :] = {0.2, 0.8, 0}; Sb1.P = 100000; Sb1.T = 360; Sb1.F_p[1] = 100;
    Sc1.x_pc[1, :] = {0.2, 0.8, 0}; Sc1.P = 100000; Sc1.T = 360; Sc1.F_p[1] = 100;
    // The same ethylene-oxide conversion in all three reactors
    Ba.X_r[1] = 0.0991;
    Bb.X_r[1] = 0.0991;
    Bc.X_r[1] = 0.0991;
    dQ_base = abs(Bb.Q - Ba.Q) / max(abs(Ba.Q), 1);
    dQ_scale = abs(Bc.Q - Ba.Q) / max(abs(Ba.Q), 1);
    dF_base = max(abs(Sb2.F_pc[1, :] - Sa2.F_pc[1, :])) / Sa2.F_p[1];
    dF_scale = max(abs(Sc2.F_pc[1, :] - Sa2.F_pc[1, :])) / Sa2.F_p[1];
    dV_base = abs(Bb.V - Ba.V) / max(abs(Ba.V), 1e-12);
    dV_scale = abs(Bc.V - Ba.V) / max(abs(Ba.V), 1e-12);
    assert(dF_base < rtol, "PFR outlet flows depend on the choice of base component");
    assert(dF_scale < rtol, "PFR outlet flows depend on the scaling of the stoichiometric coefficients");
    assert(dQ_base < rtol, "PFR duty depends on the choice of base component: Q = " + String(Ba.Q) + " vs " + String(Bb.Q));
    assert(dQ_scale < rtol, "PFR duty depends on the scaling of the stoichiometric coefficients: Q = " + String(Ba.Q) + " vs " + String(Bc.Q));
    assert(dV_base < rtol, "PFR volume depends on the choice of base component: V = " + String(Ba.V) + " vs " + String(Bb.V));
    assert(dV_scale < rtol, "PFR volume depends on the scaling of the stoichiometric coefficients: V = " + String(Ba.V) + " vs " + String(Bc.V));
  end PFR;
end ReactionInvariance;
