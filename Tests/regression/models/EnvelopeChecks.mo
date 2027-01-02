package EnvelopeChecks "Binary phase envelopes for other mixtures and pressures than those of the library"
  model Pressure10bar "Acetone/methanol at 10 bar with NRTL, Wilson and UNIQUAC: the curves of all three must be close to each other"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Acetone acet;
    parameter data.Methanol meth;
    OMChemSim.BinaryPhaseEnvelope.NRTL.Txy N(C = {acet, meth}, P = 1e6);
    OMChemSim.BinaryPhaseEnvelope.Wilson.Txy W(C = {acet, meth}, P = 1e6);
    OMChemSim.BinaryPhaseEnvelope.UNIQUAC.Txy U(comp = {acet, meth}, P = 1e6);
  equation
    assert(max(abs({N.Tbubl[2 * i - 1] - W.Tbubl[i] for i in 1:21})) < 0.5, "NRTL and Wilson differ");
    assert(max(abs(N.Tbubl - U.Tbubl)) < 0.5, "NRTL and UNIQUAC differ");
    assert(abs(N.y1[1]) < 1e-9 and abs(N.y1[41] - 1) < 1e-9, "Wrong ends of the dew curve");
  end Pressure10bar;

  model AgainstStream "Propane/n-butane at 15 bar with Peng-Robinson: the envelope must agree with a stream at its bubble point"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    parameter data.GeneralProperties C[2] = {prop, but};
    OMChemSim.BinaryPhaseEnvelope.PR.Txy E(C = C, P = 1.5e6);
    OMChemSim.Examples.Distillation.MSPR S(Nc = 2, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 1.5e6, xvap_feed = 0, F_feed = 100, z_feed = {0.5, 0.5});
  equation
    assert(abs(E.Tbubl[11] - S.T) < 1e-4, "Bubble temperatures: envelope " + String(E.Tbubl[11]) + " K, stream " + String(S.T) + " K");
    assert(abs(E.y1[11] - 0.5 * S.K_c[1]) < 1e-5, "Vapour compositions differ");
  end AgainstStream;
end EnvelopeChecks;
