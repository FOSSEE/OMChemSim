within Simulator.UnitOperations.PFR;

partial model FaceFlash "Phase equilibrium of the stream at a cell face of the discretised PFR, without a thermodynamic package: extend it together with one"
  extends Simulator.Files.Models.FlashCore;
  Real F_pc[3, Nc](each unit = "mol/s", each min = 0) "Component molar flow in phase: 1 mixture, 2 liquid, 3 vapour";
equation
  for i in 1:Nc loop
    F_pc[:, i] = x_pc[:, i] .* F_p[:];
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>The phase split, phase compositions and enthalpy of the stream at a cell face of the <a href=\"modelica://Simulator.UnitOperations.PFR.DiscretisedPFR\">discretised PFR</a>, from its temperature, pressure, molar flow and composition: the flash of <a href=\"modelica://Simulator.Files.Models.FlashCore\">FlashCore</a> (shared with the Flash unit, the compressor and the expander), without start-value guesses (the reactor provides them). It has no thermodynamic package: extend it together with one, for example</p>
<pre>model NRTLFace
  extends Simulator.UnitOperations.PFR.FaceFlash;
  extends Simulator.Files.ThermodynamicPackages.NRTL;
end NRTLFace;</pre>
<p>and use it in the reactor with <i>redeclare model FaceState = NRTLFace</i>. <a href=\"modelica://Simulator.UnitOperations.PFR.FaceStream\">FaceStream</a> (Raoult's law) is the default.</p></body></html>"));
end FaceFlash;
