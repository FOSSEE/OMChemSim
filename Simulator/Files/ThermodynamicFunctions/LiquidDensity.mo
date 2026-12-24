within Simulator.Files.ThermodynamicFunctions;

function LiquidDensity "Molar density of a component in a liquid, also above its critical temperature (dissolved gas)"
  extends Modelica.Icons.Function;
  input Real LiqDen[6] "Liquid density correlation from the ChemSep database";
  input Real Tc(unit = "K") "Critical temperature";
  input Real T(unit = "K") "Temperature";
  output Real rho(unit = "mol/m3") "Molar density";
protected
  Real Tmax "Highest temperature at which the correlation is used";
algorithm
//Equation 105 has a critical temperature of its own (LiqDen[4]) and is undefined above it. For some compounds it is
//lower than Tc
  Tmax := 0.999 * (if integer(LiqDen[1] + 0.5) == 105 then min(Tc, LiqDen[4]) else Tc);
  rho := Simulator.Files.ThermodynamicFunctions.Correlation(LiqDen, min(T, Tmax), Tc) * 1000;
  annotation(
    Documentation(info = "<html><head></head><body><p>Saturated liquid molar density from the ChemSep correlation. Above 0.999 of the critical temperature, where a pure liquid no longer exists, the density is held at its value there, so a gas dissolved in a liquid keeps a liquid-like volume and the density has no jump.</p><p>Use this function for the density of a liquid. <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Dens\">Dens</a> changes to the ideal gas density at the critical temperature instead: for a dissolved gas that is many times too low.</p></body></html>"));
end LiquidDensity;
