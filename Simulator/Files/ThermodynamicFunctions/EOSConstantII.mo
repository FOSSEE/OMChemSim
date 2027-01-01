within Simulator.Files.ThermodynamicFunctions;

function EOSConstantII "Volume parameter b of each component, for the Redlich-Kwong equation of state"
  extends Modelica.Icons.Function;
  input Integer NOC;
  input Real Tc[NOC], Pc[NOC];
  input Real T;
  output Real b[NOC];
  protected parameter Real R_gas = 8.314;
algorithm
  for i in 1:NOC loop
    b[i] := 0.08664 * R_gas * (Tc[i] / Pc[i]);
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>b<sub>i</sub> = 0.08664 R T<sub>c</sub> / P<sub>c</sub></p><p>The library no longer uses it. It is kept for existing models.</p></body></html>"));
end EOSConstantII;
