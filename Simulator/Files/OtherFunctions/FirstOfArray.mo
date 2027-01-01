within Simulator.Files.OtherFunctions;

function FirstOfArray "false for the second and later elements of an array of components, so that a message is given only once"
  extends Modelica.Icons.Function;
  input String name "Instance name, from getInstanceName(): for example Flowsheet.Column.tray[3]";
  output Boolean first "true if every index in the name is 1, or if it has none";
protected
  Integer n = Modelica.Utilities.Strings.length(name);
  Integer k "Position after [ or a comma inside the brackets";
  Boolean inside = false;
algorithm
  first := true;
  k := 0;
  for i in 1:n loop
    if inside and (Modelica.Utilities.Strings.substring(name, i, i) == "]" or Modelica.Utilities.Strings.substring(name, i, i) == ",") then
      first := first and Modelica.Utilities.Strings.substring(name, k, i - 1) == "1";
      inside := Modelica.Utilities.Strings.substring(name, i, i) == ",";
      k := i + 1;
    elseif Modelica.Utilities.Strings.substring(name, i, i) == "[" then
      inside := true;
      k := i + 1;
    end if;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>A warning inside a model appears once for each element of an array, for example for all trays of a column. With this function, only the first element gives the warning:</p><pre>assert(ok or not FirstOfArray(getInstanceName()), \"...\", AssertionLevel.warning);</pre></body></html>"));
end FirstOfArray;
