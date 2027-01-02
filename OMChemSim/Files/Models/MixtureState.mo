within OMChemSim.Files.Models;

partial model MixtureState "A mixture at one temperature and pressure, for units that need the thermodynamic package at several points: extend it together with a package"
  extends OMChemSim.Files.Models.PhaseEquilibrium;
  parameter Boolean IsDefault = false "true only for the default of a unit (Raoult's law)" annotation(Evaluate = true);
  annotation(
    Documentation(info = "<html><head></head><body><p>A thermodynamic package describes one state: a temperature, a pressure and the compositions x_pc. A unit that needs properties at several points, such as the <a href=\"modelica://OMChemSim.UnitOperations.ShortcutColumn\">ShortcutColumn</a> (feed, condenser and reboiler) or the <a href=\"modelica://OMChemSim.UnitOperations.CentrifugalPump\">CentrifugalPump</a> (suction), has one MixtureState for each and sets its T, P and x_pc (1 mixture, 2 liquid, 3 vapour).</p>
<p>For a package other than Raoult's law, extend this model and the package, in this order:</p>
<pre>model StateNRTL
  extends OMChemSim.Files.Models.MixtureState;
  extends OMChemSim.Files.ThermodynamicPackages.NRTL;
end StateNRTL;</pre></body></html>"));
end MixtureState;
