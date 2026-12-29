package FeedChecks "Feed conditions entered in the dialog of the material stream (IsFeed)"
  import data = Simulator.Files.ChemsepDatabase;

  model MSPR "Material stream with Peng-Robinson"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.PengRobinson;
  end MSPR;

  partial model Base "Methanol, ethanol, water"
    extends Modelica.Icons.Example;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    parameter Real x[Nc] = {0.33, 0.33, 0.34}, w[Nc] = x .* C.MW / sum(x .* C.MW) "The same composition in mole and mass fractions";
  end Base;

  model SameAsEquations "All six ways to enter flow and composition against the same stream given by equations"
    extends Base;
    Simulator.Examples.CompositeMS.MS S0(Nc = Nc, C = C) "Equations";
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, F_feed = 100, z_feed = x);
    Simulator.Examples.CompositeMS.MS S2(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = Simulator.Types.FlowBasis.Mass, Fm_feed = 100 * sum(x .* C.MW), z_feed = x);
    Simulator.Examples.CompositeMS.MS S3(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, F_feed = 100, FractionSpec = Simulator.Types.FractionBasis.Mass, z_feed = w);
    Simulator.Examples.CompositeMS.MS S4(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = Simulator.Types.FlowBasis.Mass, Fm_feed = 100 * sum(x .* C.MW), FractionSpec = Simulator.Types.FractionBasis.Mass, z_feed = w);
    Simulator.Examples.CompositeMS.MS S5(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = Simulator.Types.FlowBasis.ComponentMolar, Fc_feed = 100 * x);
    Simulator.Examples.CompositeMS.MS S6(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = Simulator.Types.FlowBasis.ComponentMass, Fmc_feed = 100 * x .* C.MW);
  protected
    Real a[6, 5] = {{S1.F_p[1], S1.xvap, S1.H_p[1], S1.S_p[1], S1.x_pc[3, 1]}, {S2.F_p[1], S2.xvap, S2.H_p[1], S2.S_p[1], S2.x_pc[3, 1]}, {S3.F_p[1], S3.xvap, S3.H_p[1], S3.S_p[1], S3.x_pc[3, 1]}, {S4.F_p[1], S4.xvap, S4.H_p[1], S4.S_p[1], S4.x_pc[3, 1]}, {S5.F_p[1], S5.xvap, S5.H_p[1], S5.S_p[1], S5.x_pc[3, 1]}, {S6.F_p[1], S6.xvap, S6.H_p[1], S6.S_p[1], S6.x_pc[3, 1]}};
    Real b[5] = {S0.F_p[1], S0.xvap, S0.H_p[1], S0.S_p[1], S0.x_pc[3, 1]};
  equation
    S0.T = 351;
    S0.P = 101325;
    S0.F_p[1] = 100;
    S0.x_pc[1, :] = x;
    for i in 1:6 loop
      for j in 1:5 loop
        assert(abs(a[i, j] / b[j] - 1) < 1e-9, "Stream S" + String(i) + ", quantity " + String(j) + ": " + String(a[i, j]) + " instead of " + String(b[j]));
      end for;
    end for;
    assert(abs(S4.Fm_p[1] / S4.Fm_feed - 1) < 1e-9 and max(abs(S4.xm_pc[1, :] - w)) < 1e-9, "Mass flow and mass fractions of the stream differ from those entered");
    assert(max(abs(S5.F_pc[1, :] - S5.Fc_feed)) < 1e-9 and max(abs(S6.Fm_pc[1, :] - S6.Fmc_feed)) < 1e-6, "Component flows of the stream differ from those entered");
  end SameAsEquations;

  model HighPressure "Natural gas at 60 bar and 230 K with Peng-Robinson: no guesses needed. The first component is absent"
    extends Modelica.Icons.Example;
    parameter data.Hydrogen h2;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 5;
    parameter data.GeneralProperties C[Nc] = {h2, c1, c2, c3, c4};
    MSPR S1(Nc = Nc, C = C, IsFeed = true, T_feed = 230, P_feed = 60e5, F_feed = 100, z_feed = {0, 0.8, 0.1, 0.06, 0.04});
  equation
    assert(S1.xvap > 0.01 and S1.xvap < 0.99, "The stream should be in two phases");
    assert(abs(sum(S1.x_pc[2, :]) - 1) < 1e-6 and abs(sum(S1.x_pc[3, :]) - 1) < 1e-6, "Phase compositions do not add up to 1");
  end HighPressure;

  model HotHighPressure "Hydrogen-rich reactor effluent at 560 K and 80 bar with Peng-Robinson, where a dew temperature at the feed pressure cannot be estimated. Same result as with equations"
    extends Modelica.Icons.Example;
    parameter data.Hydrogen h2;
    parameter data.Methane c1;
    parameter data.Nhexane c6;
    parameter data.Toluene tol;
    parameter data.Ndecane c10;
    parameter Integer Nc = 5;
    parameter data.GeneralProperties C[Nc] = {h2, c1, c6, tol, c10};
    MSPR S1(Nc = Nc, C = C, IsFeed = true, T_feed = 560, P_feed = 80e5, F_feed = 100, z_feed = {0.5, 0.1, 0.1, 0.1, 0.2});
    MSPR S2(Nc = Nc, C = C) "Equations";
  equation
    S2.T = 560;
    S2.P = 80e5;
    S2.F_p[1] = 100;
    S2.x_pc[1, :] = {0.5, 0.1, 0.1, 0.1, 0.2};
    assert(abs(S1.xvap - S2.xvap) < 1e-9 and abs(S1.H_p[1] / S2.H_p[1] - 1) < 1e-9, "The two streams differ");
  end HotHighPressure;

  model RoundedFractions "Three times 0.3333: accepted, and adjusted to add up to 1 exactly"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, F_feed = 100, z_feed = {0.3333, 0.3333, 0.3333});
  equation
    assert(max(abs(S1.x_pc[1, :] - fill(1 / 3, 3))) < 1e-12, "Not adjusted");
  end RoundedFractions;

  model WrongSum "Fractions that add up to 0.99: must be rejected"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, F_feed = 100, z_feed = {0.33, 0.33, 0.33});
  end WrongSum;

  model NoComposition "Composition forgotten: must be rejected"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, F_feed = 100);
  end NoComposition;

  model WrongFlow "Mass flow entered while the molar flow is selected: must be rejected"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, Fm_feed = 100, z_feed = x);
  end WrongFlow;

  model OneComponentAbsent "Component flows, with none of the first component"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 360, FlowSpec = Simulator.Types.FlowBasis.ComponentMass, Fmc_feed = {0, 2000, 1000});
  equation
    assert(S1.x_pc[1, 1] == 0 and abs(S1.Fm_p[1] / 3000 - 1) < 1e-9, "Wrong composition or mass flow");
  end OneComponentAbsent;

  model NoComponentFlows "Component mass flows entered while the molar flows are selected: must be rejected"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, FlowSpec = Simulator.Types.FlowBasis.ComponentMolar, Fmc_feed = {1000, 1000, 1000});
  end NoComponentFlows;

  model NegativeFlow "Negative flow of a component: must be rejected"
    extends Base;
    Simulator.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, FlowSpec = Simulator.Types.FlowBasis.ComponentMolar, Fc_feed = {33, -1, 34});
  end NegativeFlow;
end FeedChecks;
