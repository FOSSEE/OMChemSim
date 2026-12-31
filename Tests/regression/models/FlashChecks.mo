package FlashChecks "Flash unit: feeds with only one phase at the separation conditions. Before, the outlet of the absent phase had mole fractions of 0 and its stream stopped with a division by zero"
  partial model BenzeneToluene "Equimolar benzene/toluene, 100 mol/s at 368 K and 1 atm (two-phase)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {benz, tol};
    parameter Real Tf = 368 "Feed temperature";
    Simulator.Examples.Flash.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = Tf, P_feed = 101325, F_feed = 100, z_feed = {0.5, 0.5});
    Simulator.Examples.Flash.MS S2(Nc = Nc, C = C) "Liquid", S3(Nc = Nc, C = C) "Vapour";
    Simulator.Examples.Flash.FlashSep B1(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out1, S3.In);
    connect(B1.Out2, S2.In);
    assert(abs(S2.F_p[1] + S3.F_p[1] - 100) < 1e-9 and max(abs(S2.F_pc[1, :] + S3.F_pc[1, :] - {50, 50})) < 1e-6, "Material balance not closed");
  end BenzeneToluene;

  model AllLiquid "Feed at 350 K: everything leaves as liquid"
    extends BenzeneToluene(Tf = 350);
  equation
    assert(abs(S2.F_p[1] - 100) < 1e-9 and abs(S3.F_p[1]) < 1e-9 and S2.xvap < 1e-9, "Liquid " + String(S2.F_p[1]) + " mol/s");
    assert(abs(S2.H_p[1] / S1.H_p[1] - 1) < 1e-9, "The liquid must be the unchanged feed");
  end AllLiquid;

  model AllVapour "Feed at 385 K: everything leaves as vapour"
    extends BenzeneToluene(Tf = 385);
  equation
    assert(abs(S3.F_p[1] - 100) < 1e-9 and abs(S2.F_p[1]) < 1e-9 and S3.xvap > 1 - 1e-9, "Vapour " + String(S3.F_p[1]) + " mol/s");
    assert(abs(S3.H_p[1] / S1.H_p[1] - 1) < 1e-9, "The vapour must be the unchanged feed");
  end AllVapour;

  model CondensedAtTdef "Two-phase feed, separation temperature of 350 K: all liquid"
    extends BenzeneToluene(B1(BTdef = true, Tdef = 350));
  equation
    assert(abs(S2.F_p[1] - 100) < 1e-9 and abs(S2.T - 350) < 1e-9, "Liquid " + String(S2.F_p[1]) + " mol/s at " + String(S2.T) + " K");
  end CondensedAtTdef;

  model GasPR "Natural gas separator (Peng-Robinson) operated at 400 K: only gas"
    extends Simulator.Examples.Flash.NaturalGasSeparator(B1(BTdef = true, Tdef = 400));
  equation
    assert(abs(S3.F_p[1] - 100) < 1e-6 and S3.xvap > 1 - 1e-9, "Vapour " + String(S3.F_p[1]) + " mol/s");
  end GasPR;
end FlashChecks;
