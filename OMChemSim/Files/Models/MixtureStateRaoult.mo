within OMChemSim.Files.Models;

model MixtureStateRaoult "MixtureState with Raoult's law, the default of the units that use it"
  extends OMChemSim.Files.Models.MixtureState(IsDefault = true);
  extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
    Documentation(info = "<html><head></head><body><p><a href=\"modelica://OMChemSim.Files.Models.MixtureState\">MixtureState</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a> property package.</p></body></html>"));
end MixtureStateRaoult;
