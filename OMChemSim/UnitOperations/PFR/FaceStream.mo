within OMChemSim.UnitOperations.PFR;

model FaceStream "Phase equilibrium at a cell face with Raoult's law: the default face state of the discretised PFR"
  extends OMChemSim.UnitOperations.PFR.FaceFlash;
  extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
    Documentation(info = "<html><head></head><body><p><a href=\"modelica://OMChemSim.UnitOperations.PFR.FaceFlash\">FaceFlash</a> with <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">Raoult's law</a>, the default <b>FaceState</b> of the <a href=\"modelica://OMChemSim.UnitOperations.PFR.DiscretisedPFR\">discretised PFR</a>.</p></body></html>"));
end FaceStream;
