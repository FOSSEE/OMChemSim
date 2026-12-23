package EquilibriumConstantChecks "How the equilibrium constant is given (KSpec): temperature function, and the deprecated text option Rmode"
  extends Modelica.Icons.ExamplesPackage;

  model TemperatureFunction "EquilibriumChecks.LiquidActivity with K from the temperature function: A = {ln 4, 0, 0, 0} and B = {1, 0, 0, 0} give ln K = ln 4, so its checks (x_EtOAc = 1/3) must still hold"
    extends EquilibriumChecks.LiquidActivity(B1(KSpec = Simulator.Types.EquilibriumConstantSpec.TemperatureFunction, A = {{log(4), 0, 0, 0}}, B = {{1, 0, 0, 0}}));
  end TemperatureFunction;

  model OldTextOption "EquilibriumChecks.LiquidActivity with KSpec = TemperatureFunction (default A and B give K = e) but the deprecated Rmode = \"ConstantK\": its checks hold only if the text option wins and K = Kg = 4"
    extends EquilibriumChecks.LiquidActivity(B1(KSpec = Simulator.Types.EquilibriumConstantSpec.TemperatureFunction, Rmode = "ConstantK"));
  end OldTextOption;

  model MisspeltTextOption "Rmode = \"Constant\": left the reaction without its equilibrium-constant equations before (\"too few equations\"); must now be rejected"
    extends EquilibriumChecks.LiquidActivity(B1(Rmode = "Constant"));
  end MisspeltTextOption;
end EquilibriumConstantChecks;
