within OMChemSim.UsersGuide.ReleaseNotes;

class Version_2_2 "Version 2.2.0 (in development)"
  extends Modelica.Icons.ReleaseNotes;
  annotation(
    Documentation(info = "<html>
    <p><b>The library is now called OMChemSim</b></p>
    <p>Up to version 2.1 the package was called <code>Simulator</code>. Its contents have the same names as before: <code>Simulator.Streams.MaterialStream</code>, for example, is now <code>OMChemSim.Streams.MaterialStream</code>.</p>
    <ul>
    <li><b>Update your models</b>: replace <code>Simulator.</code> by <code>OMChemSim.</code> in the text of your models, also in links and in <code>uses</code> annotations.</li>
    <li><b>Models that are not updated yet</b>: open <code>OMChemSim/package.mo</code> first and then the file <code>Simulator.mo</code> next to the folder <code>OMChemSim</code>. The old name then works as before. It is deprecated and will be removed in version 3.0.</li>
    <li><b>Models stored inside the library</b> (first line <code>within Simulator;</code>) must be changed to <code>within OMChemSim;</code>. The old name does not work there.</li>
    </ul>
    <p><b>Results that change</b></p>
    <ul>
    <li><b>Compounds</b>: wrong ChemSep values are corrected for trifluoromethane (R23: vapour pressure), 1,1,1,3,3,3-hexafluoropropane (R236fa: acentric factor and boiling point), pentadecanal, heptadecanal and nonadecanal (vapour pressure and liquid density). Results with these compounds change.</li>
    <li><b>Heat exchanger, efficiency</b>: the largest possible heat <code>Qmax</code> and the efficiency <code>Eff</code> include the effect of pressure in the equations of state, and a change of phase. Before, Eff could be negative or above 100 %, and the heat was wrong if Eff was given in such a case. The other results are the same.</li>
    </ul>
    <p><b>Models that need an update</b></p>
    <ul>
    <li><b>Flash</b>: if you added a heat duty <code>Q</code> or an energy port <code>En</code> to a flash of your own, remove them there. They are now in the library.</li>
    <li><b>Heat exchanger with a package other than Raoult's law</b>: redeclare the new option <code>State</code> with the package of the streams, as in the help page of the heat exchanger. Otherwise Eff and Qmax are not reliable; the exchanger gives a warning if the streams use an equation of state. The variables <code>Hhin_p</code>, <code>Hhin_pc</code>, <code>Hcin_p</code> and <code>Hcin_pc</code> are replaced by <code>hotLimit.H_p</code> and <code>coldLimit.H_p</code>.</li>
    </ul>
    <p>Apart from these points and the new name, models made with version 2.1 work as before and give the same results.</p>
    <p><b>New</b></p>
    <ul>
    <li><b>Distillation column, side draws</b>: liquid or vapour products from any stage between the condenser and the reboiler, one for each stage. Enter <code>Nout</code>, <code>OutT_s</code> and <code>OutPhase</code> in the group Side Draws, connect the port <code>Out_s</code>, and give one more value for each side draw, usually its flow. Example: <a href=\"modelica://OMChemSim.Examples.Distillation.DistillationSimulation_Ex6\">DistillationSimulation_Ex6</a>. Version 2.1 announced that <code>Nout</code> would be removed; it stays.</li>
    <li><b><a href=\"modelica://OMChemSim.UnitOperations.OrificePlate\">OrificePlate</a></b>: pressure drop of an orifice plate, or the flow from a measured pressure difference, with the discharge coefficient of ISO 5167-2 for corner, flange and radius taps. It is meant for liquids, and for gases with a small pressure difference, because the expansion of a gas is not included. Examples: <a href=\"modelica://OMChemSim.Examples.OrificePlate\">Examples.OrificePlate</a>.</li>
    <li><b>Flash, heat duty</b>: the result <code>Q</code> is the heat added (negative: heat removed), and the port <code>En</code> gives it to an energy stream.</li>
    </ul>
    <p><b>Other changes</b></p>
    <ul>
    <li><b>Dialogs</b>: <code>Nc</code> and <code>C</code> are in the tab General of every unit. In most units they were in the Specifications tab.</li>
    <li><b>Check Model</b> in OMEdit works for most units on their own. It stopped with an internal error before. The distillation and absorption columns, the CSTR, the equilibrium reactor and the plug flow reactors still need more values first. A unit without <code>Nc</code> in a flowsheet gives a warning that names it.</li>
    <li><b>Examples</b>: every example has simulation settings (<code>experiment</code> annotation). The examples are steady state, so their results are stored at three points in time instead of about 500.</li>
    <li><b>Help pages</b>: texts are added where they were missing, and broken links to the examples of the conversion reactor, the mixer and the shortcut column are corrected.</li>
    </ul>
    </html>"));

end Version_2_2;
