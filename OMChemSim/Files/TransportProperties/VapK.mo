within OMChemSim.Files.TransportProperties;

 function VapK "Thermal conductivity of a pure vapour"
    extends Modelica.Icons.Function;
    input Real VapK[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real kvap;
  algorithm
    kvap := OMChemSim.Files.ThermodynamicFunctions.Correlation(VapK, T);
    annotation(
      Documentation(info = "<html><head></head><body><p>Thermal conductivity of a pure vapour in W/(m.K).</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end VapK;
