package HeatExchangerChecks "Checks for the shell and tube heat exchanger"
  model TriangleLayout "Shell and tube example with a triangular tube layout: the triangle correlations must be used (pitch factor Cx = 1.154; before the fix a triangular layout silently fell through to the rotated-square ones, Cx = 1.414)"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Layout = "Triangle"));
  equation
    assert(abs(B1.Cx - 1.154) < 1e-12, "Triangular layout uses Cx = " + String(B1.Cx) + ", expected 1.154");
  end TriangleLayout;
end HeatExchangerChecks;
