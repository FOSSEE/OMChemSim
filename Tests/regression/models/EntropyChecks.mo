package EntropyChecks "Entropy checks: phase equilibrium consistency, liquid pressure independence, temperatures below 298.15 K"
  extends Modelica.Icons.ExamplesPackage;

  model MS "Material stream with Raoult's law"
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  end MS;

  model TwoPhaseGibbs "Two-phase benzene/toluene stream: each component must have the same chemical potential, H - T*S, in both phases"
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Benzene ben;
    parameter Simulator.Files.ChemsepDatabase.Toluene tol;
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {ben, tol};
    MS S1(Nc = Nc, C = C);
    Real dmu[Nc] "(mu_vap - mu_liq)/(R*T)";
  equation
    S1.P = 101325; S1.T = 370; S1.x_pc[1, :] = {0.5, 0.5}; S1.F_p[1] = 100;
    for i in 1:Nc loop
      dmu[i] = (S1.H_pc[3, i] - S1.H_pc[2, i] - S1.T * (S1.S_pc[3, i] - S1.S_pc[2, i])) / (Modelica.Constants.R * S1.T);
    end for;
    assert(S1.xvap > 0.01 and S1.xvap < 0.99, "The stream was meant to be two-phase");
    assert(max(abs(dmu)) < 1e-8, "Vapour and liquid chemical potentials differ at equilibrium: dmu/RT = " + String(max(abs(dmu))));
  end TwoPhaseGibbs;

  model LiquidPressure "The entropy of an ideal liquid does not depend on pressure"
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Benzene ben;
    parameter Simulator.Files.ChemsepDatabase.Toluene tol;
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {ben, tol};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C);
    Real dS "Entropy difference between 1 bar and 20 bar";
  equation
    S1.P = 100000; S1.T = 300; S1.x_pc[1, :] = {0.5, 0.5}; S1.F_p[1] = 100;
    S2.P = 2000000; S2.T = 300; S2.x_pc[1, :] = {0.5, 0.5}; S2.F_p[1] = 100;
    dS = S2.S_p[1] - S1.S_p[1];
    assert(S1.xvap < 1e-12 and S2.xvap < 1e-12, "The streams were meant to be liquid");
    assert(abs(dS) < 1e-9, "Liquid entropy depends on pressure: dS = " + String(dS));
  end LiquidPressure;

  model VapourBelowRef "Vapour at 280 K, 2000 Pa: entropy against an exact integration (scipy quad), -R ln(P/Pref) and ideal mixing"
    extends Modelica.Icons.Example;
    parameter Simulator.Files.ChemsepDatabase.Benzene ben;
    parameter Simulator.Files.ChemsepDatabase.Toluene tol;
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {ben, tol};
    parameter Real Sexact = 32.71493636274969 "kJ/(kmol K), from an independent calculation";
    MS S1(Nc = Nc, C = C);
    Real dS;
  equation
    S1.P = 2000; S1.T = 280; S1.x_pc[1, :] = {0.5, 0.5}; S1.F_p[1] = 100;
    dS = S1.S_p[1] - Sexact;
    assert(S1.xvap > 1 - 1e-12, "The stream was meant to be vapour");
    assert(abs(dS) < 1e-6, "Vapour entropy below 298.15 K is off by " + String(dS) + " kJ/(kmol K)");
  end VapourBelowRef;
end EntropyChecks;
