package PFRChecks "PFR checks against closed-form design equations, with the change in volumetric flow (EO + H2O -> EG, Raoult's law)"
  extends Modelica.Icons.ExamplesPackage;

  model LiquidFirstOrder "Liquid feed, Phase = Mixture, first order in EO: V = Q0/k*((1 + eps)*ln(1/(1 - X)) - eps*X), eps from the component volumes"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    parameter Real rtol = 1e-6 "Relative tolerance of the checks";
    Simulator.UnitOperations.PFR.PFR B(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Mixture, Tdef = 300, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {1e-4}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Real Vexact(unit = "m3") "Closed-form reactor volume";
    Real eps "Fractional change in volumetric flow at complete conversion of EO";
    Real dV "Relative error of the volume";
    Real dQ "Relative error of the energy balance";
  equation
    connect(E.Out, B.En); connect(S1.Out, B.In); connect(B.Out, S2.In);
    S1.x_pc[1, :] = {0.2, 0.8, 0}; S1.P = 100000; S1.T = 300; S1.F_p[1] = 100;
    B.X_r[1] = 0.5;
    // liquid whose component volumes add: v_i = MW_i/(1000*rho_i)
    eps = B.Fin_c[1] * sum(B.Coef_cr[:, 1] .* C[:].MW ./ (1000 * B.rholiq_c)) / abs(B.Coef_cr[1, 1]) / B.Fv_p[1];
    Vexact = B.Fin_c[1] / (B.k_r[1] * B.Cin_c[1]) * ((1 + eps) * log(1 / (1 - B.X_r[1])) - eps * B.X_r[1]);
    dV = abs(B.V - Vexact) / Vexact;
    // Energy balance in W: Q = F_out*H_out - F_in*H_in + extent * heat of reaction
    dQ = abs(B.Q - (S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1] + B.Hr_r[1] * B.Fin_c[1] * B.X_r[1])) / max(abs(B.Q), 1);
    assert(S1.xvap < 1e-12, "The feed was meant to be liquid");
    assert(dV < rtol, "PFR volume differs from the first-order design equation: V = " + String(B.V) + " vs " + String(Vexact));
    assert(dQ < rtol, "PFR duty does not close the energy balance in W");
  end LiquidFirstOrder;

  model LiquidSecondOrder "Liquid feed, Phase = Liquid, first order in EO and in water: closed-form A + B design equation"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    parameter Real rtol = 1e-6 "Relative tolerance of the checks";
    Simulator.UnitOperations.PFR.PFR B(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Tdef = 300, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {1}, {0}}, Af_r = {1e-8}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Real theta "C_B0/C_A0";
    Real Vexact(unit = "m3") "Closed-form reactor volume";
    Real eps "Fractional change in volumetric flow at complete conversion of EO";
    Real dV "Relative error of the volume";
  equation
    connect(E.Out, B.En); connect(S1.Out, B.In); connect(B.Out, S2.In);
    S1.x_pc[1, :] = {0.2, 0.8, 0}; S1.P = 100000; S1.T = 300; S1.F_p[1] = 100;
    B.X_r[1] = 0.5;
    theta = B.Cin_c[2] / B.Cin_c[1];
    eps = B.Fin_c[1] * sum(B.Coef_cr[:, 1] .* C[:].MW ./ (1000 * B.rholiq_c)) / abs(B.Coef_cr[1, 1]) / B.Fv_p[2];
    // -r_A = k*C_A0^2*(1 - X)*(theta - X)/(1 + eps*X)^2, integrated by partial fractions
    Vexact = B.Fin_c[1] / (B.k_r[1] * B.Cin_c[1] ^ 2) * (eps ^ 2 * B.X_r[1] + (1 + eps) ^ 2 / (theta - 1) * log(1 / (1 - B.X_r[1])) + (1 + eps * theta) ^ 2 / (1 - theta) * log(theta / (theta - B.X_r[1])));
    dV = abs(B.V - Vexact) / Vexact;
    assert(S1.xvap < 1e-12, "The feed was meant to be liquid");
    assert(dV < rtol, "PFR volume differs from the second-order design equation: V = " + String(B.V) + " vs " + String(Vexact));
  end LiquidSecondOrder;

  model SecondOrderWaterBase "As LiquidSecondOrder, with water as the base component and the same EO conversion"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    parameter Real rtol = 1e-6 "Relative tolerance of the checks";
    Simulator.UnitOperations.PFR.PFR Ba(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Tdef = 300, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {1}, {0}}, Af_r = {1e-8}, Ef_r = {0});
    Simulator.UnitOperations.PFR.PFR Bb(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Tdef = 300, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {2}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {1}, {0}}, Af_r = {1e-8}, Ef_r = {0});
    Simulator.Examples.PFR.MS Sa1(C = C, Nc = Nc), Sa2(C = C, Nc = Nc), Sb1(C = C, Nc = Nc), Sb2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream Ea, Eb;
    Real dV, dQ, dF;
  equation
    connect(Ea.Out, Ba.En); connect(Sa1.Out, Ba.In); connect(Ba.Out, Sa2.In);
    connect(Eb.Out, Bb.En); connect(Sb1.Out, Bb.In); connect(Bb.Out, Sb2.In);
    Sa1.x_pc[1, :] = {0.2, 0.8, 0}; Sa1.P = 100000; Sa1.T = 300; Sa1.F_p[1] = 100;
    Sb1.x_pc[1, :] = {0.2, 0.8, 0}; Sb1.P = 100000; Sb1.T = 300; Sb1.F_p[1] = 100;
    Ba.X_r[1] = 0.5;
    Bb.X_r[1] = 0.5;
    dV = abs(Bb.V - Ba.V) / Ba.V;
    dQ = abs(Bb.Q - Ba.Q) / max(abs(Ba.Q), 1);
    dF = max(abs(Sb2.F_pc[1, :] - Sa2.F_pc[1, :])) / Sa2.F_p[1];
    assert(dF < rtol, "Outlet flows depend on the base component");
    assert(dQ < rtol, "Duty depends on the base component");
    assert(dV < rtol, "Volume depends on the base component (a nonzero order in a non-base reactant): V = " + String(Ba.V) + " vs " + String(Bb.V));
  end SecondOrderWaterBase;

  model VapourFirstOrder "Vapour feed, Phase = Vapour, first order in EO: the ideal gas contracts as the moles decrease (eps = y_A0*sum(nu)/|nu_A|)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Ethyleneglycol eg;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {eth, wat, eg};
    parameter Real rtol = 1e-6 "Relative tolerance of the checks";
    Simulator.UnitOperations.PFR.PFR B(C = C, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Tdef = 450, RateBasis = Simulator.Types.KineticBasis.MolarConcentration, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}}, Af_r = {0.05}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Real Vexact(unit = "m3") "Closed-form reactor volume";
    Real eps "Fractional change in volumetric flow at complete conversion of EO";
    Real dV "Relative error of the volume";
  equation
    connect(E.Out, B.En); connect(S1.Out, B.In); connect(B.Out, S2.In);
    S1.x_pc[1, :] = {0.2, 0.8, 0}; S1.P = 100000; S1.T = 450; S1.F_p[1] = 100;
    B.X_r[1] = 0.1;
    eps = B.Fin_c[1] * sum(B.Coef_cr[:, 1]) / abs(B.Coef_cr[1, 1]) / sum(B.Fin_c);
    Vexact = B.Fin_c[1] / (B.k_r[1] * B.Cin_c[1]) * ((1 + eps) * log(1 / (1 - B.X_r[1])) - eps * B.X_r[1]);
    dV = abs(B.V - Vexact) / Vexact;
    assert(S1.xvap > 1 - 1e-12, "The feed was meant to be vapour");
    assert(dV < rtol, "PFR volume differs from the first-order design equation: V = " + String(B.V) + " vs " + String(Vexact));
  end VapourFirstOrder;
end PFRChecks;
