package SideDrawChecks "Side draws of the distillation column. The reference values in the checks come from an independent column model (bubble-point method in Python, Raoult's law and the same ChemSep correlations)"
  partial model Base "Benzene/toluene/o-xylene, 12 stages, feed on stage 6"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Benzene benz;
    parameter data.Toluene tol;
    parameter data.Oxylene xyl;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {benz, tol, xyl};
    parameter Integer Nd "Number of side draws";
    parameter Real z[Nc] = {0.33, 0.34, 0.33};
    OMChemSim.Examples.Distillation.DistColumn B1(Nc = Nc, C = C, Nt = 12, Ni = 1, InT_s = {6}, Nout = Nd);
    OMChemSim.Examples.Distillation.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 298.15, F_feed = 100, z_feed = z);
    OMChemSim.Examples.Distillation.MS S2(Nc = Nc, C = C) "Distillate", S3(Nc = Nc, C = C) "Bottoms", W[Nd](each Nc = Nc, each C = C) "Side draws";
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Out_s, W.In);
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    for i in 1:Nc loop
      assert(abs(S2.F_pc[1, i] + S3.F_pc[1, i] + sum(W[:].F_pc[1, i]) - 100 * z[i]) < 1e-5, "Material balance of component " + String(i) + " not closed");
    end for;
    assert(abs(S2.F_p[1] * S2.H_p[1] + S3.F_p[1] * S3.H_p[1] + sum(W[j].F_p[1] * W[j].H_p[1] for j in 1:Nd) + B1.Cduty.Q + B1.Rduty.Q - 100 * S1.H_p[1]) < 1, "Energy balance not closed");
  end Base;

  model Liquid "Liquid side draw above the feed; the phase is the default"
    extends Base(Nd = 1, B1(OutT_s = {4}));
  equation
    B1.RR = 4;
    S3.F_p[1] = 34;
    W[1].F_p[1] = 33;
    assert(W[1].xvap < 1e-6 and max(abs(W[1].x_pc[1, :] - {0.24331669, 0.70347271, 0.0532106})) < 1e-6, "Side draw " + String(W[1].x_pc[1, 2]) + " toluene");
    assert(abs(B1.Cduty.Q / 5290017.69 - 1) < 1e-6 and abs(B1.Rduty.Q / (-6848318.51) - 1) < 1e-6, "Duties " + String(B1.Cduty.Q) + ", " + String(B1.Rduty.Q) + " W");
  end Liquid;

  model Three "Liquid, vapour and liquid side draws"
    extends Base(Nd = 3, B1(OutT_s = {3, 7, 10}, OutPhase_s = {OMChemSim.Types.SideDrawPhase.Liquid, OMChemSim.Types.SideDrawPhase.Vapour, OMChemSim.Types.SideDrawPhase.Liquid}));
  equation
    B1.RR = 4;
    S3.F_p[1] = 30;
    W[1].F_p[1] = 10;
    W[2].F_p[1] = 15;
    W[3].F_p[1] = 15;
    assert(abs(W[1].x_pc[1, 2] - 0.51877871) < 1e-6 and abs(W[2].x_pc[1, 2] - 0.69911958) < 1e-6 and abs(W[3].x_pc[1, 2] - 0.51158939) < 1e-6, "Side draws " + String(W[1].x_pc[1, 2]) + ", " + String(W[2].x_pc[1, 2]) + ", " + String(W[3].x_pc[1, 2]) + " toluene");
  end Three;

  model PartialCondenser "Vapour side draw, given by OutPhase, and a partial condenser"
    extends Base(Nd = 1, B1(OutT_s = {8}, OutPhase = OMChemSim.Types.SideDrawPhase.Vapour, CondType = OMChemSim.Types.CondenserType.Partial));
  equation
    B1.RR = 4;
    S3.F_p[1] = 34;
    W[1].F_p[1] = 33;
    assert(W[1].xvap > 1 - 1e-6 and abs(W[1].x_pc[1, 2] - 0.77584371) < 1e-6 and abs(S2.x_pc[1, 1] - 0.89377297) < 1e-6, "Side draw " + String(W[1].x_pc[1, 2]) + " toluene");
  end PartialCondenser;

  model AlmostAll "The side draw takes almost all the liquid of stage 4: 3.3 mol/s are left"
    extends Base(Nd = 1, z = {0.1, 0.6, 0.3}, B1(OutT_s = {4}));
  equation
    B1.RR = 8;
    S3.F_p[1] = 34;
    W[1].F_p[1] = 58;
    assert(abs(W[1].x_pc[1, 2] - 0.79797362) < 1e-6 and abs(B1.tray[3].Fliq_s[2] - 3.261) < 1e-3, "Side draw " + String(W[1].x_pc[1, 2]) + " toluene, liquid left " + String(B1.tray[3].Fliq_s[2]) + " mol/s");
  end AlmostAll;

  model Purity "Mole fraction in the side draw given; its flow is calculated"
    extends Base(Nd = 1, B1(OutT_s = {8}, OutPhase_s = {OMChemSim.Types.SideDrawPhase.Vapour}));
  equation
    B1.RR = 4;
    S3.F_p[1] = 34;
    W[1].x_pc[1, 2] = 0.8;
  end Purity;

  model PR "Two side draws from a propane/isobutane/butane column at 15 bar (Peng-Robinson)"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Propane c3;
    parameter data.Isobutane ic4;
    parameter data.Nbutane nc4;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c3, ic4, nc4};
    OMChemSim.Examples.Distillation.DistColumnPR B1(Nc = Nc, C = C, Nt = 12, Ni = 1, InT_s = {6}, Nout = 2, OutT_s = {4, 9}, OutPhase_s = {OMChemSim.Types.SideDrawPhase.Liquid, OMChemSim.Types.SideDrawPhase.Vapour}, Pg = 1.5e6);
    OMChemSim.Examples.Distillation.MSPR S1(Nc = Nc, C = C, IsFeed = true, P_feed = 1.5e6, T_feed = 320, F_feed = 100, z_feed = {0.3, 0.4, 0.3}), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C), W[2](each Nc = Nc, each C = C);
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    connect(B1.Out_s, W.In);
    B1.condenser.P = 1.5e6;
    B1.reboiler.P = 1.5e6;
    B1.RR = 3;
    S3.F_p[1] = 40;
    W[1].F_p[1] = 20;
    W[2].F_p[1] = 15;
    assert(abs(S2.F_p[1] * S2.H_p[1] + S3.F_p[1] * S3.H_p[1] + sum(W[j].F_p[1] * W[j].H_p[1] for j in 1:2) + B1.Cduty.Q + B1.Rduty.Q - 100 * S1.H_p[1]) < 1, "Energy balance not closed");
  end PR;

  model FromCondenser "Side draw from stage 1: must be rejected"
    extends Liquid(B1(OutT_s = {1}));
  end FromCondenser;

  model TwoFromOneStage "Two side draws from one stage: must be rejected"
    extends Three(B1(OutT_s = {3, 7, 7}));
  end TwoFromOneStage;

  model TooLarge "More liquid drawn than the stage has: must be rejected"
    extends Base(Nd = 1, z = {0.1, 0.6, 0.3}, B1(OutT_s = {4}));
  equation
    B1.RR = 8;
    S3.F_p[1] = 22;
    W[1].F_p[1] = 70;
  end TooLarge;
end SideDrawChecks;
