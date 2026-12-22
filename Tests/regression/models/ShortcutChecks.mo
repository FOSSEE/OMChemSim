package ShortcutChecks "ShortcutColumn cases beyond the example: partial condenser, liquid and vapour feeds, non-key components"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Material stream with Raoult's law"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  end MS;
  model SC "Shortcut column with Raoult's law"
    extends Simulator.UnitOperations.ShortcutColumn;
    extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  end SC;
  model Partial
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Benzene c1;
    parameter Simulator.Files.ChemsepDatabase.Toluene c2;
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {c1, c2};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    Simulator.Streams.EnergyStream E1, E2;
    SC B1(Nc = Nc, C = C, HKey = 2, LKey = 1, CondType = Simulator.Types.CondenserType.Partial);
    Real dEc "Condenser energy balance residual, relative";
    Real dEt "Overall energy balance residual, relative";
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 101325; S1.T = 370; S1.x_pc[1, :] = {0.5, 0.5}; S1.F_p[1] = 100;
    B1.Preb = 101325; B1.Pcond = 101325;
    B1.x_pc[2, B1.LKey] = 0.01; B1.x_pc[3, B1.HKey] = 0.01; B1.RR = 2;
    dEc = abs(B1.Fvaprec * B1.Hvapcond - B1.Qc - B1.F_p[3] * B1.H_p[3] - B1.Fliqrec * B1.Hliqcond) / max(abs(B1.Qc), 1);
    dEt = abs(S1.F_p[1] * S1.H_p[1] + B1.Qr - B1.Qc - S3.F_p[1] * S3.H_p[1] - S2.F_p[1] * S2.H_p[1]) / max(abs(B1.Qr), 1);
    assert(dEc < 1e-8 and dEt < 1e-8, "Shortcut column energy balances do not close");
  end Partial;
  model LiquidFeed
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Benzene c1;
    parameter Simulator.Files.ChemsepDatabase.Toluene c2;
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {c1, c2};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    Simulator.Streams.EnergyStream E1, E2;
    SC B1(Nc = Nc, C = C, HKey = 2, LKey = 1, CondType = Simulator.Types.CondenserType.Total);
    Real dEc "Condenser energy balance residual, relative";
    Real dEt "Overall energy balance residual, relative";
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 101325; S1.T = 360; S1.x_pc[1, :] = {0.4, 0.6}; S1.F_p[1] = 100;
    B1.Preb = 101325; B1.Pcond = 101325;
    B1.x_pc[2, B1.LKey] = 0.02; B1.x_pc[3, B1.HKey] = 0.02; B1.RR = 3;
    dEc = abs(B1.Fvaprec * B1.Hvapcond - B1.Qc - B1.F_p[3] * B1.H_p[3] - B1.Fliqrec * B1.Hliqcond) / max(abs(B1.Qc), 1);
    dEt = abs(S1.F_p[1] * S1.H_p[1] + B1.Qr - B1.Qc - S3.F_p[1] * S3.H_p[1] - S2.F_p[1] * S2.H_p[1]) / max(abs(B1.Qr), 1);
    assert(dEc < 1e-8 and dEt < 1e-8, "Shortcut column energy balances do not close");
  end LiquidFeed;
  model HeavyNonKey
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Benzene c1;
    parameter Simulator.Files.ChemsepDatabase.Toluene c2;
    parameter Simulator.Files.ChemsepDatabase.Oxylene c3;
    parameter Integer Nc = 3;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {c1, c2, c3};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    Simulator.Streams.EnergyStream E1, E2;
    SC B1(Nc = Nc, C = C, HKey = 2, LKey = 1, CondType = Simulator.Types.CondenserType.Total);
    Real dEc "Condenser energy balance residual, relative";
    Real dEt "Overall energy balance residual, relative";
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 101325; S1.T = 370; S1.x_pc[1, :] = {0.3, 0.4, 0.3}; S1.F_p[1] = 100;
    B1.Preb = 101325; B1.Pcond = 101325;
    B1.x_pc[2, B1.LKey] = 0.01; B1.x_pc[3, B1.HKey] = 0.01; B1.RR = 3;
    dEc = abs(B1.Fvaprec * B1.Hvapcond - B1.Qc - B1.F_p[3] * B1.H_p[3] - B1.Fliqrec * B1.Hliqcond) / max(abs(B1.Qc), 1);
    dEt = abs(S1.F_p[1] * S1.H_p[1] + B1.Qr - B1.Qc - S3.F_p[1] * S3.H_p[1] - S2.F_p[1] * S2.H_p[1]) / max(abs(B1.Qr), 1);
    assert(dEc < 1e-8 and dEt < 1e-8, "Shortcut column energy balances do not close");
  end HeavyNonKey;
  model LightNonKey
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Nhexane c1;
    parameter Simulator.Files.ChemsepDatabase.Nheptane c2;
    parameter Simulator.Files.ChemsepDatabase.Noctane c3;
    parameter Integer Nc = 3;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {c1, c2, c3};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C), S3(Nc = Nc, C = C);
    Simulator.Streams.EnergyStream E1, E2;
    SC B1(Nc = Nc, C = C, HKey = 3, LKey = 2, CondType = Simulator.Types.CondenserType.Total);
    Real dEc "Condenser energy balance residual, relative";
    Real dEt "Overall energy balance residual, relative";
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 101325; S1.T = 380; S1.x_pc[1, :] = {0.2, 0.5, 0.3}; S1.F_p[1] = 100;
    B1.Preb = 101325; B1.Pcond = 101325;
    B1.x_pc[2, B1.LKey] = 0.01; B1.x_pc[3, B1.HKey] = 0.01; B1.RR = 4;
    dEc = abs(B1.Fvaprec * B1.Hvapcond - B1.Qc - B1.F_p[3] * B1.H_p[3] - B1.Fliqrec * B1.Hliqcond) / max(abs(B1.Qc), 1);
    dEt = abs(S1.F_p[1] * S1.H_p[1] + B1.Qr - B1.Qc - S3.F_p[1] * S3.H_p[1] - S2.F_p[1] * S2.H_p[1]) / max(abs(B1.Qr), 1);
    assert(dEc < 1e-8 and dEt < 1e-8, "Shortcut column energy balances do not close");
  end LightNonKey;
end ShortcutChecks;
