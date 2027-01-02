within OMChemSim.BinaryPhaseEnvelope;
package LKP "Binary phase envelopes (Txy, Pxy) with the Lee-Kesler-Plocker correlation"
  extends Modelica.Icons.ExamplesPackage;
  model BubblePoint "Bubble point of a binary liquid: phi-phi equilibrium with Lee-Kesler-Plocker"
    import OMChemSim.Files.ThermodynamicFunctions.LeeKesler;
    final parameter Integer Nc = 2;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc];
    parameter Real kij[Nc, Nc] "Binary interaction parameters (1 = none)";
    parameter Boolean H2[Nc] = {Modelica.Utilities.Strings.isEqual(C[i].CAS, "1333-74-0") for i in 1:Nc};
    parameter Real x1 "Mole fraction of component 1 in the liquid";
    Real T(unit = "K") "Temperature";
    Real P(unit = "Pa") "Pressure";
    Real x[Nc] "Liquid mole fractions";
    Real y[Nc] "Vapour mole fractions";
    Real K[Nc] "K-values, phi_liq / phi_vap";
  equation
    x = {x1, 1 - x1};
    K = exp(LeeKesler.lnPhiLKP(Nc, C.Tc, C.Vc / 1000, C.AF, C.MW, H2, kij, x, x, T, P, true) - LeeKesler.lnPhiLKP(Nc, C.Tc, C.Vc / 1000, C.AF, C.MW, H2, kij, y, x, T, P, false));
    y = K .* x;
    sum(y) = 1;
  end BubblePoint;

  model Txy "Bubble and dew temperatures of ethane/propane at constant pressure"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    import OMChemSim.Files.ThermodynamicFunctions.Psat;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, prop};
    parameter Real P(unit = "Pa") = 101325 "System pressure";
    parameter Integer N = 21 "Number of points";
    parameter Real kij[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPLKP(Nc, C.CAS) "Binary interaction parameters";
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of component 1";
    parameter Real Tg[N] = {OMChemSim.BinaryPhaseEnvelope.Cubic.RaoultBubbleT(C, {x1[i], 1 - x1[i]}, P) for i in 1:N} "Start values of T";
    parameter Real yg[N, Nc] = {{(if j == 1 then x1[i] else 1 - x1[i]) * Psat(C[j].VP, Tg[i]) / P for j in 1:Nc} for i in 1:N} "Start values of y";
    BubblePoint points[N](each C = C, each kij = kij, x1 = x1, each P = P, T(start = Tg), y(start = yg));
    Real x[N, Nc] "Liquid mole fractions (bubble curve)";
    Real y[N, Nc] "Vapour mole fractions (dew curve)";
    Real T[N](each unit = "K") "Temperature";
    Real y1[N](each unit = "1") "Vapour mole fraction of component 1 (dew curve: y1, Tdew)";
    Real Tbubl[N](each unit = "K") "Bubble temperature of the liquid x1 (bubble curve: x1, Tbubl)";
    Real Tdew[N](each unit = "K") "Dew temperature of the vapour y1, equal to the bubble temperature of x1";
  equation
    for i in 1:N loop
      x[i, :] = points[i].x;
      y[i, :] = points[i].y;
      T[i] = points[i].T;
      y1[i] = points[i].y[1];
      Tbubl[i] = points[i].T;
      Tdew[i] = points[i].T;
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew temperatures of ethane and propane at constant pressure, 101325 Pa by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Tbubl</code> over <code>x1</code> and <code>Tdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>P</code> or <code>C</code>.</p></body></html>"));
  end Txy;

  model Pxy "Bubble and dew pressures of ethane/propane at constant temperature"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    import OMChemSim.Files.ThermodynamicFunctions.Psat;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, prop};
    parameter Real T(unit = "K") = 210 "System temperature";
    parameter Integer N = 21 "Number of points";
    parameter Real kij[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPLKP(Nc, C.CAS) "Binary interaction parameters";
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of component 1";
    parameter Real Pg[N] = {x1[i] * Psat(C[1].VP, T) + (1 - x1[i]) * Psat(C[2].VP, T) for i in 1:N} "Start values of P";
    parameter Real yg[N, Nc] = {{(if j == 1 then x1[i] else 1 - x1[i]) * Psat(C[j].VP, T) / Pg[i] for j in 1:Nc} for i in 1:N} "Start values of y";
    BubblePoint points[N](each C = C, each kij = kij, x1 = x1, each T = T, P(start = Pg), y(start = yg));
    Real x[N, Nc] "Liquid mole fractions (bubble curve)";
    Real y[N, Nc] "Vapour mole fractions (dew curve)";
    Real P[N](each unit = "Pa") "Pressure";
    Real y1[N](each unit = "1") "Vapour mole fraction of component 1 (dew curve: y1, Pdew)";
    Real Pbubl[N](each unit = "Pa") "Bubble pressure of the liquid x1 (bubble curve: x1, Pbubl)";
    Real Pdew[N](each unit = "Pa") "Dew pressure of the vapour y1, equal to the bubble pressure of x1";
  equation
    for i in 1:N loop
      x[i, :] = points[i].x;
      y[i, :] = points[i].y;
      P[i] = points[i].P;
      y1[i] = points[i].y[1];
      Pbubl[i] = points[i].P;
      Pdew[i] = points[i].P;
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew pressures of ethane and propane at constant temperature, 210 K by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Pbubl</code> over <code>x1</code> and <code>Pdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>T</code> or <code>C</code>.</p></body></html>"));
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of ethane/propane with the Lee-Kesler-Pl&ouml;cker correlation (k<sub>ij</sub> from BIPLKP), on the same system and conditions as the <a href=\"modelica://OMChemSim.BinaryPhaseEnvelope.PR\">PR</a> and <a href=\"modelica://OMChemSim.BinaryPhaseEnvelope.SRK\">SRK</a> envelopes so the three can be compared. Each point is a bubble point of the liquid x: K<sub>i</sub> = &phi;<sub>i</sub><sup>L</sup>(x)/&phi;<sub>i</sub><sup>V</sup>(y), y = Kx, &Sigma;y = 1. PR/LK has the same envelopes as PR.</p></body></html>"));
end LKP;
