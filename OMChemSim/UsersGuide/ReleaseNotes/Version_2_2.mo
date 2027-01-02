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
    <p><b>Other changes</b></p>
    <ul>
    <li><b>Examples</b>: every example has simulation settings (<code>experiment</code> annotation). The examples are steady state, so their results are stored at three points in time instead of about 500.</li>
    <li><b>Help pages</b>: broken links to the examples of the conversion reactor, the mixer and the shortcut column are corrected.</li>
    <li><b>Compounds</b>: wrong ChemSep values are corrected for trifluoromethane (R23: vapour pressure), 1,1,1,3,3,3-hexafluoropropane (R236fa: acentric factor and boiling point), pentadecanal, heptadecanal and nonadecanal (vapour pressure and liquid density). Results with these compounds change.</li>
    </ul>
    </html>"));

end Version_2_2;
