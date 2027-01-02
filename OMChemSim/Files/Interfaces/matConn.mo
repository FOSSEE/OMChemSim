within OMChemSim.Files.Interfaces;

connector matConn "Connector to connect material stream with unit operation"
 Real P, T, F, H, S,x_pc[3, Nc], xvap;
    parameter Integer Nc;
  annotation(
    Icon(coordinateSystem(initialScale = 0.1), graphics = {Rectangle(lineColor = {0, 70, 70}, fillColor = {0, 70, 70}, fillPattern = FillPattern.Solid, extent = {{-50, 50}, {50, -50}})}),
    Documentation(info = "<html><head></head><body><p>Connects a material stream to a unit operation.</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th>Variable</th><th>Meaning</th></tr><tr><td>P, T</td><td>Pressure (Pa) and temperature (K)</td></tr><tr><td>F</td><td>Molar flow, mol/s</td></tr><tr><td>H, S</td><td>Molar enthalpy (kJ/kmol) and entropy (kJ/(kmol.K)) of the mixture</td></tr><tr><td>x_pc[3, Nc]</td><td>Mole fractions in the mixture (1), liquid (2) and vapour (3)</td></tr><tr><td>xvap</td><td>Vapour mole fraction</td></tr></table><p>None of them is a flow variable in the sense of Modelica. Connect exactly one stream to one port; to split or mix streams, use a splitter or a mixer. OpenModelica warns that the connector is not balanced; the warning can be ignored.</p></body></html>"));
end matConn;
