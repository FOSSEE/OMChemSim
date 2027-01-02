within OMChemSim.Files.ThermodynamicFunctions;

function EOSConstants "Attraction parameter a of each component, for the Redlich-Kwong equation of state"
  extends Modelica.Icons.Function;
  input Integer NOC;
  input Real Tc[NOC], Pc[NOC];
  input Real T;
  output Real a[NOC];
  protected parameter Real R_gas = 8.314;
algorithm
  for i in 1:NOC loop
    a[i] := 0.42748 * R_gas ^ 2 * (Tc[i] ^ 2.5 / (Pc[i] * T ^ 0.5));
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>a<sub>i</sub> = 0.42748 R<sup>2</sup> T<sub>c</sub><sup>2.5</sup> / (P<sub>c</sub> T<sup>0.5</sup>)</p><p>The library no longer uses it. It is kept for existing models.</p></body></html>"));
end EOSConstants;
