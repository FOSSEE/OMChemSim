within Simulator.Files.Models;

model MixtureStateRaoult "MixtureState with Raoult's law, the default of the units that use it"
  extends Simulator.Files.Models.MixtureState(IsDefault = true);
  extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  annotation(
    Documentation(info = "<html><head></head><body><p><a href=\"modelica://Simulator.Files.Models.MixtureState\">MixtureState</a> with the <a href=\"modelica://Simulator.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a> property package.</p></body></html>"));
end MixtureStateRaoult;
