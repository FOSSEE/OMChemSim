within Simulator.BinaryPhaseEnvelope;

package PR "Binary phase envelopes (Txy, Pxy) with the Peng-Robinson equation of state"
  extends Modelica.Icons.ExamplesPackage;
  // The three functions below are copies of those in
  // Simulator.Files.ThermodynamicPackages.PengRobinson (functions declared inside a model
  // cannot be called from outside it). Keep them identical to the package's.
  function compressibility "Peng-Robinson compressibility factor: smallest (liquid) or largest (vapour) real root above B"
    extends Modelica.Icons.Function;
    input Real A, B;
    input Boolean liquid;
    output Real Z;
  protected
    Real r[3, 2];
    Boolean found;
  algorithm
    r := Modelica.Math.Polynomials.roots({1, B - 1, A - 3 * B ^ 2 - 2 * B, B ^ 3 + B ^ 2 - A * B});
    found := false;
    Z := 0;
    for k in 1:3 loop
      if abs(r[k, 2]) <= 1e-9 * max(1, abs(r[k, 1])) and r[k, 1] > B then
        if not found or (liquid and r[k, 1] < Z) or (not liquid and r[k, 1] > Z) then
          Z := r[k, 1];
          found := true;
        end if;
      end if;
    end for;
    if not found then
      Z := if liquid then 1.1 * B else 1 + B; // no physical root (only during solver iterations)
    end if;
  end compressibility;

  function mixture "Peng-Robinson mixture parameters"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc], x[Nc], T;
    output Real am "a of the mixture";
    output Real dam "da/dT of the mixture";
    output Real ax[Nc] "sum_j x_j a_ij";
    output Real bm "b of the mixture";
    output Real b[Nc];
  protected
    constant Real R = Modelica.Constants.R;
    Real m, s, a[Nc], da[Nc], q;
  algorithm
    for i in 1:Nc loop
      m := 0.37464 + 1.54226 * w[i] - 0.26992 * w[i] ^ 2;
      q := 0.45724 * R ^ 2 * Tc[i] ^ 2 / Pc[i];
      s := 1 + m * (1 - sqrt(T / Tc[i]));
      a[i] := q * s ^ 2;
      da[i] := -q * m * s / sqrt(T * Tc[i]);
      b[i] := 0.0778 * R * Tc[i] / Pc[i];
    end for;
    am := 0;
    dam := 0;
    for i in 1:Nc loop
      ax[i] := 0;
      for j in 1:Nc loop
        ax[i] := ax[i] + x[j] * (1 - kij[i, j]) * sqrt(a[i] * a[j]);
        dam := dam + x[i] * x[j] * (1 - kij[i, j]) * (da[i] * a[j] + a[i] * da[j]) / (2 * sqrt(a[i] * a[j]));
      end for;
      am := am + x[i] * ax[i];
    end for;
    bm := sum(x .* b);
  end mixture;

  function lnPhi "Peng-Robinson log fugacity coefficients"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real x[Nc], xfallback[Nc] "x of an absent phase is zero: the fallback keeps the (unused) result defined";
    input Real T, P;
    input Boolean liquid;
    output Real lnphi[Nc];
  protected
    constant Real R = Modelica.Constants.R, s2 = sqrt(2);
    Real xn[Nc], am, dam, ax[Nc], bm, b[Nc], A, B, Z, L;
  algorithm
    xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
    (am, dam, ax, bm, b) := mixture(Nc, Tc, Pc, w, kij, xn, T);
    A := am * max(P, 1e-6) / (R * T) ^ 2;
    B := bm * max(P, 1e-6) / (R * T);
    Z := compressibility(A, B, liquid);
    L := log((Z + (1 + s2) * B) / (Z + (1 - s2) * B));
    for i in 1:Nc loop
      lnphi[i] := b[i] / bm * (Z - 1) - log(Z - B) - A / (2 * s2 * B) * (2 * ax[i] / am - b[i] / bm) * L;
    end for;
  end lnPhi;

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

  model BubblePoint "Bubble point of a binary liquid: phi-phi equilibrium with the Peng-Robinson equation of state"
    final parameter Integer Nc = 2;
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
    K = exp(lnPhi(Nc, C.Tc, C.Pc, C.AF, kij, x, x, T, P, true) - lnPhi(Nc, C.Tc, C.Pc, C.AF, kij, y, x, T, P, false));
    y = K .* x;
    sum(y) = 1;
  end BubblePoint;

  model Txy "Bubble and dew temperatures of ethane/propane at constant pressure"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import Simulator.Files.ThermodynamicFunctions.Psat;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, prop};
    parameter Real P(unit = "Pa") = 101325 "System pressure";
    parameter Integer N = 21 "Number of points";
    parameter Real kij[Nc, Nc] = Simulator.Files.ThermodynamicFunctions.BIPPR(Nc, C.CAS);
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of ethane";
    parameter Real Tg[N] = {RaoultBubbleT(C, {x1[i], 1 - x1[i]}, P) for i in 1:N} "Start values of T";
    parameter Real yg[N, Nc] = {{(if j == 1 then x1[i] else 1 - x1[i]) * Psat(C[j].VP, Tg[i]) / P for j in 1:Nc} for i in 1:N} "Start values of y";
    BubblePoint points[N](each C = C, each kij = kij, x1 = x1, each P = P, T(start = Tg), y(start = yg));
    Real x[N, Nc] "Liquid mole fractions (bubble curve)";
    Real y[N, Nc] "Vapour mole fractions (dew curve)";
    Real T[N](each unit = "K") "Temperature";
  equation
    for i in 1:N loop
      x[i, :] = points[i].x;
      y[i, :] = points[i].y;
      T[i] = points[i].T;
    end for;
  end Txy;

  model Pxy "Bubble and dew pressures of ethane/propane at constant temperature"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import Simulator.Files.ThermodynamicFunctions.Psat;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, prop};
    parameter Real T(unit = "K") = 210 "System temperature";
    parameter Integer N = 21 "Number of points";
    parameter Real kij[Nc, Nc] = Simulator.Files.ThermodynamicFunctions.BIPPR(Nc, C.CAS);
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of ethane";
    parameter Real Pg[N] = {x1[i] * Psat(C[1].VP, T) + (1 - x1[i]) * Psat(C[2].VP, T) for i in 1:N} "Start values of P";
    parameter Real yg[N, Nc] = {{(if j == 1 then x1[i] else 1 - x1[i]) * Psat(C[j].VP, T) / Pg[i] for j in 1:Nc} for i in 1:N} "Start values of y";
    BubblePoint points[N](each C = C, each kij = kij, x1 = x1, each T = T, P(start = Pg), y(start = yg));
    Real x[N, Nc] "Liquid mole fractions (bubble curve)";
    Real y[N, Nc] "Vapour mole fractions (dew curve)";
    Real P[N](each unit = "Pa") "Pressure";
  equation
    for i in 1:N loop
      x[i, :] = points[i].x;
      y[i, :] = points[i].y;
      P[i] = points[i].P;
    end for;
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of a binary mixture with the Peng-Robinson equation of state. Each point is a bubble point of the liquid composition x: K<sub>i</sub> = &phi;<sub>i</sub><sup>L</sup>(x) / &phi;<sub>i</sub><sup>V</sup>(y), y = K x, &Sigma;y = 1, with the liquid on the smallest and the vapour on the largest real root of the cubic. The curves T(x) and T(y) (or P(x) and P(y)) are the bubble and dew curves. Binary interaction parameters come from BIPPR.</p></body></html>"));
end PR;
