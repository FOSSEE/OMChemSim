package WilsonChecks "Wilson material streams against an independent Python implementation (methanol/water and methanol/ethanol/water at 1 atm, parameters from BIPWilson)"
  extends Modelica.Icons.ExamplesPackage;
  model MS "Material stream with Wilson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.Wilson;
  end MS;
  partial model Case
    import data = Simulator.Files.ChemsepDatabase;
    parameter Integer Nc;
    parameter data.GeneralProperties C[Nc];
    parameter Real z[Nc] "Feed mole fractions";
    parameter Real Tset;
    parameter Real Pbref, Pdref, xvref, xref[Nc], yref[Nc], gref[Nc] "gref: activity coefficients of the liquid (of the feed if there is no liquid)";
    MS S1(Nc = Nc, C = C);
    Real err[6] "Relative or absolute errors against the reference";
  equation
    S1.T = Tset; S1.P = 101325; S1.x_pc[1, :] = z; S1.F_p[1] = 100;
    err[1] = abs(S1.Pbubl / Pbref - 1);
    err[2] = abs(S1.Pdew / Pdref - 1);
    err[3] = abs(S1.xvap - xvref);
    err[4] = max(abs(S1.x_pc[2, :] - xref));
    err[5] = max(abs(S1.x_pc[3, :] - yref));
    err[6] = max(abs(S1.gma_c ./ gref .- 1));
    assert(max(err) < 1e-8, "Wilson stream differs from the reference: errors " + String(err[1]) + " " + String(err[2]) + " " + String(err[3]) + " " + String(err[4]) + " " + String(err[5]) + " " + String(err[6]));
  end Case;
  partial model Binary "Methanol/water 50/50 at 1 atm"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol c1;
    parameter data.Water c2;
    extends Case(Nc = 2, C = {c1, c2}, z = {0.5, 0.5});
  end Binary;
  partial model Ternary "Methanol/ethanol/water 30/20/50 at 1 atm"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol c1;
    parameter data.Ethanol c2;
    parameter data.Water c3;
    extends Case(Nc = 3, C = {c1, c2, c3}, z = {0.3, 0.2, 0.5});
  end Ternary;
  model Liquid "T = 330.0 K, P = 1 atm, vapour fraction 0.0000"
    extends Modelica.Icons.Example;
    extends Binary(Tset = 330.0, Pbref = 53442.870839521864, Pdref = 31413.255744083, xvref = 0.0, xref = {0.5, 0.5}, yref = {0.0, 0.0}, gref = {1.148436043887753, 1.2651769725600088});
  end Liquid;
  model TwoPhase "T = 350.0 K, P = 1 atm, vapour fraction 0.4712"
    extends Modelica.Icons.Example;
    extends Binary(Tset = 350.0, Pbref = 117334.28521187838, Pdref = 74616.6335489796, xvref = 0.4711958969213863, xref = {0.3308251401257093, 0.6691748598742908}, yref = {0.6898581049278532, 0.31014189507214684}, gref = {1.3129911041329527, 1.1260300109194255});
  end TwoPhase;
  model Vapour "T = 370.0 K, P = 1 atm, vapour fraction 1.0000"
    extends Modelica.Icons.Example;
    extends Binary(Tset = 370.0, Pbref = 234442.40124651883, Pdref = 158871.3527515868, xvref = 1.0, xref = {0.0, 0.0}, yref = {0.5, 0.5}, gref = {1.1235606244984577, 1.2296005139220993});
  end Vapour;
  model TernaryTwoPhase "T = 350.0 K, P = 1 atm, vapour fraction 0.2135"
    extends Modelica.Icons.Example;
    extends Ternary(Tset = 350.0, Pbref = 105160.36688683441, Pdref = 75122.94005620462, xvref = 0.21352685563118853, xref = {0.25947066727298435, 0.1846532600943935, 0.5558760726326222}, yref = {0.4492797318387051, 0.25652590515461954, 0.2941943630066754}, gref = {1.0902574824276023, 1.4914492638559138, 1.2858357979579123});
  end TernaryTwoPhase;
  model Volumes "Liquid molar volumes: correlation at 298.15 K (methanol eq. 105, water eq. 106), at the normal boiling point for a gas (methane), Rackett without a density correlation (mesitol)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import Simulator.Files.ThermodynamicFunctions.WilsonVolume;
    parameter data.Methanol c1;
    parameter data.Water c2;
    parameter data.Methane c3;
    parameter data.Mesitol c4;
    parameter data.GeneralProperties C[4] = {c1, c2, c3, c4};
    parameter Real Vref[4] = {4.062204270557503e-05, 1.8082020085025068e-05, 3.789598380597452e-05, 0.00013120620531642267};
    Real V[4](each unit = "m3/mol");
    Real err;
  equation
    for i in 1:4 loop
      V[i] = WilsonVolume(C[i].LiqDen, C[i].Tc, C[i].Pc, C[i].Tb, C[i].AF, C[i].Racketparam);
    end for;
    err = max(abs(V ./ Vref .- 1));
    assert(err < 1e-12, "WilsonVolume differs from the reference: " + String(err));
  end Volumes;
end WilsonChecks;
