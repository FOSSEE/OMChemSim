within OMChemSim.Examples;

package OrificePlate "Examples of Simulating an Orifice Plate"
  extends Modelica.Icons.ExamplesPackage;

  model MS "Extension of Material Stream with Raoult's Law"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
    annotation(
      Documentation(info = "<html><head></head><body><p>Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.RaoultsLaw\">RaoultsLaw</a> property package, used in <a href=\"modelica://OMChemSim.Examples.OrificePlate.OrificeFromDialog\">OrificeFromDialog</a> and <a href=\"modelica://OMChemSim.Examples.OrificePlate.FlowFromPressureDifference\">FlowFromPressureDifference</a>.</p></body></html>"));
  end MS;

  model OrificeFromDialog "Pressure difference and pressure drop of water at an orifice plate, with all the values entered in the dialogs"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Water wat;
    parameter Integer Nc = 1;
    parameter data.GeneralProperties C[Nc] = {wat};
    OMChemSim.Examples.OrificePlate.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 298.15, P_feed = 500000, F_feed = 2500, z_feed = {1}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.OrificePlate.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1, Taps = OMChemSim.Types.OrificeTaps.Corner) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>The feed is given in the tab <b>Feed</b> of S1 and the size of the <a href=\"modelica://OMChemSim.UnitOperations.OrificePlate\">OrificePlate</a> in its tab <b>Orifice Specifications</b>, so the model has no equations besides the connections.</p>
<p><b>Component system:</b> water (Raoult's law)<br><b>Feed:</b> 2500 mol/s (45 kg/s) at 298.15 K and 500000 Pa<br><b>Orifice plate:</b> orifice of 0.1 m in a pipe of 0.2 m, corner taps</p>
<p><b>Results:</b> the pressure difference between the taps is 42285 Pa. Behind the plate a part is recovered: the pressure drop of the stream is 30980 Pa. The discharge coefficient is 0.6049.</p></body></html>"));
  end OrificeFromDialog;

  model FlowFromPressureDifference "Flow of water from the pressure difference measured at an orifice plate"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Water wat;
    parameter Integer Nc = 1;
    parameter data.GeneralProperties C[Nc] = {wat};
    OMChemSim.Examples.OrificePlate.MS S1(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.OrificePlate.MS S2(Nc = Nc, C = C) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.1) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    S1.P = 500000;
    S1.T = 298.15;
    S1.x_pc[1, :] = {1};
    B1.Pdel_tap = 40000;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>An <a href=\"modelica://OMChemSim.UnitOperations.OrificePlate\">OrificePlate</a> as a flow meter: the flow of S1 is not given. The measured pressure difference is given instead, as <b>B1.Pdel_tap</b> in the equation section.</p>
<p><b>Component system:</b> water (Raoult's law)<br><b>Feed:</b> 298.15 K and 500000 Pa<br><b>Orifice plate:</b> orifice of 0.1 m in a pipe of 0.2 m, flange taps<br><b>Measured pressure difference:</b> 40000 Pa</p>
<p><b>Results:</b> the flow is 2429.1 mol/s (43.76 kg/s), and the pressure drop of the stream is 29314 Pa.</p></body></html>"));
  end FlowFromPressureDifference;

  model MSPR "Extension of Material Stream with Peng-Robinson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
    annotation(
      Documentation(info = "<html><head></head><body><p>Non-executable model: <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> property package, used in <a href=\"modelica://OMChemSim.Examples.OrificePlate.NaturalGas\">NaturalGas</a>.</p></body></html>"));
  end MSPR;

  model NaturalGas "Pressure difference of natural gas at an orifice plate (Peng-Robinson)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, prop};
    OMChemSim.Examples.OrificePlate.MSPR S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 2000000, F_feed = 400, z_feed = {0.9, 0.07, 0.03}) annotation(
      Placement(visible = true, transformation(origin = {-70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.Examples.OrificePlate.MSPR S2(Nc = Nc, C = C, Pg = 2000000, Tguess = 300, zguess = {0.9, 0.07, 0.03}) annotation(
      Placement(visible = true, transformation(origin = {70, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    OMChemSim.UnitOperations.OrificePlate B1(Nc = Nc, C = C, Dpipe = 0.2, Dori = 0.12, Zvap = 0.947) annotation(
      Placement(visible = true, transformation(origin = {0, 0}, extent = {{-14, -14}, {14, 14}}, rotation = 0)));
  equation
    connect(S1.Out, B1.In) annotation(
      Line(points = {{-60, 0}, {-14, 0}}, color = {0, 70, 70}));
    connect(B1.Out, S2.In) annotation(
      Line(points = {{14, 0}, {60, 0}}, color = {0, 70, 70}));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Natural gas at 20 bar flows through an <a href=\"modelica://OMChemSim.UnitOperations.OrificePlate\">OrificePlate</a>. The density of the gas is calculated with its compressibility factor <b>Zvap</b>.</p>
<p><b>Component system:</b> methane, ethane, propane (Peng-Robinson)<br><b>Feed:</b> 400 mol/s at 300 K and 2000000 Pa, mole fractions 0.9, 0.07, 0.03<br><b>Orifice plate:</b> orifice of 0.12 m in a pipe of 0.2 m, flange taps, compressibility factor 0.947 (Peng-Robinson)</p>
<p><b>Results:</b> the pressure difference between the taps is 31498 Pa, 1.6 % of the pressure. The pressure drop of the stream is 19846 Pa, and it cools by 0.1 K.</p></body></html>"));
  end NaturalGas;

  annotation(
    Documentation(info = "<html><head></head><body><p>Examples of the <a href=\"modelica://OMChemSim.UnitOperations.OrificePlate\">Orifice Plate</a>:</p><ul><li><a href=\"modelica://OMChemSim.Examples.OrificePlate.OrificeFromDialog\">OrificeFromDialog</a>: pressure difference and pressure drop of water, with all the values entered in the dialogs</li><li><a href=\"modelica://OMChemSim.Examples.OrificePlate.FlowFromPressureDifference\">FlowFromPressureDifference</a>: flow of water from the measured pressure difference</li><li><a href=\"modelica://OMChemSim.Examples.OrificePlate.NaturalGas\">NaturalGas</a>: natural gas with the Peng-Robinson package</li></ul><p>The material streams are <a href=\"modelica://OMChemSim.Examples.OrificePlate.MS\">MS</a> (Raoult's law) and <a href=\"modelica://OMChemSim.Examples.OrificePlate.MSPR\">MSPR</a> (Peng-Robinson).</p></body></html>"));
end OrificePlate;
