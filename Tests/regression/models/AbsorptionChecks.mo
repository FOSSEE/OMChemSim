package AbsorptionChecks "Absorption column checks"
  extends Modelica.Icons.ExamplesPackage;

  model AgainstMESH "The absorption example against an independent MESH solution (Python, scipy fsolve; exact enthalpy integrals)"
    extends Simulator.Examples.Absorption.AbsorptionSimulation;
    Real err[5];
  equation
    err[1] = abs(S3.F_p[1] / 25.617427069961273 - 1);
    err[2] = abs(S3.x_pc[1, 1] / 0.08047877884860405 - 1);
    err[3] = abs(S4.x_pc[1, 1] / 0.37630519328768275 - 1);
    err[4] = abs(B1.tray[1].T - 346.18986356321403) / 346.19;
    err[5] = abs(B1.tray[10].T - 329.9189896983964) / 329.92;
    assert(max(err) < 1e-5, "Absorption column differs from the MESH reference: " + String(max(err)));
  end AgainstMESH;

  model PressureProfile "As the example with the gas fed 20 kPa above the top pressure: tray pressures must be linear from the first to the last tray"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter Integer Nc = 3;
    parameter data.Acetone acet;
    parameter data.Air air;
    parameter data.Water wat;
    parameter data.GeneralProperties C[Nc] = {acet, air, wat};
    Simulator.Examples.Absorption.MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C);
    Simulator.Examples.Absorption.MS S3(Nc = Nc, C = C, HalfVapourGuess = true), S4(Nc = Nc, C = C, HalfVapourGuess = true);
    Simulator.Examples.Absorption.AbsColumn B1(Nc = Nc, C = C, Nt = 10);
    Real dP[10];
  equation
    connect(B1.Out_Bot, S4.In); connect(B1.Out_Top, S3.In); connect(S2.Out, B1.In_Bot); connect(S1.Out, B1.In_Top);
    S1.P = 101325; S1.T = 325; S1.F_p[1] = 30; S1.x_pc[1, :] = {0, 0, 1};
    S2.P = 121325; S2.T = 335; S2.F_p[1] = 30; S2.x_pc[1, :] = {0.5, 0.5, 0};
    for i in 1:10 loop
      dP[i] = B1.tray[i].P - (S1.P + (i - 1) * (S2.P - S1.P) / 9);
    end for;
    assert(max(abs(dP)) < 1e-6, "Tray pressures are not linear between the top and the bottom");
  end PressureProfile;
end AbsorptionChecks;
