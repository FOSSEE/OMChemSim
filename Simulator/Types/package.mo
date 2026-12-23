within Simulator;

package Types "Choices for the options of unit operations (enumerations)"
  extends Modelica.Icons.TypesPackage;

  type OutletPressure = enumeration(
      InletMinimum "Minimum of the inlet pressures",
      InletAverage "Average of the inlet pressures",
      InletMaximum "Maximum of the inlet pressures") "How the outlet pressure of a mixer is calculated";

  type SplitSpec = enumeration(
      SplitRatio "Split ratio: fraction of the inlet flow going to each outlet",
      MolarFlow "Molar flow of each outlet, mol/s",
      MassFlow "Mass flow of each outlet, g/s") "What the specification values of a splitter give";

  type CondenserType = enumeration(
      Total "Total condenser: all the overhead vapour is condensed, the distillate is liquid",
      Partial "Partial condenser: the distillate is vapour in equilibrium with the reflux") "Type of condenser of a distillation or shortcut column";

  type ReactorMode = enumeration(
      Isothermal "Isothermal: the outlet leaves at the inlet temperature",
      OutletTemperature "Outlet temperature: the outlet leaves at the given temperature Tdef",
      Adiabatic "Adiabatic: no heat is exchanged (Q = 0)") "Thermal mode of operation of a reactor";

  type ReactionPhase = enumeration(
      Mixture "Mixture: the reaction takes place in the whole stream",
      Liquid "Liquid: the reaction takes place in the liquid phase",
      Vapour "Vapour: the reaction takes place in the vapour phase") "Phase in which a reaction takes place";

  type KineticBasis = enumeration(
      MolarConcentration "Molar concentration",
      MassConcentration "Mass concentration",
      MoleFraction "Mole fractions",
      MassFraction "Mass fractions") "Basis of the concentrations in a kinetic rate law";

  type EquilibriumBasis = enumeration(
      MoleFraction "Mole fraction: K in terms of mole fractions",
      Activity "Activity: K in terms of activities (ideal: y P / 1 atm for a vapour, x for a liquid)",
      PartialPressure "Partial pressure: K in terms of partial pressures in Pa") "Basis of an equilibrium constant";

  annotation(
    Documentation(info = "<html><head></head><body><p>Enumerations for the options of the unit operations. An option declared with one of these types shows as a drop-down list in OMEdit, and a misspelt value is a compile-time error (\"not found\") instead of a model that silently takes a different branch or fails with \"too few equations\".</p><p>Options are being moved from text (<code>parameter String</code>) to these types one unit operation at a time. During version 2.x the old text option of a converted unit still works; it is removed in version 3.0.</p><p><b>Deprecated options to remove before version 3.0</b> (each is on its unit\'s \"Deprecated\" tab in OMEdit; remove the parameter, its translation into the enumeration and its assert, and the corresponding MixerChecks-style tests):</p><ul><li>Mixer.outPress (replaced by Mixer.PressureCalc)</li><li>Splitter.CalcType (replaced by Splitter.SplitCalc)</li><li>ShortcutColumn.Ctype, DistCol.Ctype and Cond.Ctype (replaced by CondType)</li><li>CSTR.Mode, PFR.Mode, EquilibriumReactor.Mode and ConversionReactor.CalcMode (replaced by OperatingMode)</li><li>CSTR.Phase (numeric 1/2/3, replaced by ReactingPhase); PFR.Phase and PFR.Basis (replaced by ReactingPhase and RateBasis); EquilibriumReactor.Phase and EquilibriumReactor.Basis (replaced by ReactingPhase and KBasis)</li></ul></body></html>"));
end Types;
