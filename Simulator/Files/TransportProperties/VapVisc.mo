within Simulator.Files.TransportProperties;

 function VapVisc "Viscosity of a pure vapour"
    extends Modelica.Icons.Function;
    input Real VapVis[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real vapvisc;
  algorithm
    vapvisc := Simulator.Files.ThermodynamicFunctions.Correlation(VapVis, T);
    annotation(
      Documentation(info = "<html><head></head><body><p>Viscosity of a pure vapour in Pa.s.</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end VapVisc;
