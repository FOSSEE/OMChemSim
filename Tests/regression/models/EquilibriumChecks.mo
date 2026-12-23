package EquilibriumChecks "EquilibriumReactor checks against closed-form equilibria and an energy balance built from heats of formation"
  extends Modelica.Icons.ExamplesPackage;

  model MS "Material stream with Raoult's law"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  end MS;

  partial model Esterification "EtOH + AcOH = H2O + EtOAc, liquid feed 50/50 at 343.15 K"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Aceticacid acid;
    parameter data.Water wat;
    parameter data.Ethylacetate eac;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {eth, acid, wat, eac};
    parameter Real nu[Nc] = {-1, -1, 1, 1};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C);
    Real xi "Extent (mol/s) from the stream flows";
    Real Qbal(unit = "W") "Q from stream enthalpies and ideal-gas heats of formation";
  equation
    S1.T = 343.15; S1.P = 101325; S1.F_p[1] = 10; S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
    xi = S2.F_pc[1, 4] - S1.F_pc[1, 4];
    Qbal = S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1] + xi * sum(nu .* C[:].IGHF) * 1e-3;
  end Esterification;

  model LiquidActivity "Phase = Liquid, Basis = Activity, K = 4: ideal solution gives x_EtOAc = x_H2O = 1/3"
    extends Modelica.Icons.Example;
    extends Esterification;
    Simulator.UnitOperations.EquilibriumReactor B1(C = C, Nc = Nc, Coef_cr = {{-1}, {-1}, {1}, {1}}, Kg = {4}, OperatingMode = Simulator.Types.ReactorMode.Isothermal, KBasis = Simulator.Types.EquilibriumBasis.Activity, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Rmode = "ConstantK");
    Simulator.Streams.EnergyStream E1;
  equation
    connect(S1.Out, B1.In); connect(B1.Out, S2.In); connect(B1.enConn, E1.In);
    assert(abs(S2.x_pc[1, 4] - 1 / 3) < 1e-9, "Liquid activity equilibrium: x_EtOAc = " + String(S2.x_pc[1, 4]) + ", expected 1/3");
    assert(abs(B1.Q - Qbal) < 1e-6 * abs(Qbal), "Energy balance (W) does not close: Q = " + String(B1.Q) + " vs " + String(Qbal));
  end LiquidActivity;

  model LiquidPartialPressureTout "Phase = Liquid, Basis = PartialPressure, outlet at 320 K: K built from Psat at 320 K gives x_EtOAc = 1/3 only if Psat is taken at the outlet"
    extends Modelica.Icons.Example;
    extends Esterification;
    parameter Real Tdef = 320;
    parameter Real Kpp = 4 * product(Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, Tdef) ^ nu[i] for i in 1:Nc);
    Simulator.UnitOperations.EquilibriumReactor B1(C = C, Nc = Nc, Coef_cr = {{-1}, {-1}, {1}, {1}}, Kg = {Kpp}, OperatingMode = Simulator.Types.ReactorMode.OutletTemperature, Tdef = Tdef, KBasis = Simulator.Types.EquilibriumBasis.PartialPressure, ReactingPhase = Simulator.Types.ReactionPhase.Liquid, Rmode = "ConstantK");
    Simulator.Streams.EnergyStream E1;
  equation
    connect(S1.Out, B1.In); connect(B1.Out, S2.In); connect(B1.enConn, E1.In);
    assert(abs(S2.x_pc[1, 4] - 1 / 3) < 1e-9, "Partial-pressure equilibrium at the outlet temperature: x_EtOAc = " + String(S2.x_pc[1, 4]) + ", expected 1/3");
    assert(abs(B1.Q - Qbal) < 1e-6 * abs(Qbal), "Energy balance (W) does not close: Q = " + String(B1.Q) + " vs " + String(Qbal));
  end LiquidPartialPressureTout;

  model VapourActivityPdrop "Methanol synthesis, Phase = Vapour, Basis = Activity, 20 kPa pressure drop: equilibrium at the outlet pressure"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Hydrogen hyd;
    parameter data.Carbonmonoxide com;
    parameter data.Methanol meth;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {hyd, com, meth};
    parameter Real nu[Nc] = {-2, -1, 1};
    parameter Real yMexact = 0.041959673806438065 "Independent calculation (brentq) at Pout = 81325 Pa";
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C);
    Simulator.UnitOperations.EquilibriumReactor B1(KBasis = Simulator.Types.EquilibriumBasis.Activity, C = C, Coef_cr = {{-2}, {-1}, {1}}, Kg = {0.5}, OperatingMode = Simulator.Types.ReactorMode.Isothermal, Nc = Nc, ReactingPhase = Simulator.Types.ReactionPhase.Vapour, Rmode = "ConstantK", Pdel = 20000);
    Simulator.Streams.EnergyStream E1;
    Real xi, Qbal(unit = "W");
  equation
    connect(S1.Out, B1.In); connect(B1.Out, S2.In); connect(B1.enConn, E1.In);
    S1.T = 366.5; S1.P = 101325; S1.F_p[1] = 27.7778; S1.x_pc[1, :] = {0.667, 0.333, 0};
    xi = S2.F_pc[1, 3] - S1.F_pc[1, 3];
    Qbal = S2.F_p[1] * S2.H_p[1] - S1.F_p[1] * S1.H_p[1] + xi * sum(nu .* C[:].IGHF) * 1e-3;
    assert(abs(S2.x_pc[1, 3] - yMexact) < 1e-9, "Vapour activity equilibrium: y_MeOH = " + String(S2.x_pc[1, 3]) + ", expected " + String(yMexact));
    assert(abs(B1.Q - Qbal) < 1e-6 * abs(Qbal), "Energy balance (W) does not close: Q = " + String(B1.Q) + " vs " + String(Qbal));
  end VapourActivityPdrop;
end EquilibriumChecks;
