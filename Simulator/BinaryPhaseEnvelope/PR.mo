within Simulator.BinaryPhaseEnvelope;
package PR "Binary phase envelopes (Txy, Pxy) with the Peng-Robinson equation of state"
  extends Modelica.Icons.ExamplesPackage;
  model Txy "Bubble and dew temperatures of ethane/propane at constant pressure"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    extends Simulator.BinaryPhaseEnvelope.Cubic.Txy(final eos = Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind.PR, C = {eth, prop}, P = 101325, kij = Simulator.Files.ThermodynamicFunctions.BIPPR(Nc, C.CAS));
  end Txy;
  model Pxy "Bubble and dew pressures of ethane/propane at constant temperature"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    extends Simulator.BinaryPhaseEnvelope.Cubic.Pxy(final eos = Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind.PR, C = {eth, prop}, T = 210, kij = Simulator.Files.ThermodynamicFunctions.BIPPR(Nc, C.CAS));
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of ethane/propane with the Peng-Robinson equation of state and binary interaction parameters from BIPPR. The equations are in <a href=\"modelica://Simulator.BinaryPhaseEnvelope.Cubic\">Cubic</a>.</p></body></html>"));
end PR;
