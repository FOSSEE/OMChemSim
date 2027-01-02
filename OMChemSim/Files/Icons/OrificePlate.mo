within OMChemSim.Files.Icons;

model OrificePlate "Basic graphical representation of Orifice Plate"
  annotation(
    Icon(graphics = {Rectangle(extent = {{-100, 40}, {100, -40}}, lineColor = {0, 70, 70}, lineThickness = 0.3), Rectangle(extent = {{-5, 60}, {5, 14}}, lineColor = {0, 70, 70}, lineThickness = 0.3, fillColor = {0, 70, 70}, fillPattern = FillPattern.Solid), Rectangle(extent = {{-5, -14}, {5, -60}}, lineColor = {0, 70, 70}, lineThickness = 0.3, fillColor = {0, 70, 70}, fillPattern = FillPattern.Solid), Line(points = {{-25, 40}, {-25, 75}}, color = {0, 70, 70}, thickness = 0.3), Line(points = {{25, 40}, {25, 75}}, color = {0, 70, 70}, thickness = 0.3), Text(extent = {{-500, -80}, {500, -140}}, textString = "%name", fontSize = 10)}, coordinateSystem(initialScale = 0.1)),
    Documentation(info = "<html>
<p>
Model that has only basic icon for orifice plate unit operation (No declarations and no equations).
</p>
</html>"));
end OrificePlate;
