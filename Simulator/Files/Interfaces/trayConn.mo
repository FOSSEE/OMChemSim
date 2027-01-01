within Simulator.Files.Interfaces;

connector trayConn "Connector to connect trays within distillation column and absorption column"
   Real F, H, x_c[Nc];
    parameter Integer Nc;
  annotation(
    Icon(coordinateSystem(initialScale = 0.1), graphics = {Rectangle(fillColor = {8, 184, 211}, fillPattern = FillPattern.Solid, extent = {{-50, 50}, {50, -50}})}),
    Documentation(info = "<html><head></head><body><p>Connects neighbouring stages of a distillation or absorption column. It carries the liquid or the vapour that flows from one stage to the next: molar flow F (mol/s), molar enthalpy H (kJ/kmol) and mole fractions x_c.</p></body></html>"));
end trayConn;
