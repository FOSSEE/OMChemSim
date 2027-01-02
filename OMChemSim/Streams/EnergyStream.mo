within OMChemSim.Streams;

model EnergyStream "Model representing Energy Stream"
  extends OMChemSim.Files.Icons.EnergyStream;
  Real Q;
  OMChemSim.Files.Interfaces.enConn In annotation(
    Placement(visible = true, transformation(origin = {-100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Files.Interfaces.enConn Out annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
equation
//connector equation
  Q = In.Q;
  Q = Out.Q;
  annotation(
    Documentation(info = "<html><head></head><body><p>An <b>Energy Stream</b> shows the heat or power of a unit operation in its variable <b>Q</b>, in W. Connect <code>In</code> or <code>Out</code> to the energy port of the unit operation. The energy stream has no parameters.</p><p>The meaning of a positive Q depends on the unit operation:</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th>Unit operation</th><th>Positive Q</th></tr><tr><td>Heater, compound separator, flash, reactors</td><td>Heat added</td></tr><tr><td>Cooler</td><td>Heat removed</td></tr><tr><td>Pump, compressor, expander</td><td>Power required, so it is negative for the expander</td></tr><tr><td>Shortcut column</td><td>Heat removed in the condenser, heat added in the reboiler</td></tr><tr><td>Distillation column</td><td>Heat removed, so the reboiler duty is negative</td></tr></table><p>An energy stream can also give the heat of a heater, cooler or reactor, by an equation such as <code>E1.Q = 2e6;</code>. This is only possible if the unit operation has no other specification for it. The energy streams of the flash, the compound separator and the columns only show the heat.</p></body></html>"));
end EnergyStream;
