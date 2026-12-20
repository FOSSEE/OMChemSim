within Simulator.Files.TransportProperties;

 function LiqVis
    extends Modelica.Icons.Function;
    //This function calculates the liquid viscocity of the stream
    input Real LiqVis[6];
    input Real T;
    output Real Liqvisc;
  algorithm
    Liqvisc := Simulator.Files.ThermodynamicFunctions.Correlation(LiqVis, T);
  end LiqVis;
