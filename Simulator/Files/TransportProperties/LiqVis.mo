within Simulator.Files.TransportProperties;

 function LiqVis "Viscosity of a pure liquid"
    extends Modelica.Icons.Function;
    //This function calculates the liquid viscocity of the stream
    input Real LiqVis[6];
    input Real T;
    output Real Liqvisc;
  algorithm
    Liqvisc := Simulator.Files.ThermodynamicFunctions.Correlation(LiqVis, T);
    annotation(
      Documentation(info = "<html><head></head><body><p>Viscosity of a pure liquid in Pa.s.</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end LiqVis;
