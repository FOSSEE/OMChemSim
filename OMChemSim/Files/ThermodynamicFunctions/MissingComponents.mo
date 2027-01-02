within OMChemSim.Files.ThermodynamicFunctions;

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
  annotation(
    Documentation(info = "<html><head></head><body><p>Makes the list of names for a warning. Example: names {\"Water\", \"Glycerol\"} and available {true, false} give \"Glycerol\".</p></body></html>"));
end MissingComponents;
