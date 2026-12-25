within Simulator.Files.TransportProperties;

function PhaseViscosity "Viscosity of a component in a stream: liquid, vapour, or in between by the vapour fraction"
  extends Modelica.Icons.Function;
  input Real LiqVisc[6] "Liquid viscosity correlation from the ChemSep database";
  input Real VapVis[6] "Vapour viscosity correlation from the ChemSep database";
  input Real Tc(unit = "K") "Critical temperature";
  input Real T(unit = "K") "Temperature";
  input Real xvap(unit = "1") "Vapour fraction of the stream";
  output Real mu(unit = "Pa.s") "Viscosity";
algorithm
//Each correlation is evaluated only if its phase is there: many compounds have data for one phase only. The liquid
//correlations are not used above 0.99 Tc (dissolved gas)
  mu := 0;
  if xvap < 1 - 1e-10 then
    mu := mu + (1 - max(xvap, 0)) * LiqVis(LiqVisc, min(T, 0.99 * Tc));
  end if;
  if xvap > 1e-10 then
    mu := mu + min(xvap, 1) * VapVisc(VapVis, T);
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Viscosity from the ChemSep correlation of the phase that the stream is in, at low pressure for a vapour. For a two-phase stream the two values are averaged with the vapour fraction, which is only a rough estimate.</p></body></html>"));
end PhaseViscosity;
