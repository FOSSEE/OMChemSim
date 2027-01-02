within OMChemSim.Files.ThermodynamicFunctions;

function PoyntingExponent "V / RT of a liquid component, for the Poynting correction"
  extends Modelica.Icons.Function;
  input Real LiqDen[6] "Liquid density correlation from the ChemSep database";
  input Real Tc(unit = "K") "Critical temperature";
  input Real T(unit = "K");
  output Real cpoy(unit = "1/Pa");
protected
  Real w "1 below 0.98 Tc, 0 above 1.02 Tc";
algorithm
//A dissolved gas has no vapour pressure to correct. DWSIM changes its liquid fugacity between the same two temperatures
  w := max(0, min(1, (1.02 - T / Tc) / 0.04));
  cpoy := if w > 0 then w / (LiquidDensity(LiqDen, Tc, T) * Modelica.Constants.R * T) else 0;
  annotation(
    Documentation(info = "<html><head></head><body><p>V<sub>i</sub>/RT with the molar volume of the saturated liquid at T. It goes to zero between 0.98 and 1.02 of the critical temperature.</p></body></html>"));
end PoyntingExponent;
