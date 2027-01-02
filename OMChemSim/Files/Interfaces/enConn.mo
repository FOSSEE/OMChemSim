within OMChemSim.Files.Interfaces;

connector enConn "Connector to connect energy stream with unit operation"
  Real Q;
  annotation(
    Icon(coordinateSystem(initialScale = 0.1), graphics = {Rectangle(lineColor = {255, 0, 0}, fillColor = {255, 0, 0}, fillPattern = FillPattern.Solid, extent = {{-50, 50}, {50, -50}})}),
    Documentation(info = "<html><head></head><body><p>Connects an energy stream to a unit operation. <b>Q</b> is the heat or power in W; its sign depends on the unit operation, see <a href=\"modelica://OMChemSim.Streams.EnergyStream\">EnergyStream</a>.</p></body></html>"));
end enConn;
