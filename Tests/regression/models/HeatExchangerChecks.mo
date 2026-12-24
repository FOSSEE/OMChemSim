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

  model HotInTubes "Shell and tube example with the hot fluid in the tubes: the tube-side pressure drop must be friction factor x length / diameter x passes x dynamic pressure, with the velocity from the stream's flow (before the fix the dynamic pressure divided instead: 0.09 Pa)"
    extends Simulator.Examples.HeatExchanger.ShellnTubeHXSimulation(B1(TubeFluid = Simulator.Types.TubeSideFluid.Hot));
    Real Fm(unit = "kg/s") = S1.F_p[1] * sum(S1.x_pc[1, :] .* C.MW) * 1e-3 "Hot stream";
    Real v(unit = "m/s") = Fm / B1.rho_h / (B1.Nts / B1.nt * Modelica.Constants.pi / 4 * (B1.Di * 1e-3) ^ 2) "Velocity in the tubes of one pass";
    Real dP(unit = "Pa") = B1.f * B1.L / (B1.Di * 1e-3) * B1.nt * B1.rho_h * v ^ 2 / 2;
  equation
    assert(abs(B1.Pdelt / dP - 1) < 5e-3, "Tube-side pressure drop " + String(B1.Pdelt) + " Pa, by hand " + String(dP));
    assert(dP > 1e3 and dP < 1e5, "Hand calculation out of the expected range");
  end HotInTubes;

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
