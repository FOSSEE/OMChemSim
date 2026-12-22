within Simulator.Files.ThermodynamicFunctions;

function WilsonVolume "Liquid molar volume used by the Wilson model, at a fixed reference temperature"
  extends Modelica.Icons.Function;
  input Real LiqDen[6] "Liquid density correlation {equation, A..E} (kmol/m3)";
  input Real Tc(unit = "K") "Critical temperature";
  input Real Pc(unit = "Pa") "Critical pressure";
  input Real Tb(unit = "K") "Normal boiling point";
  input Real AF "Acentric factor";
  input Real ZRA "Rackett parameter (0: estimated from the acentric factor)";
  output Real V(unit = "m3/mol") "Liquid molar volume";
  output Real Tref(unit = "K") "Temperature V is evaluated at";
protected
  constant Real R = Modelica.Constants.R;
  Real Z;
algorithm
//298.15 K as in DWSIM; components that are supercritical there (gases) at their normal boiling point
  Tref := if Tc > 298.15 then 298.15 else Tb;
  if Simulator.Files.ThermodynamicFunctions.CorrelationAvailable(LiqDen, true) then
    V := 1 / (Simulator.Files.ThermodynamicFunctions.Correlation(LiqDen, Tref, Tc) * 1000);
  else
//No density correlation: Rackett equation
    Z := if ZRA > 0 then ZRA else 0.29056 - 0.08775 * AF;
    V := R * Tc / Pc * Z ^ (1 + (1 - Tref / Tc) ^ (2 / 7));
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Liquid molar volume V<sub>i</sub> for the Wilson model, &Lambda;<sub>ij</sub> = (V<sub>j</sub>/V<sub>i</sub>) exp(-A<sub>ij</sub>/RT). As in DWSIM, the volume is taken from the ChemSep liquid density correlation at a fixed 298.15 K and does not change with the system temperature, so all the temperature dependence of &Lambda; is in the exponential.</p><p>Components with T<sub>c</sub> &le; 298.15 K (light gases) have no liquid at 298.15 K; their volume is taken at the normal boiling point instead. Components without a density correlation use the Rackett equation V = (RT<sub>c</sub>/P<sub>c</sub>) Z<sub>RA</sub><sup>[1 + (1 - T<sub>r</sub>)<sup>2/7</sup>]</sup>, with Z<sub>RA</sub> = 0.29056 - 0.08775&omega; when the database has none.</p></body></html>"));
end WilsonVolume;
