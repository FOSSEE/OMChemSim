within Simulator.UnitOperations.PFR;

model FaceStream "Phase equilibrium at a cell face with Raoult's law: the default face state of the discretised PFR"
  extends Simulator.UnitOperations.PFR.FaceFlash;
  extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
    Documentation(info = "<html><head></head><body><p><a href=\"modelica://Simulator.UnitOperations.PFR.FaceFlash\">FaceFlash</a> with <a href=\"modelica://Simulator.Files.ThermodynamicPackages.RaoultsLaw\">Raoult's law</a>, the default <b>FaceState</b> of the <a href=\"modelica://Simulator.UnitOperations.PFR.DiscretisedPFR\">discretised PFR</a>.</p></body></html>"));
end FaceStream;
