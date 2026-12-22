package ReactorModeChecks "Checks for the reactors' operating mode option: each deprecated text option must still select its mode, and a misspelt one must be rejected"
  model CSTROldTextOption "CSTR example 1 with OperatingMode = Adiabatic but the deprecated Mode = \"Define_Out_Temperature\": the text option must win, outlet at Tdef = 350 K"
    extends Simulator.Examples.CSTR.CSTRSimulation_Ex1(B1(OperatingMode = Simulator.Types.ReactorMode.Adiabatic, Mode = "Define_Out_Temperature"));
  equation
    assert(abs(B1.Tout - 350) < 1e-9, "CSTR: Mode = \"Define_Out_Temperature\" did not fix the outlet at 350 K");
  end CSTROldTextOption;

  model CSTRMisspeltTextOption "CSTR with Mode = \"Define_Out_Temp\": must be rejected"
    extends Simulator.Examples.CSTR.CSTRSimulation_Ex1(B1(Mode = "Define_Out_Temp"));
  end CSTRMisspeltTextOption;

  model ConversionOldTextOption "Conversion reactor example with OperatingMode = Adiabatic but the deprecated CalcMode = \"Isothermal\": the text option must win, outlet at the inlet temperature"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(OperatingMode = Simulator.Types.ReactorMode.Adiabatic, CalcMode = "Isothermal"));
  equation
    assert(abs(B1.Tout - B1.Tin) < 1e-9, "Conversion reactor: CalcMode = \"Isothermal\" did not keep the outlet at the inlet temperature");
  end ConversionOldTextOption;

  model ConversionMisspeltTextOption "Conversion reactor with CalcMode = \"isothermal\": must be rejected"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(CalcMode = "isothermal"));
  end ConversionMisspeltTextOption;

  model PFROldTextOption "PFR example with OperatingMode = Isothermal but the deprecated Mode = \"Define Outlet Temperature\" (the PFR's own spelling) and Tdef = 365 K: the text option must win, outlet at 365 K"
    extends Simulator.Examples.PFR.PFRSimulation(B1(OperatingMode = Simulator.Types.ReactorMode.Isothermal, Mode = "Define Outlet Temperature", Tdef = 365));
  equation
    assert(abs(B1.Tout - 365) < 1e-9, "PFR: Mode = \"Define Outlet Temperature\" did not fix the outlet at 365 K");
  end PFROldTextOption;

  model PFRMisspeltTextOption "PFR with Mode = \"Adiabtic\": was silently adiabatic before; must now be rejected"
    extends Simulator.Examples.PFR.PFRSimulation(B1(Mode = "Adiabtic"));
  end PFRMisspeltTextOption;

  model EquilibriumOldTextOption "EquilibriumChecks.LiquidPartialPressureTout with OperatingMode = Isothermal but the deprecated Mode = \"OutletTemperature\": its equilibrium assertions hold only if the outlet is at Tdef"
    extends EquilibriumChecks.LiquidPartialPressureTout(B1(OperatingMode = Simulator.Types.ReactorMode.Isothermal, Mode = "OutletTemperature"));
  end EquilibriumOldTextOption;

  model EquilibriumMisspeltTextOption "Equilibrium reactor with Mode = \"Adiabtic\": was silently adiabatic before; must now be rejected"
    extends EquilibriumChecks.LiquidPartialPressureTout(B1(Mode = "Adiabtic"));
  end EquilibriumMisspeltTextOption;
end ReactorModeChecks;
