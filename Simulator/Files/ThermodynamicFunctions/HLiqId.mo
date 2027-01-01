within Simulator.Files.ThermodynamicFunctions;

  function HLiqId "Function to compute the Enthalpy of Ideal Liquid"
    extends Modelica.Icons.Function;
    input Real SH(unit = "J/kmol") "from chemsep database std. Heat of formation";
    input Real VapCp[6] "from chemsep database";
    input Real HOV[6] "from chemsep database";
    input Real Tc "critical temp, from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Hliq(unit = "kJ/kmol") "Molar Enthalpy";
  algorithm
    Hliq := HVapId(SH, VapCp, HOV, Tc, T) - ThermodynamicFunctions.HV(HOV, Tc, T);
    annotation(
      Documentation(info = "<html><head></head><body><p>Enthalpy of an ideal liquid: that of the ideal gas (<a href=\"modelica://Simulator.Files.ThermodynamicFunctions.HVapId\">HVapId</a>) minus the heat of vaporization (<a href=\"modelica://Simulator.Files.ThermodynamicFunctions.HV\">HV</a>) at the same temperature. It is relative to the ideal gas at 298.15 K and does not include the heat of formation.</p></body></html>"));
  end HLiqId;
