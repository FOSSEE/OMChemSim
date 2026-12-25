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
    assert(abs(sum(B1.xliqcond_c) - 1) < 1e-8, "The reflux of the partial condenser is not a liquid in equilibrium with the distillate: its mole fractions add up to " + String(sum(B1.xliqcond_c)));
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

//Activity-coefficient and equation-of-state packages, against an independent Fenske-Underwood-Gilliland calculation in Python
  model MSW extends Simulator.Streams.MaterialStream; extends Simulator.Files.ThermodynamicPackages.Wilson; end MSW;
  model StateW extends Simulator.Files.Models.MixtureState; extends Simulator.Files.ThermodynamicPackages.Wilson; end StateW;
  model SCW extends Simulator.UnitOperations.ShortcutColumn(redeclare model State = StateW); extends Simulator.Files.ThermodynamicPackages.Wilson; end SCW;
  model MSPR extends Simulator.Streams.MaterialStream; extends Simulator.Files.ThermodynamicPackages.PengRobinson; end MSPR;
  model StatePR extends Simulator.Files.Models.MixtureState; extends Simulator.Files.ThermodynamicPackages.PengRobinson; end StatePR;
  model SCPR extends Simulator.UnitOperations.ShortcutColumn(redeclare model State = StatePR); extends Simulator.Files.ThermodynamicPackages.PengRobinson; end SCPR;
  model WilsonTotal "The Wilson example against Python; before, both ends used the activity coefficients of the bottoms: condenser at 316.4 instead of 338.0 K"
    extends Simulator.Examples.ShortcutColumn.MethanolWater_Wilson;
    Real err[6];
  equation
    err = {abs(B1.Tcond - 338.043969356) / 300, abs(B1.Treb - 369.341366487) / 300, abs(B1.Ntmin / 5.476394666 - 1), abs(B1.RRmin / 0.735685350 - 1), abs(B1.Nt / 8.127090921 - 1), abs(B1.Qc / 4221026.1 - 1)};
    assert(max(err) < 1e-6, "Shortcut column differs from the Python calculation: " + String(max(err)));
  end WilsonTotal;

  model WilsonPartial "Methanol/water with Wilson, two-phase feed, partial condenser"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol c1;
    parameter data.Water c2;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {c1, c2};
    MSW S1(Nc = Nc, C = C, Pg = 101325), S2(Nc = Nc, C = C, Pg = 101325), S3(Nc = Nc, C = C, Pg = 101325);
    Simulator.Streams.EnergyStream E1, E2;
    SCW B1(Nc = Nc, C = C, LKey = 1, HKey = 2, CondType = Simulator.Types.CondenserType.Partial, Pg = 101325);
    Real err[6];
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 101325; S1.T = 351; S1.x_pc[1, :] = {0.4, 0.6}; S1.F_p[1] = 100;
    B1.Preb = 101325; B1.Pcond = 101325;
    B1.x_pc[2, B1.LKey] = 0.02; B1.x_pc[3, B1.HKey] = 0.02; B1.RR = 2;
    err = {abs(B1.Tcond - 338.426631758) / 300, abs(B1.Treb - 369.341366487) / 300, abs(B1.Ntmin / 3.993292567 - 1), abs(B1.RRmin / 0.846062626 - 1), abs(B1.Nt / 6.274726595 - 1), abs(B1.Qc / 2826372.8 - 1)};
    assert(max(err) < 1e-6, "Shortcut column differs from the Python calculation: " + String(max(err)));
  end WilsonPartial;

  model PartialPR "Four light hydrocarbons at 16 bar with Peng-Robinson, two-phase feed, partial condenser"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethane c1;
    parameter data.Propane c2;
    parameter data.Nbutane c3;
    parameter data.Npentane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    MSPR S1(Nc = Nc, C = C, Pg = 1600000), S2(Nc = Nc, C = C, Pg = 1600000), S3(Nc = Nc, C = C, Pg = 1600000);
    Simulator.Streams.EnergyStream E1, E2;
    SCPR B1(Nc = Nc, C = C, LKey = 2, HKey = 3, CondType = Simulator.Types.CondenserType.Partial, Pg = 1600000);
    Real err[6];
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 1600000; S1.T = 350; S1.x_pc[1, :] = {0.1, 0.3, 0.4, 0.2}; S1.F_p[1] = 100;
    B1.Preb = 1600000; B1.Pcond = 1600000;
    B1.x_pc[2, B1.LKey] = 0.02; B1.x_pc[3, B1.HKey] = 0.02; B1.RR = 3;
    err = {abs(B1.Tcond - 311.543328137) / 300, abs(B1.Treb - 385.410467812) / 300, abs(B1.Ntmin / 7.755388411 - 1), abs(B1.RRmin / 1.656757601 - 1), abs(B1.Nt / 12.386107231 - 1), abs(B1.Qc / 1543922.9 - 1)};
    assert(max(err) < 1e-6, "Shortcut column differs from the Python calculation: " + String(max(err)));
  end PartialPR;

  model SCWithoutState extends Simulator.UnitOperations.ShortcutColumn; extends Simulator.Files.ThermodynamicPackages.Wilson; end SCWithoutState;

  model MissingState "Column with the Wilson package but without a State model for it: must be rejected"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol c1;
    parameter data.Water c2;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {c1, c2};
    MSW S1(Nc = Nc, C = C, Pg = 101325), S2(Nc = Nc, C = C, Pg = 101325), S3(Nc = Nc, C = C, Pg = 101325);
    Simulator.Streams.EnergyStream E1, E2;
    SCWithoutState B1(Nc = Nc, C = C, LKey = 1, HKey = 2, CondType = Simulator.Types.CondenserType.Total, Pg = 101325);
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 101325; S1.T = 345; S1.x_pc[1, :] = {0.4, 0.6}; S1.F_p[1] = 100;
    B1.Preb = 101325; B1.Pcond = 101325;
    B1.x_pc[2, B1.LKey] = 0.02; B1.x_pc[3, B1.HKey] = 0.02; B1.RR = 2;
  end MissingState;

  model FeedWithoutKValues "Propane/n-butane feed at 400 K, too hot for a liquid at any pressure: the package gives equal K-values, must be rejected"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Propane c1;
    parameter data.Nbutane c2;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {c1, c2};
    MSPR S1(Nc = Nc, C = C, Pg = 1500000), S2(Nc = Nc, C = C, Pg = 1500000), S3(Nc = Nc, C = C, Pg = 1500000);
    Simulator.Streams.EnergyStream E1, E2;
    SCPR B1(Nc = Nc, C = C, LKey = 1, HKey = 2, CondType = Simulator.Types.CondenserType.Total, Pg = 1500000);
  equation
    connect(B1.En1, E1.In); connect(E2.Out, B1.En2);
    connect(B1.Out2, S3.In); connect(B1.Out1, S2.In); connect(S1.Out, B1.In);
    S1.P = 1500000; S1.T = 400; S1.x_pc[1, :] = {0.5, 0.5}; S1.F_p[1] = 100;
    B1.Preb = 1500000; B1.Pcond = 1500000;
    B1.x_pc[2, B1.LKey] = 0.02; B1.x_pc[3, B1.HKey] = 0.02; B1.RR = 6;
  end FeedWithoutKValues;
end ShortcutChecks;
