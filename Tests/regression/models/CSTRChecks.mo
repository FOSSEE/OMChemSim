package CSTRChecks "Checks for the CSTR model"
  model WithNRTL "CSTRBase combined with NRTL instead of Raoult's law (CSTR example 2 at 330 K, liquid-phase reaction): it must build, give activity coefficients other than 1 and conserve mass"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    model Reactor "CSTR with NRTL"
      extends Simulator.UnitOperations.CSTRBase;
      extends Simulator.Files.ThermodynamicPackages.NRTL;
    end Reactor;
    parameter data.Aceticacid aca;
    parameter data.Methanol meth;
    parameter data.Methylacetate mea;
    parameter data.Water wat;
    parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};
    parameter Integer Nc = 4;
    Simulator.Examples.CSTR.MS S1(C = C, Nc = Nc), S2(C = C, Nc = Nc);
    Reactor B1(Af_r = {0.2}, BC_r = {1}, C = C, Coef_cr = {{-1}, {-1}, {1}, {1}}, DO_cr = {{1}, {0}, {0}, {0}}, Ef_r = {0}, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Nc = Nc, Nr = 1, Pdel = 0, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Tdef = 330, V = 1);
  equation
    connect(B1.Out, S2.In);
    connect(S1.Out, B1.In);
    S1.T = 330;
    S1.P = 101325;
    S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
    S1.F_p[1] = 100;
//The database molecular weights balance this reaction to about 1 part in 1e6 (92.0939 vs 92.0938 g/mol)
    assert(abs(S2.Fm_p[1] - S1.Fm_p[1]) < 1e-5 * S1.Fm_p[1], "Mass is not conserved in the reactor");
    assert(max(abs(B1.gma_c .- 1)) > 1e-3, "Activity coefficients are all 1: the NRTL package is not used");
  end WithNRTL;
end CSTRChecks;
