within OMChemSim.Files.ThermodynamicFunctions;

  function LiqCpId "Function to compute Liquid Specific Heat at given temperature"
    extends Modelica.Icons.Function;
    input Real LiqCp[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    input Real Tc(unit = "K") = 0 "Critical temperature, from chemsep database; 0: not given";
    input Real VapCp[6] = zeros(6) "Ideal gas heat capacity coefficients, from chemsep database";
    input Real LiqCpT[2](each unit = "K") = {0, 0} "Fitted range of the coefficients, from chemsep database; {0, 0}: no limits";
    output Real Cpliq(unit = "kJ/(kmol.K)") "Specific heat of liquid";
  protected
    Real Tfit(unit = "K") "Temperature, limited to the fitted range";
  algorithm
// Outside the fitted range the value at its end is kept: many correlations grow without limit there
    Tfit := if LiqCpT[2] > 0 then min(max(T, LiqCpT[1]), LiqCpT[2]) else T;
// A component without usable data (none, or an unimplemented form) gets 0
    if Tc > 0 and T >= Tc then
// Dissolved gas: no liquid data. The ideal gas value is also
// the slope of the liquid enthalpy HLiqId there, whose heat of vaporization is 0 from Tc on
      Cpliq := OMChemSim.Files.ThermodynamicFunctions.VapCpId(VapCp, T);
    elseif OMChemSim.Files.ThermodynamicFunctions.CorrelationAvailable(LiqCp, Tc > 0) then
      Cpliq := OMChemSim.Files.ThermodynamicFunctions.Correlation(LiqCp, Tfit, Tc) / 1000;
    else
      Cpliq := 0;
    end if;
    annotation(
      Documentation(info = "<html><head></head><body><p>Heat capacity of a pure liquid.</p><ul><li>Outside the temperature range in which the coefficients were fitted (LiqCpT), the value at the end of the range is used.</li><li>From the critical temperature on, the value of the ideal gas is used.</li><li>A component without data gets 0.</li></ul><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end LiqCpId;
