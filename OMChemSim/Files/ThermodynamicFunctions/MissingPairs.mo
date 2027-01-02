within OMChemSim.Files.ThermodynamicFunctions;

function MissingPairs "Names of the pairs without interaction parameters, for the warnings of the activity coefficient packages"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input String name[Nc] "Component names";
  input Real A[Nc, Nc] "Interaction parameters";
  output String pairs "For example \"Ethanol/1-butanol, Water/1-butanol\"; empty if every pair has parameters";
algorithm
  pairs := "";
  for i in 1:Nc loop
    for j in i + 1:Nc loop
      if name[i] <> name[j] and A[i, j] == 0 and A[j, i] == 0 then
        pairs := (if pairs == "" then "" else pairs + ", ") + name[i] + "/" + name[j];
      end if;
    end for;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Makes the list of names for the warning of NRTL, Wilson and UNIQUAC. A pair counts as missing if both of its interaction parameters are 0.</p></body></html>"));
end MissingPairs;
