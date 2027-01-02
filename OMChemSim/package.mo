package OMChemSim "OpenModelica Chemical Simulator (OMChemSim)"
  extends Modelica.Icons.Package;
  import SI = Modelica.Units.SI;
  import Cv = Modelica.Units.Conversions;














  annotation(
    version = "2.2.0",
    uses(Modelica(version = "4.0.0")),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={
  Polygon(points={{0,99},{86,49.5},{86,-49.5},{0,-99},{-86,-49.5},{-86,49.5},{0,99}}, lineColor={11,143,134}, fillColor={11,143,134}, fillPattern=FillPattern.Solid, pattern=LinePattern.None),
  Polygon(points={{0,79.5},{69,39.8},{69,-39.8},{0,-79.5},{-69,-39.8},{-69,39.8},{0,79.5}}, lineColor={11,143,134}, fillColor={255,255,255}, fillPattern=FillPattern.Solid, pattern=LinePattern.None),
  Polygon(points={{-30,32},{-29,38.7},{-26,45},{-21.2,50.4},{-15,54.5},{-7.8,57.1},{0,58},{7.8,57.1},{15,54.5},{21.2,50.4},{26,45},{29,38.7},{30,32},{-30,32}}, lineColor={11,143,134}, fillColor={11,143,134}, fillPattern=FillPattern.Solid, pattern=LinePattern.None),
  Polygon(points={{-30,-32},{-29,-38.7},{-26,-45},{-21.2,-50.4},{-15,-54.5},{-7.8,-57.1},{0,-58},{7.8,-57.1},{15,-54.5},{21.2,-50.4},{26,-45},{29,-38.7},{30,-32},{-30,-32}}, lineColor={11,143,134}, fillColor={11,143,134}, fillPattern=FillPattern.Solid, pattern=LinePattern.None),
  Rectangle(extent={{-30,22},{30,6}}, lineColor={11,143,134}, fillColor={11,143,134}, fillPattern=FillPattern.Solid, pattern=LinePattern.None),
  Rectangle(extent={{-30,-6},{30,-22}}, lineColor={11,143,134}, fillColor={11,143,134}, fillPattern=FillPattern.Solid, pattern=LinePattern.None)}),

    Documentation(info = "<html>
    <p>
    Package <b>OMChemSim (OpenModelica Chemical Simulator)</b> is a <b>standardized</b> and <b>free</b> package that is developed at FOSSEE, IIT Bombay. It provides model components for steady state chemical process simulation. Some typical examples are shown in the next figure:
<img src=\"modelica://OMChemSim/Resources/Images/OMChemSimOverview.png\">
    </p>
    <p>
    For an introduction, have especially a look at:
    <ul>
    <li>
    <a href=\"modelica://OMChemSim.UsersGuide.Overview\">Overview</a> provides an overview of the OMChemSim inside the <a href=\"modelica://OMChemSim.UsersGuide\">User's Guide</a>.</li>
    <li><a href=\"modelica://OMChemSim.UsersGuide.ReleaseNotes\">Release Notes</a> summarizes the changes of new versions of this package.</li>
    <li><a href=\"modelica://OMChemSim.UsersGuide.Contact\">Contact</a> lists the contributors and contact information for OMChemSim.</li>
    <li>The <strong>Examples</strong>&nbsp;packages in the various libraries, demonstrate how to use the components of the corresponding sublibrary.</li>
    </ul>
    </p>
    <p>
    <b>Licensed by FOSSEE under the 3-Clause BSD License</b>
    <br>Copyright © 2017-2026, FOSSEE.
    </p>
    <p>&nbsp;</p>
    <p>
    <i>This OMChemSim package is&nbsp;<u>free</u>&nbsp;library and the use is completely at&nbsp;<u>your own risk</u>; it can be redistributed and/or modified under the terms of the 3-Clause BSD license. For license conditions (including the disclaimer of warranty) visit&nbsp;<a href=\"https://om.fossee.in/licenses/omchemsim\">https://om.fossee.in/licenses/omchemsim</a>.</i>
    </p>
    </html>"));
end OMChemSim;
