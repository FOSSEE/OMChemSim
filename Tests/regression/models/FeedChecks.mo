package FeedChecks "Feed conditions entered in the dialog of the material stream (IsFeed)"
  import data = OMChemSim.Files.ChemsepDatabase;

  model MSPR "Material stream with Peng-Robinson"
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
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
    OMChemSim.Examples.CompositeMS.MS S0(Nc = Nc, C = C) "Equations";
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, F_feed = 100, z_feed = x);
    OMChemSim.Examples.CompositeMS.MS S2(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = OMChemSim.Types.FlowBasis.Mass, Fm_feed = 100 * sum(x .* C.MW), z_feed = x);
    OMChemSim.Examples.CompositeMS.MS S3(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, F_feed = 100, FractionSpec = OMChemSim.Types.FractionBasis.Mass, z_feed = w);
    OMChemSim.Examples.CompositeMS.MS S4(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = OMChemSim.Types.FlowBasis.Mass, Fm_feed = 100 * sum(x .* C.MW), FractionSpec = OMChemSim.Types.FractionBasis.Mass, z_feed = w);
    OMChemSim.Examples.CompositeMS.MS S5(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = OMChemSim.Types.FlowBasis.ComponentMolar, Fc_feed = 100 * x);
    OMChemSim.Examples.CompositeMS.MS S6(Nc = Nc, C = C, IsFeed = true, T_feed = 351, P_feed = 101325, FlowSpec = OMChemSim.Types.FlowBasis.ComponentMass, Fmc_feed = 100 * x .* C.MW);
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
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, F_feed = 100, z_feed = {0.3333, 0.3333, 0.3333});
  equation
    assert(max(abs(S1.x_pc[1, :] - fill(1 / 3, 3))) < 1e-12, "Not adjusted");
  end RoundedFractions;

  partial model Hydrocarbons "Propane, butane, hexane: given vapour fraction at 5 bar and at 350 K, against an independent Python implementation"
    extends Modelica.Icons.Example;
    replaceable model MS = MSPR;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter data.Nhexane c6;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {c3, c4, c6};
    parameter Real v[3] = {0, 0.3, 1}, Tref[3], Pref[3];
    MS S1[3](each Nc = Nc, each C = C, each IsFeed = true, each FlashSpec = OMChemSim.Types.FlashSpec.PVF, each P_feed = 5e5, xvap_feed = v, each F_feed = 100, each z_feed = {0.3, 0.3, 0.4});
    MS S2[3](each Nc = Nc, each C = C, each IsFeed = true, each FlashSpec = OMChemSim.Types.FlashSpec.TVF, each T_feed = 350, xvap_feed = v, each F_feed = 100, each z_feed = {0.3, 0.3, 0.4});
    MS S3(Nc = Nc, C = C, Pg = 5e5, Tguess = Tref[2]) "Temperature and pressure of S1[2]: the same stream";
  equation
    S3.T = S1[2].T;
    S3.P = S1[2].P;
    S3.F_p[1] = 100;
    S3.x_pc[1, :] = {0.3, 0.3, 0.4};
    for i in 1:3 loop
      assert(abs(S1[i].T - Tref[i]) < 2e-4, "Temperature " + String(S1[i].T) + " instead of " + String(Tref[i]));
      assert(abs(S2[i].P / Pref[i] - 1) < 1e-6, "Pressure " + String(S2[i].P) + " instead of " + String(Pref[i]));
      assert(abs(S1[i].xvap - v[i]) < 1e-9 and abs(S2[i].xvap - v[i]) < 1e-9, "Wrong vapour fraction");
    end for;
    assert(abs(S3.xvap - 0.3) < 1e-6 and abs(S3.H_p[1] - S1[2].H_p[1]) < 0.1, "Differs from the stream with the same temperature and pressure");
  end Hydrocarbons;

  model VapourFractionRaoult
    extends Hydrocarbons(redeclare model MS = OMChemSim.Examples.CompositeMS.MS, Tref = {309.859804, 326.795004, 370.665797}, Pref = {1218015.487, 853661.7866, 286160.4084});
  end VapourFractionRaoult;

  model VapourFractionPR
    extends Hydrocarbons(redeclare model MS = MSPR, Tref = {313.388203, 330.021929, 369.006950}, Pref = {1064329.863, 777678.2152, 295357.2691});
  end VapourFractionPR;

  model WetSteam "Pure component: 90 % steam at 1 atm and at 400 K. The bubble and dew points coincide"
    extends Modelica.Icons.Example;
    parameter data.Water wat;
    parameter data.GeneralProperties C[1] = {wat};
    OMChemSim.Examples.CompositeMS.MS S1(Nc = 1, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 101325, xvap_feed = 0.9, F_feed = 1, z_feed = {1});
    MSPR S2(Nc = 1, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 101325, xvap_feed = 0.9, F_feed = 1, z_feed = {1});
    OMChemSim.Examples.CompositeMS.MS S3(Nc = 1, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.TVF, T_feed = 400, xvap_feed = 0.9, F_feed = 1, z_feed = {1});
    OMChemSim.Examples.CompositeMS.MS S4(Nc = 1, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 101325, xvap_feed = 1, F_feed = 1, z_feed = {1});
  equation
    assert(abs(S1.T - 373.124) < 0.05 and abs(S2.T - 373.124) < 2 and abs(S3.P / 245769 - 1) < 0.005, "Not at the boiling point (steam tables: 373.12 K, 245.8 kPa)");
    assert(S1.xvap == 0.9 and S2.xvap == 0.9 and S3.xvap == 0.9 and S4.xvap == 1, "Wrong vapour fraction");
    assert(abs(S1.H_p[1] - (0.1 * S1.H_p[2] + 0.9 * S1.H_p[3])) < 1e-3 and S4.H_p[1] - S1.H_p[1] > 3500, "Wrong enthalpy");
  end WetSteam;

  model UpperDewPoint "Natural gas saturated at 75 bar: above the critical temperature the dew point is the upper one (retrograde)"
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    parameter data.Propane c3;
    parameter data.Nbutane c4;
    parameter Integer Nc = 4;
    parameter data.GeneralProperties C[Nc] = {c1, c2, c3, c4};
    parameter Real z[Nc] = {0.8, 0.1, 0.06, 0.04};
    MSPR S1(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 75e5, xvap_feed = 1, F_feed = 100, z_feed = z);
    MSPR S2(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, P_feed = 75e5, xvap_feed = 0.9, F_feed = 100, z_feed = z);
  equation
    assert(S1.retrograde and abs(S1.Pbubl / 75e5 - 1) < 1e-6 and S1.xvap == 1, "Not the upper dew point");
    assert(S2.T < S1.T and S2.Pbubl > 75e5 and S2.Pdew < 75e5, "Not in two phases");
  end UpperDewPoint;

  model WrongVapourFraction "Vapour fraction of 1.2: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.PVF, xvap_feed = 1.2, F_feed = 100, z_feed = x);
  end WrongVapourFraction;

  model AboveCritical "Methane and ethane with a vapour fraction of 0.5 at 400 K, above the critical temperature: must be rejected"
    extends Modelica.Icons.Example;
    parameter data.Methane c1;
    parameter data.Ethane c2;
    MSPR S1(Nc = 2, C = {c1, c2}, IsFeed = true, FlashSpec = OMChemSim.Types.FlashSpec.TVF, T_feed = 400, xvap_feed = 0.5, F_feed = 100, z_feed = {0.5, 0.5});
  end AboveCritical;

  model WrongSum "Fractions that add up to 0.99: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, F_feed = 100, z_feed = {0.33, 0.33, 0.33});
  end WrongSum;

  model EquationWrongSum "Mole fractions given by an equation that add up to 0.9: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C);
  equation
    S1.P = 101325;
    S1.T = 351;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.33, 0.33, 0.24};
  end EquationWrongSum;

  model EquationNegativeFraction "Negative mole fraction given by an equation, with a sum of 1: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C);
  equation
    S1.P = 101325;
    S1.T = 351;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.7, 0.5, -0.2};
  end EquationNegativeFraction;

  model EquationRounded "Three times 0.3333 given by an equation: accepted"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C);
  equation
    S1.P = 101325;
    S1.T = 351;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.3333, 0.3333, 0.3333};
  end EquationRounded;

  model NoComposition "Composition forgotten: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, F_feed = 100);
  end NoComposition;

  model WrongFlow "Mass flow entered while the molar flow is selected: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, Fm_feed = 100, z_feed = x);
  end WrongFlow;

  model OneComponentAbsent "Component flows, with none of the first component"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 360, FlowSpec = OMChemSim.Types.FlowBasis.ComponentMass, Fmc_feed = {0, 2000, 1000});
  equation
    assert(S1.x_pc[1, 1] == 0 and abs(S1.Fm_p[1] / 3000 - 1) < 1e-9, "Wrong composition or mass flow");
  end OneComponentAbsent;

  model NoComponentFlows "Component mass flows entered while the molar flows are selected: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, FlowSpec = OMChemSim.Types.FlowBasis.ComponentMolar, Fmc_feed = {1000, 1000, 1000});
  end NoComponentFlows;

  model NegativeFlow "Negative flow of a component: must be rejected"
    extends Base;
    OMChemSim.Examples.CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 351, FlowSpec = OMChemSim.Types.FlowBasis.ComponentMolar, Fc_feed = {33, -1, 34});
  end NegativeFlow;
end FeedChecks;
