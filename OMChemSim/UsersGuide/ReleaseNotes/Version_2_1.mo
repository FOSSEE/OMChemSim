within OMChemSim.UsersGuide.ReleaseNotes;

class Version_2_1 "Version 2.1.0 (December 2026)"
  extends Modelica.Icons.ReleaseNotes;
  annotation(
    Documentation(info = "<html>
    <p>
    New property packages, a reactor solved along its length, columns that work with equations of state, and values entered in dialogs instead of equations. Models made with version 2.0.0 still load, apart from the points under &quot;Models that need an update&quot;. Several corrections change results; they are listed first.
    </p>
    <p><b>Results that change</b></p>
    <p>Most of the 73 tests of version 2.0.0 give the same main results. The others, and further cases, change for these reasons:</p>
    <ul>
    <li><b>UNIQUAC</b>: the residual term used the interaction parameters the wrong way round. In <code>Examples.MaterialStream.UNIQUAC</code> the vapour fraction is 0.548 (was 0.683), and temperatures of the phase envelope change by up to 1.5 K.</li>
    <li><b>NRTL</b>: 18 pairs, such as ethanol/benzene and methanol/ethanol, had two parameter sets, and the last one was used. Now it is the one that DWSIM uses, except for water/2-butanone and methanol/n-heptane.</li>
    <li><b>Peng-Robinson</b>: carbon dioxide and hydrogen sulfide dissolved in water. With the old interaction parameters up to 130 times (carbon dioxide) and 20 times (hydrogen sulfide) too little gas dissolved. The binary phase envelopes are corrected.</li>
    <li><b>Peng-Robinson, phase of a stream</b>: corrected for a pure component, for a gas at or above its upper dew point, for very low dew pressures, for mixtures with hydrogen, and for mixtures in which water condenses first.</li>
    <li><b>Grayson-Streed</b>: enthalpy, entropy and heat capacity include the effect of pressure (Lee-Kesler), so heat duties change. The bubble and dew points are now found reliably; about one stream in four stopped with an error before. The data of carbon tetrachloride are corrected.</li>
    <li><b>PFR</b>: the rate bases mole fraction, mass fraction and mass concentration are corrected, and the volumetric flow follows the reaction. The volume of a first-order liquid reaction in the tests is 16.42 m3 (was 17.16).</li>
    <li><b>Equilibrium reactor with several reactions</b>: the heat of all reactions is counted, not only that of the first.</li>
    <li><b>Flash with a feed that is all liquid or all vapour</b>: it could stop with an error. It now works, and the outlet without flow has the composition of the feed; its mole fractions were 0.</li>
    <li><b>Heat exchanger, design from the geometry</b>: the correction factor F is calculated from the tube and shell passes; it was fixed at 0.9828. In <code>Examples.HeatExchanger.ShellnTubeHXSimulation</code> the hot outlet is 333.0 K (was 331.8). Also corrected: the properties of gases, the tube-side pressure drop with the hot fluid in the tubes, triangular tube layouts, the density of a liquid mixture, and the heat capacity of a dissolved gas.</li>
    <li><b>Centrifugal pump</b>: the NPSH is in metres of liquid and uses the vapour pressure at the inlet temperature (10.88 m, was 9.08, in <code>Examples.Pump.PumpSimulation</code>). All the shaft power goes into the outlet enthalpy. A dissolved gas no longer counts with its gas density, which made the power too high.</li>
    <li><b>Shortcut column</b>: with a partial condenser the condenser duty was too low, by 38 % in the test. With a package other than Raoult's law, the relative volatilities and end temperatures are now calculated at the feed, condenser and reboiler.</li>
    <li><b>Distillation column with a package other than Raoult's law</b>: the condenser and reboiler temperatures use the K-values of the package; they used Raoult's law.</li>
    <li><b>CSTR</b>: a dissolved gas takes a liquid density instead of its gas density.</li>
    <li><b>Heat capacity</b> (<code>Cp_p</code>, <code>Cp_pc</code>): for the equations of state it includes the effect of pressure. The correlations stay within the temperature range they were fitted in, and a gas dissolved above its critical temperature takes its ideal gas value.</li>
    <li><b>Streams and units in arrays</b>: OpenModelica 1.27 could read their compositions from the wrong place in memory without a message. The library now avoids this.</li>
    <li><b>UNIFAC phase envelopes</b>: the surface area of the CH3CO group is corrected (1.488, was 1.448). Pressures change by up to 0.6 %, temperatures by up to 0.2 K.</li>
    <li><b>Compound data</b>: liquid density of 2,3,3,3-tetrafluoropropene (R1234yf) and critical volume of diisopropylamine.</li>
    <li><b>Examples with other conditions</b>: the pressures of the condenser and the reboiler in <code>DistillationSimulation_Ex4</code> were swapped, and the binary phase envelopes with NRTL now show ethanol/water at 1 atm and 350 K instead of 1-hexene/acetone.</li>
    <li><b>Labels only</b>: mass flows are labelled g/s, which their values always were.</li>
    </ul>
    <p><b>Models that need an update</b></p>
    <ul>
    <li><b>Shortcut column with a package other than Raoult's law</b>: redeclare <code>State</code> with that package, as in <code>Examples.ShortcutColumn.MethanolWater_Wilson</code>; otherwise the column stops with a message. The centrifugal pump has the same option; without it, the NPSH is that of Raoult's law.</li>
    <li><b>Heat exchanger</b>: <code>n</code> is the number of tube passes and <code>nt</code> the number of shell passes in each shell. <code>nt</code> used to act as the tube passes, and its default is now 1 instead of 2, so check models that set it. <code>F</code> is a result and can no longer be set.</li>
    <li><b>Your own property packages</b> must set the new Boolean <code>retrograde</code>: false for a package without a critical region.</li>
    <li><b>UNIQUAC</b>: the area parameter <code>Q</code> is now <code>Q_c</code>, because units with a heat duty <code>Q</code> could not use the package. A model that sets <code>Q</code> must set <code>Q_c</code>. The function <code>BIPUNIQUAC</code> takes CAS numbers (<code>C.CAS</code>) instead of names (<code>C.name</code>).</li>
    <li><b>UNIFAC</b>: enter the groups of your components (<code>Ng</code>, <code>nu_cg</code>, <code>R_g</code>, <code>Q_g</code>, <code>a_gg</code>), as in <code>Examples.MaterialStream.UNIFAC</code>. The parameters <code>m</code>, <code>k</code>, <code>V_ck</code>, <code>R_ck</code>, <code>Q_ck</code> and <code>a</code> are removed. No stream could be simulated with the old package.</li>
    <li><b>DistCol</b> no longer has the parameter <code>Bin_tray</code>.</li>
    <li><b>Equilibrium reactor</b>: the phase Mixture is rejected; it was calculated as liquid without a message.</li>
    </ul>
    <p><b>Input that is now rejected</b></p>
    <p>These mistakes gave wrong results without a message. The simulation now stops and says what is wrong:</p>
    <ul>
    <li>mole fractions of a stream that do not add up to 1</li>
    <li>split ratios or outlet flows of a splitter that do not add up to the inlet, and more of a component in an outlet of the compound separator than enters it</li>
    <li>temperatures that cross in a heat exchanger, and hot and cold streams that are swapped</li>
    <li>a conversion outside 0 to 1, a base component that is not a reactant, and reactions that consume more than the feed contains</li>
    <li>impossible feed stages, swapped inlets of an absorption column, key purities that cannot be reached, and column solutions with negative flows</li>
    <li>a misspelt text option</li>
    </ul>
    <p><b>Text options replaced by lists</b></p>
    <p>Options are now chosen from a list (package <a href=\"modelica://OMChemSim.Types\">OMChemSim.Types</a>). The old text options still work in all 2.x versions, are on the tab Deprecated, and will be removed in version 3.0.</p>
    <table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
    <tr><th>Unit</th><th>Old option</th><th>New option</th></tr>
    <tr><td>Mixer</td><td>outPress</td><td>PressureCalc</td></tr>
    <tr><td>Splitter</td><td>CalcType</td><td>SplitCalc</td></tr>
    <tr><td>Compound separator</td><td>SepFact_c</td><td>SepSpec_c</td></tr>
    <tr><td>Distillation column, shortcut column</td><td>Ctype</td><td>CondType</td></tr>
    <tr><td>Conversion reactor</td><td>CalcMode</td><td>OperatingMode</td></tr>
    <tr><td>CSTR</td><td>Mode, Phase</td><td>OperatingMode, ReactingPhase</td></tr>
    <tr><td>PFR</td><td>Mode, Phase, Basis</td><td>OperatingMode, ReactingPhase, RateBasis</td></tr>
    <tr><td>Equilibrium reactor</td><td>Mode, Phase, Basis</td><td>OperatingMode, ReactingPhase, KBasis</td></tr>
    <tr><td>Equilibrium reaction</td><td>Rmode</td><td>KSpec</td></tr>
    <tr><td>Heat exchanger</td><td>Cmode, Mode, Case, Layout</td><td>CalcMode, FlowDirection, TubeFluid, TubePattern</td></tr>
    </table>
    <p>Also obsolete and removed in version 3.0: <code>RecycleBlock</code> (connect the recycle stream directly), the PFR functions <code>PerformancePFR</code> and <code>Integral</code>, the parameter <code>R</code> of the UNIQUAC package (now <code>R_c</code>), and parameters without effect: <code>VHspace</code> of the CSTR, <code>NQ</code> and <code>Nout</code> of the distillation column.</p>
    <p><b>New</b></p>
    <ul>
    <li><b>Values entered in the dialog</b>: material stream (tab Feed: pressure and temperature, or a vapour fraction, with molar or mass flow and composition), heater, cooler, valve, pump, compressor and expander (<code>Spec</code> and the value). Giving values by equations works as before.</li>
    <li><b>Property packages</b>: Soave-Redlich-Kwong, Peng-Robinson (1978), Peng-Robinson/Lee-Kesler, Lee-Kesler-Plocker and Wilson, with binary interaction parameters.</li>
    <li><b>UNIFAC</b> works in streams and units. <b>UNIQUAC</b> also works in distillation columns, compressors and expanders.</li>
    <li><b>Binary phase envelopes</b> for Soave-Redlich-Kwong, Lee-Kesler-Plocker and Wilson. All envelopes have results that OMEdit can plot: <code>Tbubl</code> and <code>Tdew</code>, or <code>Pbubl</code> and <code>Pdew</code>, against <code>x1</code> and <code>y1</code>.</li>
    <li><b>NRTL, UNIQUAC and Wilson</b>: a warning that names the pairs without interaction parameters. These packages and UNIFAC have an optional Poynting correction (<code>Poynting</code>, off by default).</li>
    <li><b>DiscretisedPFR</b>: a plug flow reactor solved along its length, with profiles of temperature, pressure and composition, phase equilibrium in every cell, pressure drop, and several reactions, reversible or not.</li>
    <li><b>CSTR</b>: several reactions, reversible or not, with any property package, and reliable adiabatic operation.</li>
    <li><b>Reactors</b>: the operating mode <code>HeatDuty</code>, in which the heat duty is given and the outlet temperature calculated. Kinetic reactions have a reverse rate (<code>Ab_r</code>, <code>Eb_r</code>, <code>RO_cr</code>).</li>
    <li><b>Distillation and absorption columns</b> work with the equation-of-state packages. They start from an approximate solution calculated from the feeds, so columns with many components or stages solve.</li>
    <li><b>Heat exchanger</b>: gases on either side, and warnings for a change of phase, a large pressure drop of a gas and an unsuitable number of passes.</li>
    <li><b>Starting values</b> <code>zguess</code> and <code>Tguess</code> in streams and units (tab Initialization).</li>
    <li><b>Sample flowsheet</b> of Cavett's problem, with three recycle loops, and examples with non-ideal packages for flash, valve, compressor, cooler, distillation, absorption and shortcut column.</li>
    <li><b>Loading</b>: the library has a version number and loads Modelica Standard Library 4.0.0 by itself. It also works with 4.1.0. The examples translate without unit warnings.</li>
    <li><b>Documentation</b>: all pages of the user guide are updated, and there are new pages on property packages and phase envelopes.</li>
    </ul>
    </html>"));

end Version_2_1;
