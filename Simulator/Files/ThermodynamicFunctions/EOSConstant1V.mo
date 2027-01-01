within Simulator.Files.ThermodynamicFunctions;

function EOSConstant1V "Attraction parameter of a mixture, for the Redlich-Kwong equation of state"
  extends Modelica.Icons.Function;
  input Integer NOC;
  input Real compMolFrac[NOC];
  input Real a_ij[NOC, NOC];
  output Real amv;
protected
  Real amvv[NOC];
algorithm
  for i in 1:NOC loop
    amvv[i] := sum(compMolFrac[i] .* compMolFrac[:] .* a_ij[i, :]);
  end for;
  amv := sum(amvv[:]);
  annotation(
    Documentation(info = "<html><head></head><body><p>a = &Sigma;<sub>i</sub> &Sigma;<sub>j</sub> x<sub>i</sub> x<sub>j</sub> a<sub>ij</sub></p><p>The library no longer uses it. It is kept for existing models.</p></body></html>"));
end EOSConstant1V;
