within OMChemSim.Files.ThermodynamicFunctions;

  function FindString "Position of a text in a list"
    extends Modelica.Icons.Function;
    input String Comp_A[:];
    input String Comp;
    output Integer Int;
  protected
    Integer i, Len = size(Comp_A, 1);
  algorithm
    Int := -1;
    i := 1;
    while Int == (-1) and i <= Len loop
      if Comp_A[i] == Comp then
        Int := i;
      end if;
      i := i + 1;
    end while;
    annotation(
      Documentation(info = "<html><head></head><body><p>Position of the text <code>Comp</code> in the list <code>Comp_A</code>, or -1 if it is not in the list. The functions for the interaction parameters use it to find a pair of components.</p></body></html>"));
  end FindString;
