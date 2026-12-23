package HeatDutyChecks "OperatingMode = HeatDuty in each reactor: with the heat duty of an isothermal or outlet-temperature run, the reactor must reproduce that run's outlet temperature"
  extends Modelica.Icons.ExamplesPackage;

  model CSTR "CSTR example 2 (outlet temperature 360 K) with its heat duty specified instead"
    extends Simulator.Examples.CSTR.CSTRSimulation_Ex2(B1(OperatingMode = Simulator.Types.ReactorMode.HeatDuty));
  equation
    B1.Q = -89377.119099;
    assert(abs(B1.Tout - 360) < 1e-4, "CSTR with the heat duty of the 360 K run: Tout = " + String(B1.Tout) + " K");
  end CSTR;

  model ConversionReactor "Conversion reactor example (isothermal, 300 K) with its heat duty specified instead"
    extends Simulator.Examples.ConversionReactor.ConvReactSimulation(B1(OperatingMode = Simulator.Types.ReactorMode.HeatDuty));
  equation
    B1.energy.Q = -392659.186805;
    assert(abs(B1.Tout - 300) < 1e-4, "Conversion reactor with the heat duty of the isothermal run: Tout = " + String(B1.Tout) + " K");
  end ConversionReactor;

  model EquilibriumReactor "EquilibriumChecks.LiquidActivity (isothermal, 343.15 K) with its heat duty specified instead"
    extends EquilibriumChecks.LiquidActivity(B1(OperatingMode = Simulator.Types.ReactorMode.HeatDuty));
  equation
    B1.Q = -99622.2263583;
    assert(abs(B1.Tout - 343.15) < 1e-4, "Equilibrium reactor with the heat duty of the isothermal run: Tout = " + String(B1.Tout) + " K");
  end EquilibriumReactor;

  model PFR "PFRChecks.LiquidFirstOrder (isothermal, 300 K) with its heat duty specified instead"
    extends PFRChecks.LiquidFirstOrder(B(OperatingMode = Simulator.Types.ReactorMode.HeatDuty));
  equation
    B.Q = -950013.754134;
    assert(abs(B.Tout - 300) < 1e-4, "PFR with the heat duty of the isothermal run: Tout = " + String(B.Tout) + " K");
  end PFR;
end HeatDutyChecks;
