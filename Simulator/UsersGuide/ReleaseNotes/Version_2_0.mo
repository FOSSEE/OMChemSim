within Simulator.UsersGuide.ReleaseNotes;

class Version_2_0 "Version 2.0.0 (December 21, 2026)"
  extends Modelica.Icons.ReleaseNotes;
  annotation(
    Documentation(info = "<html>
    <p>
    First release since version 0.9.0. Several fixes change computed values (enthalpy, entropy, phase split, reactor outlets, column profiles), so results of version 0.9 are not expected to reproduce exactly.
    </p>
    <p>Main changes:</p>
    <ul>
    <li>Modelica Standard Library 4.0.0 and the current OpenModelica frontend (tested with OpenModelica 1.27.2)</li>
    <li>Peng-Robinson and Grayson-Streed property packages rewritten</li>
    <li>Chemsep Database extended from 434 to 647 compounds, with Antoine vapour pressure and surface tension coefficients</li>
    <li>All Chemsep temperature correlations supported</li>
    <li>Robust flash calculation with a Rachford-Rice function</li>
    <li>Corrections to the ideal-gas and liquid entropy, vapour density and Rackett liquid density</li>
    <li>Corrections to the PFR, equilibrium reactor, shortcut column and absorption column</li>
    <li>Regression test suite for all examples, binary phase envelopes and sample flowsheets</li>
    </ul>
    <p>Changes that need an update of existing models:</p>
    <ul>
    <li>Modelica.SIunits is replaced by Modelica.Units.SI</li>
    <li>Mixer ports renamed: inlet to In, outlet to Out</li>
    <li>Models that extend DistCol must redeclare the condenser, reboiler and trays</li>
    <li>BC_r is no longer a parameter of the equilibrium reactor</li>
    <li>Binary phase envelope packages renamed, for example BinaryPhaseEnvelopeNRTL to BinaryPhaseEnvelope.NRTL</li>
    <li>Example package CR renamed to ConversionReactor</li>
    </ul>
    <p>
    The full release notes are on <a href=\"https://github.com/FOSSEE/OMChemSim/releases/tag/v2.0.0\">GitHub</a>.
    </p>
    </html>"));

end Version_2_0;
