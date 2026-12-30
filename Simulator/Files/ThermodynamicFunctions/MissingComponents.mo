within Simulator.Files.ThermodynamicFunctions;

function MissingComponents "Names of the components without the data a thermodynamic package needs, for its warning"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input String name[Nc] "Component names";
  input Boolean available[Nc] "true if the component has the data";
  output String components "For example \"Glycerol, Cyclobutane\"; empty if every component has the data";
algorithm
  components := "";
  for i in 1:Nc loop
    if not available[i] then
      components := (if components == "" then "" else components + ", ") + name[i];
    end if;
  end for;
end MissingComponents;
