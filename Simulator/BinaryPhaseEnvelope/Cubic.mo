within Simulator.BinaryPhaseEnvelope;
package Cubic "Txy and Pxy diagrams of a binary mixture with a cubic equation of state (common part of the PR, PR78 and SRK envelopes)"
  extends Modelica.Icons.BasesPackage;
  // The fugacity coefficients come from Simulator.Files.ThermodynamicFunctions.CubicEOS,
  // the same functions the property packages use.
  function RaoultBubbleT "Bubble temperature from Raoult's law; used only as a start value"
    extends Modelica.Icons.Function;
    input Simulator.Files.ChemsepDatabase.GeneralProperties C[:];
    input Real x[size(C, 1)];
    input Real P;
    output Real T;
  protected
    Real lo, hi, Pb;
  algorithm
    lo := 50;
    hi := max(C.Tc);
    T := (lo + hi) / 2;
    for it in 1:100 loop
      T := (lo + hi) / 2;
      Pb := sum(x[i] * Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, T) for i in 1:size(C, 1));
      if Pb > P then
        hi := T;
      else
        lo := T;
      end if;
    end for;
  end RaoultBubbleT;

  model BubblePoint "Bubble point of a binary liquid: phi-phi equilibrium with a cubic equation of state"
    import Simulator.Files.ThermodynamicFunctions.CubicEOS;
    final parameter Integer Nc = 2;
    parameter CubicEOS.Kind eos "Cubic equation of state";
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
    parameter Real kij[Nc, Nc] "Binary interaction parameters";
    parameter Real x1 "Mole fraction of component 1 in the liquid";
    Real T(unit = "K") "Temperature";
    Real P(unit = "Pa") "Pressure";
    Real x[Nc] "Liquid mole fractions";
    Real y[Nc] "Vapour mole fractions";
    Real K[Nc] "K-values, phi_liq / phi_vap";
  equation
    x = {x1, 1 - x1};
    K = exp(CubicEOS.lnPhi(eos, Nc, C.Tc, C.Pc, C.AF, kij, x, x, T, P, true) - CubicEOS.lnPhi(eos, Nc, C.Tc, C.Pc, C.AF, kij, y, x, T, P, false));
    y = K .* x;
    sum(y) = 1;
  end BubblePoint;

  partial model Txy "Bubble and dew temperatures of a binary mixture at constant pressure"
    import Simulator.Files.ThermodynamicFunctions.Psat;
    parameter Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind eos "Cubic equation of state";
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
    parameter Real P(unit = "Pa") = 101325 "System pressure";
    parameter Integer N = 21 "Number of points";
    parameter Real kij[Nc, Nc] "Binary interaction parameters";
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of component 1";
    parameter Real Tg[N] = {RaoultBubbleT(C, {x1[i], 1 - x1[i]}, P) for i in 1:N} "Start values of T";
    parameter Real yg[N, Nc] = {{(if j == 1 then x1[i] else 1 - x1[i]) * Psat(C[j].VP, Tg[i]) / P for j in 1:Nc} for i in 1:N} "Start values of y";
    BubblePoint points[N](each eos = eos, each C = C, each kij = kij, x1 = x1, each P = P, T(start = Tg), y(start = yg));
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
  end Txy;

  partial model Pxy "Bubble and dew pressures of a binary mixture at constant temperature"
    import Simulator.Files.ThermodynamicFunctions.Psat;
    parameter Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind eos "Cubic equation of state";
    parameter Integer Nc = 2;
    parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
    parameter Real T(unit = "K") "System temperature";
    parameter Integer N = 21 "Number of points";
    parameter Real kij[Nc, Nc] "Binary interaction parameters";
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of component 1";
    parameter Real Pg[N] = {x1[i] * Psat(C[1].VP, T) + (1 - x1[i]) * Psat(C[2].VP, T) for i in 1:N} "Start values of P";
    parameter Real yg[N, Nc] = {{(if j == 1 then x1[i] else 1 - x1[i]) * Psat(C[j].VP, T) / Pg[i] for j in 1:Nc} for i in 1:N} "Start values of y";
    BubblePoint points[N](each eos = eos, each C = C, each kij = kij, x1 = x1, each T = T, P(start = Pg), y(start = yg));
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
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Each point of a Txy or Pxy diagram is a bubble point of the liquid composition x: K<sub>i</sub> = &phi;<sub>i</sub><sup>L</sup>(x) / &phi;<sub>i</sub><sup>V</sup>(y), y = K x, &Sigma;y = 1, with the liquid on the smallest and the vapour on the largest real root of the cubic. The curves T(x) and T(y) (or P(x) and P(y)) are the bubble and dew curves. The fugacity coefficients are those of <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.CubicEOS\">CubicEOS</a>; the examples in <a href=\"modelica://Simulator.BinaryPhaseEnvelope.PR\">PR</a> and <a href=\"modelica://Simulator.BinaryPhaseEnvelope.SRK\">SRK</a> set the equation and the binary interaction parameters.</p></body></html>"));
end Cubic;
