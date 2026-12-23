package HeatExchangerChecks "Checks for the shell and tube heat exchanger"
  model TriangleLayout "Shell and tube example with a triangular tube layout: the triangle correlations must be used (pitch factor Cx = 1.154; before the fix a triangular layout silently fell through to the rotated-square ones, Cx = 1.414)"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(TubePattern = Simulator.Types.TubeLayout.Triangle));
  equation
    assert(abs(B1.Cx - 1.154) < 1e-12, "Triangular layout uses Cx = " + String(B1.Cx) + ", expected 1.154");
  end TriangleLayout;
  model OldTextOptions "Shell and tube example with FlowDirection = CoCurrent, TubeFluid = Hot and TubePattern = RotatedSquare but the deprecated Mode = \"CounterCurrent\", Case = \"Cold in Tube\" and Layout = \"Triangle\": the text options must win, giving exactly the results of TriangleLayout"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(FlowDirection = Simulator.Types.FlowArrangement.CoCurrent, TubeFluid = Simulator.Types.TubeSideFluid.Hot, TubePattern = Simulator.Types.TubeLayout.RotatedSquare, Mode = "CounterCurrent", Case = "Cold in Tube", Layout = "Triangle"));
  equation
    assert(abs(B1.Cx - 1.154) < 1e-12, "Layout = \"Triangle\" did not select the triangular layout: Cx = " + String(B1.Cx));
  end OldTextOptions;

  model MisspeltMode "Heat exchanger with Mode = \"Counter Current\": was silently co-current (or short of equations) before; must now be rejected"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Mode = "Counter Current"));
  end MisspeltMode;

  model MisspeltCase "Heat exchanger with Case = \"Cold in tube\": was silently hot fluid in the tubes before; must now be rejected"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Case = "Cold in tube"));
  end MisspeltCase;

  model MisspeltLayout "Heat exchanger with Layout = \"Rotated triangle\": was silently a rotated square layout before; must now be rejected"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(Layout = "Rotated triangle"));
  end MisspeltLayout;
end HeatExchangerChecks;
