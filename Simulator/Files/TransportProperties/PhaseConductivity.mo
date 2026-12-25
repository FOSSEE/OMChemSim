within Simulator.Files.TransportProperties;

function PhaseConductivity "Thermal conductivity of a component in a stream: liquid, vapour, or in between by the vapour fraction"
  extends Modelica.Icons.Function;
  input Real LiqCond[6] "Liquid thermal conductivity correlation from the ChemSep database";
  input Real VapCond[6] "Vapour thermal conductivity correlation from the ChemSep database";
  input Real Tc(unit = "K") "Critical temperature";
  input Real T(unit = "K") "Temperature";
  input Real xvap(unit = "1") "Vapour fraction of the stream";
  output Real k(unit = "W/(m.K)") "Thermal conductivity";
algorithm
//As in PhaseViscosity
  k := 0;
  if xvap < 1 - 1e-10 then
    k := k + (1 - max(xvap, 0)) * LiqK(LiqCond, min(T, 0.99 * Tc));
  end if;
  if xvap > 1e-10 then
    k := k + min(xvap, 1) * VapK(VapCond, T);
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Thermal conductivity from the ChemSep correlation of the phase that the stream is in, at low pressure for a vapour. For a two-phase stream the two values are averaged with the vapour fraction, which is only a rough estimate.</p></body></html>"));
end PhaseConductivity;
