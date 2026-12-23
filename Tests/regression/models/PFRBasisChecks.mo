package PFRBasisChecks "PFR volume in each rate basis (molar and mass concentration, mole and mass fraction), with the change in volumetric flow along the reactor, against independent checks: a separate Simpson integration of the design equation and, for first-order rates, the closed-form volume"
  extends Modelica.Icons.ExamplesPackage;

  function SimpsonVolume "Independent check: composite Simpson integration of V = F_A0 * integral of dX/(-r_A), with each basis written from its definition"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real nu[Nc] "Stoichiometric coefficients; component 1 is the base component A";
    input Real DO[Nc] "Orders of the reaction";
    input Real F0[Nc](each unit = "mol/s") "Inlet molar flows of the reacting phase";
    input Real v[Nc](each unit = "m3/mol") "Molar volume of each component in the reacting phase: Q = sum(F_i*v_i)";
    input Real MW[Nc](each unit = "kg/kmol");
    input Simulator.Types.KineticBasis basis;
    input Real k;
    input Real X "Conversion of A";
    input Integer N = 2000 "Number of intervals (even)";
    output Real V(unit = "m3");
  protected
    Real h, u, r, w, Q;
    Real F[Nc], b[Nc];
  algorithm
    h := X / N;
    V := 0;
    for j in 0:N loop
      u := j * h;
      F := F0 + nu / abs(nu[1]) * F0[1] * u;
      Q := sum(F .* v);
      if basis == Simulator.Types.KineticBasis.MolarConcentration then
        b := F / Q;
      elseif basis == Simulator.Types.KineticBasis.MassConcentration then
        b := F .* MW / 1000 / Q;
      elseif basis == Simulator.Types.KineticBasis.MoleFraction then
        b := F / sum(F);
      else
        b := F .* MW / sum(F .* MW);
      end if;
      r := k;
      for i in 1:Nc loop
        if DO[i] <> 0 then
          r := r * b[i] ^ DO[i];
        end if;
      end for;
      w := if j == 0 or j == N then 1 elseif mod(j, 2) == 1 then 4 else 2;
      V := V + w * F0[1] / r;
    end for;
    V := V * h / 3;
  end SimpsonVolume;

  partial model Case "Feed, isothermal PFR (component 1 is the base component, first order in it unless DO says otherwise) and the checks of its volume"
    extends Modelica.Icons.Example;
    parameter Integer Nc;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
    parameter Real nu[Nc] "Stoichiometric coefficients";
    parameter Real DO[Nc] "Orders of the reaction";
    parameter Simulator.Types.KineticBasis basis;
    parameter Simulator.Types.ReactionPhase phase;
    parameter Real k "Rate constant: -r_A in mol/(m3.s) = k * product of b_i^DO_i";
    parameter Real X = 0.5 "Conversion of the base component";
    parameter Real T(unit = "K");
    parameter Real P(unit = "Pa") = 1e5;
    parameter Real F(unit = "mol/s");
    parameter Real z[Nc] "Feed mole fractions";
    parameter Boolean firstOrder = true "Rate first order in the base component only: check against the closed form too";
    parameter Real rtol = 1e-6 "Relative tolerance of the checks";
    final parameter Integer ip = if phase == Simulator.Types.ReactionPhase.Mixture then 1 elseif phase == Simulator.Types.ReactionPhase.Liquid then 2 else 3 "Phase index of the reacting phase";
    Simulator.UnitOperations.PFR.PFR B(C = C, Nc = Nc, Nr = 1, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Pdel = 0, Tdef = T, ReactingPhase = phase, RateBasis = basis, BC_r = {1}, Coef_cr = transpose({nu}), DO_cr = transpose({DO}), Af_r = {k}, Ef_r = {0});
    Simulator.Examples.PFR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Simulator.Streams.EnergyStream E;
    Real F0[Nc](each unit = "mol/s") "Inlet molar flows of the reacting phase, from the feed stream";
    Real Q(unit = "m3/s") "Inlet volumetric flow of the reacting phase";
    Real v[Nc](each unit = "m3/mol") "Molar volume of each component in the reacting phase: ideal gas, or a liquid whose component volumes add";
    Real eps "Fractional change in volumetric flow at complete conversion of the base component";
    Real Vsimpson(unit = "m3") "Volume from the independent Simpson integration";
    Real Vclosed(unit = "m3") "Closed-form volume for a first-order rate (equal to Vsimpson otherwise)";
  protected
    final parameter Real delta = sum(nu) / abs(nu[1]) "Change in moles per mole of A converted";
    final parameter Real L = log(1 / (1 - X));
  equation
    connect(E.Out, B.En);
    connect(S1.Out, B.In);
    connect(B.Out, S2.In);
    S1.x_pc[1, :] = z;
    S1.P = P;
    S1.T = T;
    S1.F_p[1] = F;
    B.X_r[1] = X;
    F0 = S1.F_pc[ip, :];
    Q = B.Fv_p[ip];
    v = if ip == 3 or ip == 1 and S1.xvap > 0.5 then fill(Q / sum(F0), Nc) else C[:].MW ./ (1000 * B.rholiq_c);
    eps = F0[1] * sum(nu .* v) / abs(nu[1]) / Q;
    Vsimpson = SimpsonVolume(Nc, nu, DO, F0, v, C[:].MW, basis, k, X);
    if not firstOrder then
      Vclosed = Vsimpson;
    elseif basis == Simulator.Types.KineticBasis.MolarConcentration then
      Vclosed = Q / k * ((1 + eps) * L - eps * X);
    elseif basis == Simulator.Types.KineticBasis.MassConcentration then
      Vclosed = 1000 * Q / (k * C[1].MW) * ((1 + eps) * L - eps * X);
    elseif basis == Simulator.Types.KineticBasis.MoleFraction then
      Vclosed = ((sum(F0) + delta * F0[1]) * L - delta * F0[1] * X) / k;
    else
      Vclosed = sum(F0 .* C[:].MW) / (k * C[1].MW) * L;
    end if;
    assert(abs(sum(F0 .* v) - Q) < 1e-9 * Q, "The molar volumes do not add up to the inlet volumetric flow");
    assert(abs(B.V - Vsimpson) < rtol * Vsimpson, "PFR volume " + String(B.V) + " m3 differs from the independent integration " + String(Vsimpson) + " m3");
    assert(abs(B.V - Vclosed) < rtol * Vclosed, "PFR volume " + String(B.V) + " m3 differs from the closed form " + String(Vclosed) + " m3");
  end Case;

  partial model EOHydration "Ethylene oxide + water -> ethylene glycol, liquid feed at 300 K and 1 bar, 100 mol/s with 20 % ethylene oxide, conversion 0.5"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethyleneoxide eth;
    parameter data.Water wat;
    parameter data.Ethyleneglycol eg;
    extends Case(Nc = 3, C = {eth, wat, eg}, nu = {-1, -1, 1}, DO = {1, 0, 0}, T = 300, F = 100, z = {0.2, 0.8, 0});
  equation
    assert(S1.xvap < 1e-12, "The feed was meant to be liquid");
  end EOHydration;

  partial model Isomerisation "n-butane -> isobutane in nitrogen, vapour feed at 400 K and 1 bar, 10 mol/s with 50 % n-butane, conversion 0.5 (no change in moles)"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Nbutane nb;
    parameter data.Isobutane ib;
    parameter data.Nitrogen n2;
    extends Case(Nc = 3, C = {nb, ib, n2}, nu = {-1, 1, 0}, DO = {1, 0, 0}, T = 400, F = 10, z = {0.5, 0, 0.5}, phase = Simulator.Types.ReactionPhase.Vapour);
  equation
    assert(S1.xvap > 1 - 1e-12, "The feed was meant to be vapour");
  end Isomerisation;

  partial model EthaneCracking "Ethane -> ethylene + hydrogen in nitrogen, vapour feed at 1000 K and 1 bar, 10 mol/s with 50 % ethane, conversion 0.5 (moles increase)"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane et;
    parameter data.Ethylene ey;
    parameter data.Hydrogen h2;
    parameter data.Nitrogen n2;
    extends Case(Nc = 4, C = {et, ey, h2, n2}, nu = {-1, 1, 1, 0}, DO = {1, 0, 0, 0}, T = 1000, F = 10, z = {0.5, 0, 0, 0.5}, phase = Simulator.Types.ReactionPhase.Vapour);
  equation
    assert(S1.xvap > 1 - 1e-12, "The feed was meant to be vapour");
  end EthaneCracking;

  // Liquid phase, first order in ethylene oxide
  model LiquidMolarConc "Liquid, first order, molar concentration (k in 1/s)"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MolarConcentration, k = 1e-3);
  end LiquidMolarConc;

  model LiquidMassConc "Liquid, first order, mass concentration (k in mol/(kg.s))"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MassConcentration, k = 1e-2);
  end LiquidMassConc;

  model LiquidMoleFrac "Liquid, first order, mole fraction (k in mol/(m3.s)); the moles decrease, which the old formula ignored"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MoleFraction, k = 10);
  end LiquidMoleFrac;

  model LiquidMassFrac "Liquid, first order, mass fraction (k in mol/(m3.s))"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MassFraction, k = 10);
  end LiquidMassFrac;

  // Liquid phase, first order in ethylene oxide and in water: each component's own molecular weight matters
  model LiquidMolarConc2 "Liquid, first order in EO and in water, molar concentration"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MolarConcentration, DO = {1, 1, 0}, k = 1e-7, firstOrder = false);
  end LiquidMolarConc2;

  model LiquidMassConc2 "Liquid, first order in EO and in water, mass concentration"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MassConcentration, DO = {1, 1, 0}, k = 1e-4, firstOrder = false);
  end LiquidMassConc2;

  model LiquidMoleFrac2 "Liquid, first order in EO and in water, mole fraction"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MoleFraction, DO = {1, 1, 0}, k = 10, firstOrder = false);
  end LiquidMoleFrac2;

  model LiquidMassFrac2 "Liquid, first order in EO and in water, mass fraction"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Liquid, basis = Simulator.Types.KineticBasis.MassFraction, DO = {1, 1, 0}, k = 10, firstOrder = false);
  end LiquidMassFrac2;

  // Mixture phase with an all-liquid feed: must give the same volumes as the liquid phase
  model MixtureMassConc "Mixture phase, liquid feed, first order, mass concentration"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Mixture, basis = Simulator.Types.KineticBasis.MassConcentration, k = 1e-2);
  end MixtureMassConc;

  model MixtureMoleFrac "Mixture phase, liquid feed, first order, mole fraction"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Mixture, basis = Simulator.Types.KineticBasis.MoleFraction, k = 10);
  end MixtureMoleFrac;

  model MixtureMassFrac "Mixture phase, liquid feed, first order, mass fraction"
    extends EOHydration(phase = Simulator.Types.ReactionPhase.Mixture, basis = Simulator.Types.KineticBasis.MassFraction, k = 10);
  end MixtureMassFrac;

  // Vapour phase, no change in moles: every basis is exact
  model VapourMolarConc "Vapour, first order, molar concentration"
    extends Isomerisation(basis = Simulator.Types.KineticBasis.MolarConcentration, k = 0.1);
  end VapourMolarConc;

  model VapourMassConc "Vapour, first order, mass concentration"
    extends Isomerisation(basis = Simulator.Types.KineticBasis.MassConcentration, k = 1);
  end VapourMassConc;

  model VapourMoleFrac "Vapour, first order, mole fraction"
    extends Isomerisation(basis = Simulator.Types.KineticBasis.MoleFraction, k = 1);
  end VapourMoleFrac;

  model VapourMassFrac "Vapour, first order, mass fraction"
    extends Isomerisation(basis = Simulator.Types.KineticBasis.MassFraction, k = 1);
  end VapourMassFrac;

  // Vapour phase, moles increase: the gas expands along the reactor
  model CrackingMolarConc "Vapour, moles increase, first order, molar concentration: the concentrations fall as the gas expands"
    extends EthaneCracking(basis = Simulator.Types.KineticBasis.MolarConcentration, k = 0.1);
  end CrackingMolarConc;

  model CrackingMassConc "Vapour, moles increase, first order, mass concentration"
    extends EthaneCracking(basis = Simulator.Types.KineticBasis.MassConcentration, k = 1);
  end CrackingMassConc;

  model CrackingMoleFrac "Vapour, moles increase, first order, mole fraction"
    extends EthaneCracking(basis = Simulator.Types.KineticBasis.MoleFraction, k = 1);
  end CrackingMoleFrac;

  model CrackingMassFrac "Vapour, moles increase, first order, mass fraction"
    extends EthaneCracking(basis = Simulator.Types.KineticBasis.MassFraction, k = 1);
  end CrackingMassFrac;
end PFRBasisChecks;
