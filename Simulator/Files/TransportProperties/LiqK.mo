within Simulator.Files.TransportProperties;

  function LiqK "Thermal conductivity of a pure liquid"
    extends Modelica.Icons.Function;
    input Real LiqK[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real kliq;
  algorithm
    kliq := Simulator.Files.ThermodynamicFunctions.Correlation(LiqK, T);
    annotation(
      Documentation(info = "<html><head></head><body><p>Thermal conductivity of a pure liquid in W/(m.K).</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end LiqK;
