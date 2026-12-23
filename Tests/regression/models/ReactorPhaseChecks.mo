package ReactorPhaseChecks "Reacting phase and basis of the PFR and the equilibrium reactor: deprecated text options (Phase, Basis) and the checks on them"
  extends Modelica.Icons.ExamplesPackage;

  model PFROldTextOptions "PFRChecks.LiquidSecondOrder with ReactingPhase = Vapour and RateBasis = MassFraction but the deprecated Phase = \"Liquid\" and Basis = \"Molar Concentration\": its closed-form design checks hold only if the text options win"
    extends PFRChecks.LiquidSecondOrder(B(ReactingPhase = Simulator.Types.ReactionPhase.Vapour, RateBasis = Simulator.Types.KineticBasis.MassFraction, Phase = "Liquid", Basis = "Molar Concentration"));
  end PFROldTextOptions;

  model PFRMisspeltPhase "PFR with Phase = \"liquid\": was silently a vapour-phase reaction before; must now be rejected"
    extends PFRChecks.LiquidSecondOrder(B(Phase = "liquid"));
  end PFRMisspeltPhase;

  model PFRMisspeltBasis "PFR with Basis = \"Molar concentration\": was silently a mass-fraction rate law before; must now be rejected"
    extends PFRChecks.LiquidSecondOrder(B(Basis = "Molar concentration"));
  end PFRMisspeltBasis;

  model EquilibriumOldTextOptions "EquilibriumChecks.LiquidPartialPressureTout with ReactingPhase = Vapour and KBasis = Activity but the deprecated Phase = \"Liquid\" and Basis = \"PartialPressure\": its equilibrium checks hold only if the text options win"
    extends EquilibriumChecks.LiquidPartialPressureTout(B1(ReactingPhase = Simulator.Types.ReactionPhase.Vapour, KBasis = Simulator.Types.EquilibriumBasis.Activity, Phase = "Liquid", Basis = "PartialPressure"));
  end EquilibriumOldTextOptions;

  model EquilibriumMisspeltBasis "Equilibrium reactor with Basis = \"Mole Fraction\": was silently a partial-pressure K before; must now be rejected"
    extends EquilibriumChecks.LiquidPartialPressureTout(B1(Basis = "Mole Fraction"));
  end EquilibriumMisspeltBasis;

  model EquilibriumOldMixtureText "Equilibrium reactor with Phase = \"Mixture\": was silently a liquid-phase reaction before; must now be rejected"
    extends EquilibriumChecks.LiquidPartialPressureTout(B1(Phase = "Mixture"));
  end EquilibriumOldMixtureText;

  model EquilibriumMixturePhase "Equilibrium reactor with ReactingPhase = Mixture: not supported, must be rejected"
    extends EquilibriumChecks.LiquidPartialPressureTout(B1(ReactingPhase = Simulator.Types.ReactionPhase.Mixture));
  end EquilibriumMixturePhase;
end ReactorPhaseChecks;
