within OMChemSim.UnitOperations;

model Flash "Model of a flash column to separate vapor and liquid phases from a mixed phase material stream"
  //==============================================================================
  //Header Files and Parameters
  extends OMChemSim.Files.Icons.Flash;
  //Thermodynamic package variables, bubble and dew points, phase split and phase properties
  extends OMChemSim.Files.Models.Flash;
  import OMChemSim.Files.*;
  parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Flash Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Flash Specifications", group = "Component Parameters"));
  parameter Boolean BTdef = false "True if flash is operated at temperature other than feed temp else false" annotation(
    Dialog(tab = "Flash Specifications", group = "Calculation Parameters"));
  parameter Boolean BPdef = false "True if flash is operated at pressure other than feed pressure else false" annotation(
    Dialog(tab = "Flash Specifications", group = "Calculation Parameters"));
  parameter Real Tdef(unit = "K") = 298.15 "Separation temperature if BTdef is true" annotation(
    Dialog(tab = "Flash Specifications", group = "Calculation Parameters"));
  parameter Real Pdef(unit = "Pa") = 101325 "Separation pressure if BPdef is true" annotation(
    Dialog(tab = "Flash Specifications", group = "Calculation Parameters"));
  //===============================================================================
  Real Q(unit = "W") "Heat added (negative: heat removed); 0 at the temperature and pressure of the feed";
  //===============================================================================
  //Instantiation of Connectors
  OMChemSim.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out1(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {102, 72}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 80}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out2(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, -72}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, -80}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.enConn En annotation(
    Placement(visible = true, transformation(origin = {0, -200}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {0, -130}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));

equation
//================================================================================
//Connector equation
  if BTdef then
    Tdef = T;
  else
    In.T = T;
  end if;
  if BPdef then
    Pdef = P;
  else
    In.P = P;
  end if;
  In.F = F_p[1];
  In.x_pc[1, :] = x_pc[1, :];
  Out2.T = T;
  Out2.P = P;
  Out2.F = F_p[2];
//The outlet of an absent phase has no flow. It gets the composition of the feed, because a stream needs mole fractions that add up to 1
  for i in 1:Nc loop
    Out2.x_pc[1, i] = if xvap >= 1 then x_pc[1, i] else x_pc[2, i];
    Out1.x_pc[1, i] = if xvap <= 0 then x_pc[1, i] else x_pc[3, i];
  end for;
  Out1.T = T;
  Out1.P = P;
  Out1.F = F_p[3];
  En.Q = Q;
//================================================================================
//Energy balance: enthalpy of both outlets minus that of the feed
  Q = F_p[2] * H_p[2] + F_p[3] * H_p[3] - F_p[1] * In.H;
annotation(
    Icon(coordinateSystem(extent = {{-100, -200}, {100, 200}})),
    Diagram(coordinateSystem(extent = {{-100, -200}, {100, 200}})),
    __OpenModelica_commandLineOptions = "",
  Documentation(info = "<html><head></head><body>The <b>Flash</b> column is used to calculate the vapor and liquid phase distribution for a mixed phase material stream.<div><br></div><div><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px; orphans: 2; widows: 2;\">The flash column model have following connection ports:</span></div><div><div style=\"orphans: 2; widows: 2;\"><ol><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">a feed stream</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">two outlet streams as vapor and liquid</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">an energy stream with the heat added. It only shows the heat, and can be left out</span></li></ol></div></div><div><br></div><div>Following calculation parameters may be provided for the flash column:</div><div><ol><li>Boolean for Separation Temperature (<b>BTdef</b>)</li><li>Boolean for Separation Pressure (<b>BPdef</b>)</li><li>Separation Temperature (<b>Tdef</b>)</li><li>Separation Pressure (<b>Pdef</b>)</li></ol><div>The first two variables (<b>BTdef</b> and <b>BPdef</b>) are of type boolean to indicate if the flash is operated at temperature and pressure other than the temperature and pressure at which feed stream is entering. If so, the variables are to be entered as <b>True</b> else can be left to be blank to take the default value as False.</div><div><br></div><div>The other two variables (<b>Tdef</b> and <b>Pdef</b>) are of type <i>parameter Real</i> and are to be specified only if the corresponding boolean variables, <b>BTdef</b> and <b>BPdef</b> respectively<b>,</b>&nbsp;are <b>True</b>. In some cases, any one of the boolean variables can be True only and therefore its value at corresponding variable needs to specified.</div><div><br></div><div>In case either both or any one of the boolean variables among BTdef and BPdef are defined as True and its corresponding value at Tdef and Pdef are not specified, the flash will be operated at temperature of 298.15 K and pressure of 101325 Pa.</div><div><br></div><div>If the mixture is all liquid or all vapor at the separation conditions, it leaves completely through that outlet. The other outlet then has a flow of 0, and shows the composition of the feed.</div><div><br></div><div>The heat added (<b>Q</b>, W) is the enthalpy of the two outlets minus that of the feed. It is negative if heat is removed, and 0 if the flash works at the temperature and pressure of the feed.</div><div><br></div><div><span style=\"font-size: 12px;\">During simulation, their values can be specified directly under&nbsp;</span><b style=\"font-size: 12px;\">Flash Specifications&nbsp;</b><span style=\"font-size: 12px;\">by double clicking on the flash model instance.</span></div><div><span style=\"font-size: 12px;\"><br></span></div><div><br></div></div><div><span style=\"font-size: 12px;\">For detailed explanation on how to use this model to simulate a Flash, go to&nbsp;</span><a href=\"modelica://OMChemSim.Examples.Flash\" style=\"font-size: 12px;\">Flash Example</a><span style=\"font-size: 12px;\">.</span></div></div></body></html>"));
  end Flash;
