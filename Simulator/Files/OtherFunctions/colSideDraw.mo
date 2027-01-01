within Simulator.Files.OtherFunctions;

function colSideDraw "Side draw of every stage of a column; stops with a message if the stages are not possible"
  extends Modelica.Icons.Function;
  input Integer Nt "Number of stages";
  input Integer Nout "Number of side draws";
  input Integer OutT_s[Nout] "Stage of each side draw";
  input Simulator.Types.SideDrawPhase OutPhase_s[Nout] "Phase of each side draw";
  output Integer Draw_t[Nt] "0: no side draw, 1: liquid, 2: vapour";
algorithm
  Draw_t := fill(0, Nt);
  for i in 1:Nout loop
    assert(OutT_s[i] > 1 and OutT_s[i] < Nt, "Distillation column: side draw " + String(i) + " leaves stage " + String(OutT_s[i]) + " (OutT_s), but a side draw is only possible from the trays, stages 2 to " + String(Nt - 1) + ". The products of the condenser and the reboiler are the distillate and the bottoms.");
    assert(Draw_t[OutT_s[i]] == 0, "Distillation column: two side draws leave stage " + String(OutT_s[i]) + " (OutT_s). A stage can have one side draw only. To divide a side draw, connect it to a splitter.");
    Draw_t[OutT_s[i]] := if OutPhase_s[i] == Simulator.Types.SideDrawPhase.Vapour then 2 else 1;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Returns for each stage whether a side draw leaves it, and which phase. Stage 1 is the condenser, and the last stage is the reboiler. The simulation stops with a message if a side draw leaves the condenser or the reboiler, if its stage does not exist, or if two side draws leave the same stage.</p></body></html>"));
end colSideDraw;
