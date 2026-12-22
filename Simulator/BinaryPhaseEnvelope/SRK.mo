within Simulator.BinaryPhaseEnvelope;
package SRK "Binary phase envelopes (Txy, Pxy) with the Soave-Redlich-Kwong equation of state"
  extends Modelica.Icons.ExamplesPackage;
  model Txy "Bubble and dew temperatures of ethane/propane at constant pressure"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    extends Simulator.BinaryPhaseEnvelope.Cubic.Txy(final eos = Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind.SRK, C = {eth, prop}, P = 101325, kij = Simulator.Files.ThermodynamicFunctions.BIPSRK(Nc, C.CAS));
  end Txy;
  model Pxy "Bubble and dew pressures of ethane/propane at constant temperature"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    extends Simulator.BinaryPhaseEnvelope.Cubic.Pxy(final eos = Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind.SRK, C = {eth, prop}, T = 210, kij = Simulator.Files.ThermodynamicFunctions.BIPSRK(Nc, C.CAS));
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of ethane/propane with the Soave-Redlich-Kwong equation of state and binary interaction parameters from BIPSRK, on the same system and conditions as the <a href=\"modelica://Simulator.BinaryPhaseEnvelope.PR\">PR</a> envelopes so the two can be compared. The equations are in <a href=\"modelica://Simulator.BinaryPhaseEnvelope.Cubic\">Cubic</a>.</p></body></html>"));
end SRK;
