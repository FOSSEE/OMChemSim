within Simulator.Files.ThermodynamicFunctions;

  function LiqCpId "Function to compute Liquid Specific Heat at given temperature"
    extends Modelica.Icons.Function;
    input Real LiqCp[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    input Real Tc(unit = "K") = 0 "Critical temperature, from chemsep database; 0: not given";
    input Real VapCp[6] = zeros(6) "Ideal gas heat capacity coefficients, from chemsep database";
    output Real Cpliq(unit = "kJ/(kmol.K)") "Specific heat of liquid";
  algorithm
// A component without usable data (none, or an unimplemented form) gets 0
    if Tc > 0 and T >= Tc then
// Dissolved gas: the liquid correlations end below Tc and grow without limit above it. The ideal gas value is also
// the slope of the liquid enthalpy HLiqId there, whose heat of vaporization is 0 from Tc on
      Cpliq := Simulator.Files.ThermodynamicFunctions.VapCpId(VapCp, T);
    elseif Simulator.Files.ThermodynamicFunctions.CorrelationAvailable(LiqCp, Tc > 0) then
      Cpliq := Simulator.Files.ThermodynamicFunctions.Correlation(LiqCp, T, Tc) / 1000;
    else
      Cpliq := 0;
    end if;
  end LiqCpId;
