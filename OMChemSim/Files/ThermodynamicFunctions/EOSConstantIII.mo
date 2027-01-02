within OMChemSim.Files.ThermodynamicFunctions;

function EOSConstantIII "Attraction parameter of each pair, for the Redlich-Kwong equation of state"
  extends Modelica.Icons.Function;
  input Integer NOC;
  input Real a[NOC];
  output Real a_ij[NOC, NOC];
algorithm
  for i in 1:NOC loop
    a_ij[i, :] := (a[i] .* a[:]) .^ 0.5;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>a<sub>ij</sub> = (a<sub>i</sub> a<sub>j</sub>)<sup>0.5</sup></p><p>The library no longer uses it. It is kept for existing models.</p></body></html>"));
end EOSConstantIII;
