within OMChemSim;

package Types "Choices for the options of unit operations (enumerations)"
  extends Modelica.Icons.TypesPackage;

  type ThermalSpec = enumeration(
      Equation "Given by an equation in the model, or through the energy stream",
      OutletTemperature "Outlet temperature",
      TemperatureChange "Temperature increase (heater) or temperature drop (cooler)",
      HeatDuty "Heat added (heater) or heat removed (cooler)",
      VapourFraction "Vapour mole fraction of the outlet") "Which value fixes the outlet of a heater or cooler";

  type ValveSpec = enumeration(
      Equation "Given by an equation in the model",
      OutletPressure "Outlet pressure",
      PressureDrop "Pressure drop") "Which value fixes the outlet pressure of a valve";

  type OrificeTaps = enumeration(
      Corner "Corner taps: directly at the plate",
      Flange "Flange taps: 25.4 mm (1 inch) before and behind the plate",
      Radius "D and D/2 taps: one pipe diameter before and half a diameter behind the plate") "Position of the pressure taps of an orifice plate";

  type PressureChangerSpec = enumeration(
      Equation "Given by an equation in the model, or through the energy stream",
      OutletPressure "Outlet pressure",
      PressureChange "Pressure increase (pump, compressor) or pressure drop (expander)",
      Power "Power required (pump, compressor) or generated (expander)") "Which value fixes the outlet of a pump, compressor or expander";

  type FlashSpec = enumeration(
      PT "Pressure and temperature",
      PVF "Pressure and vapour mole fraction",
      TVF "Temperature and vapour mole fraction") "Which two quantities fix the state of a feed stream";

  type FlowBasis = enumeration(
      Molar "Molar flow, mol/s",
      Mass "Mass flow, g/s",
      ComponentMolar "Molar flow of each component, mol/s",
      ComponentMass "Mass flow of each component, g/s") "How the flow of a feed stream is given; the flows of the components also give the composition";

  type FractionBasis = enumeration(
      Mole "Mole fractions",
      Mass "Mass fractions") "How the composition of a feed stream is given";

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

  type SideDrawPhase = enumeration(
    Liquid "Liquid leaving the stage",
    Vapour "Vapour leaving the stage") "Side draw of a distillation column";

  type ReactorMode = enumeration(
      Isothermal "Isothermal: the outlet leaves at the inlet temperature",
      OutletTemperature "Outlet temperature: the outlet leaves at the given temperature Tdef",
      Adiabatic "Adiabatic: no heat is exchanged (Q = 0)",
      HeatDuty "Heat duty: the heat added Q is specified (an equation for Q, or through the energy stream) and the outlet temperature is calculated") "Thermal mode of operation of a reactor";

  type AxialScheme = enumeration(
      Upwind "Upwind: each cell's rate at its outlet (stirred tanks in series); robust, the error falls as 1/N",
      Trapezoidal "Trapezoidal: the average of the rates at each cell's inlet and outlet; the error falls as 1/N^2, but the profile can oscillate when a cell converts most of its feed") "Rate scheme of a discretised reactor";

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

  type EquilibriumConstantSpec = enumeration(
      Constant "Constant: K = Kg",
      TemperatureFunction "Temperature function: ln K = (A1 + A2 T + A3 T^2 + A4 ln T)/(B1 + B2 T + B3 T^2 + B4 ln T)") "How the equilibrium constant of a reaction is given";

  type SeparationSpec = enumeration(
      MolarFlow "Molar flow: SepVal_c is the component's molar flow in the specified outlet (mol/s)",
      MassFlow "Mass flow: SepVal_c is the component's mass flow in the specified outlet (g/s)",
      InletMolarPercent "Percent of inlet molar flow: SepVal_c is the percentage of the component's inlet molar flow that goes to the specified outlet",
      InletMassPercent "Percent of inlet mass flow: SepVal_c is the percentage of the component's inlet mass flow that goes to the specified outlet") "How the separation of a component is specified in the compound separator";

  type FlowArrangement = enumeration(
      CounterCurrent "Counter-current: the hot and cold fluids flow in opposite directions",
      CoCurrent "Co-current: the hot and cold fluids flow in the same direction") "Flow arrangement of a heat exchanger";

  type ExchangerCalc = enumeration(
      TwoValues "Two values are given in the equation section, such as U and A; the others are calculated",
      Design "The heat transfer coefficient and the area are calculated from the shell and tube geometry") "How a heat exchanger is specified";

  type TubeSideFluid = enumeration(
      Cold "Cold fluid in the tubes, hot fluid in the shell",
      Hot "Hot fluid in the tubes, cold fluid in the shell") "Fluid on the tube side of a shell and tube heat exchanger";

  type TubeLayout = enumeration(
      Triangle "Triangular pitch (30 degrees)",
      RotatedTriangle "Rotated triangular pitch (60 degrees)",
      Square "Square pitch (90 degrees)",
      RotatedSquare "Rotated square pitch (45 degrees)") "Tube layout of a shell and tube heat exchanger";

  annotation(
    Documentation(info = "<html><head></head><body><p>Enumerations for the options of the unit operations. An option declared with one of these types shows as a drop-down list in OMEdit, and a misspelt value is a compile-time error (\"not found\") instead of a model that silently takes a different branch or fails with \"too few equations\".</p><p>Options are being moved from text (<code>parameter String</code>) to these types one unit operation at a time. During version 2.x the old text option of a converted unit still works; it is removed in version 3.0.</p><p><b>Deprecated options to remove before version 3.0</b> (each is on its unit\'s \"Deprecated\" tab in OMEdit; remove the parameter, its translation into the enumeration and its assert, and the corresponding MixerChecks-style tests):</p><ul><li>Mixer.outPress (replaced by Mixer.PressureCalc)</li><li>Splitter.CalcType (replaced by Splitter.SplitCalc)</li><li>ShortcutColumn.Ctype, DistCol.Ctype and Cond.Ctype (replaced by CondType)</li><li>CSTR.Mode, PFR.Mode, EquilibriumReactor.Mode and ConversionReactor.CalcMode (replaced by OperatingMode)</li><li>CSTR.Phase (numeric 1/2/3, replaced by ReactingPhase); PFR.Phase and PFR.Basis (replaced by ReactingPhase and RateBasis); EquilibriumReactor.Phase and EquilibriumReactor.Basis (replaced by ReactingPhase and KBasis)</li><li>EquilibriumReaction.Rmode (replaced by KSpec)</li><li>The functions PFR.PerformancePFR and PFR.Integral (replaced by PFR.DesignVolume and PFR.DesignIntegrand)</li><li>CompoundSeparator.SepFact_c (replaced by SepSpec_c)</li><li>HeatExchanger.Mode, HeatExchanger.Case, HeatExchanger.Layout and HeatExchanger.Cmode (replaced by FlowDirection, TubeFluid, TubePattern and CalcMode)</li></ul></body></html>"));
end Types;
