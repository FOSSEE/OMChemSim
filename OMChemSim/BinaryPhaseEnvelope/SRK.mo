within OMChemSim.BinaryPhaseEnvelope;
package SRK "Binary phase envelopes (Txy, Pxy) with the Soave-Redlich-Kwong equation of state"
  extends Modelica.Icons.ExamplesPackage;
  model Txy "Bubble and dew temperatures of ethane/propane at constant pressure"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    extends OMChemSim.BinaryPhaseEnvelope.Cubic.Txy(final eos = OMChemSim.Files.ThermodynamicFunctions.CubicEOS.Kind.SRK, C = {eth, prop}, P = 101325, kij = OMChemSim.Files.ThermodynamicFunctions.BIPSRK(Nc, C.CAS));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew temperatures of ethane and propane at constant pressure, 101325 Pa by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Tbubl</code> over <code>x1</code> and <code>Tdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>P</code> or <code>C</code>.</p></body></html>"));
  end Txy;
  model Pxy "Bubble and dew pressures of ethane/propane at constant temperature"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    extends OMChemSim.BinaryPhaseEnvelope.Cubic.Pxy(final eos = OMChemSim.Files.ThermodynamicFunctions.CubicEOS.Kind.SRK, C = {eth, prop}, T = 210, kij = OMChemSim.Files.ThermodynamicFunctions.BIPSRK(Nc, C.CAS));
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew pressures of ethane and propane at constant temperature, 210 K by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Pbubl</code> over <code>x1</code> and <code>Pdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>T</code> or <code>C</code>.</p></body></html>"));
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of ethane/propane with the Soave-Redlich-Kwong equation of state and binary interaction parameters from BIPSRK, on the same system and conditions as the <a href=\"modelica://OMChemSim.BinaryPhaseEnvelope.PR\">PR</a> envelopes so the two can be compared. The equations are in <a href=\"modelica://OMChemSim.BinaryPhaseEnvelope.Cubic\">Cubic</a>.</p></body></html>"));
end SRK;
