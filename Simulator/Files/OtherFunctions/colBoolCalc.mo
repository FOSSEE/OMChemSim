within Simulator.Files.OtherFunctions;

function colBoolCalc "Stages of a column that have a feed; stops with a message if the feed stages are not possible"
  extends Modelica.Icons.Function;
  //column boolean calculator
  input Integer noOfStages, noOfExCons, exConStages[noOfExCons];
  output Boolean bool[noOfStages];
algorithm
  assert(noOfStages >= 3, "Distillation column: Nt = " + String(noOfStages) + " is too small. A column needs at least 3 stages: the condenser, one tray and the reboiler.");
  for i in 1:noOfExCons loop
    assert(exConStages[i] >= 1 and exConStages[i] <= noOfStages, "Distillation column: feed " + String(i) + " enters stage " + String(exConStages[i]) + " (InT_s), but the column only has the stages 1 (condenser) to " + String(noOfStages) + " (reboiler).");
    for j in 1:i - 1 loop
      assert(exConStages[i] <> exConStages[j], "Distillation column: the feeds " + String(j) + " and " + String(i) + " both enter stage " + String(exConStages[i]) + " (InT_s). A stage can have one feed only: combine the two streams in a mixer first.");
    end for;
  end for;
  bool := fill(false, noOfStages);
  for i in 1:noOfExCons loop
    bool[exConStages[i]] := true;
  end for;
end colBoolCalc;
