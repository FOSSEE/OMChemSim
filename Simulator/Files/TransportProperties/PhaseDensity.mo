within Simulator.Files.TransportProperties;

function PhaseDensity "Molar density of a component in a stream: liquid, ideal gas, or their volumes added by the vapour fraction"
  extends Modelica.Icons.Function;
  input Real LiqDen[6] "Liquid density correlation from the ChemSep database";
  input Real Tc(unit = "K") "Critical temperature";
  input Real T(unit = "K") "Temperature";
  input Real P(unit = "Pa") "Pressure";
  input Real xvap(unit = "1") "Vapour fraction of the stream";
  output Real rho(unit = "mol/m3") "Molar density";
protected
  Real v(unit = "m3/mol") "Molar volume";
algorithm
//As in PhaseViscosity
  v := 0;
  if xvap < 1 - 1e-10 then
    v := v + (1 - max(xvap, 0)) / Simulator.Files.ThermodynamicFunctions.LiquidDensity(LiqDen, Tc, T);
  end if;
  if xvap > 1e-10 then
    v := v + min(xvap, 1) * Modelica.Constants.R * T / P;
  end if;
  rho := 1 / v;
  annotation(
    Documentation(info = "<html><head></head><body><p>Molar density of a component in the phase that the stream is in: <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.LiquidDensity\">LiquidDensity</a> for a liquid and the ideal gas density for a vapour. For a two-phase stream the volumes of both phases are added (both moving at the same speed).</p></body></html>"));
end PhaseDensity;
