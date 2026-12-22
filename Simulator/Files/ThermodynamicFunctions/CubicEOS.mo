within Simulator.Files.ThermodynamicFunctions;

package CubicEOS "Functions shared by the cubic equations of state (Peng-Robinson 1976 and 1978, Soave-Redlich-Kwong)"
  extends Modelica.Icons.FunctionsPackage;
  //====================================================================
  //  Generic two-parameter cubic equation of state
  //    P = RT/(V - b) - a(T)/((V + sigma b)(V + epsilon b))
  //  with van der Waals mixing rules and binary interaction parameters kij.
  //  The equations differ only in the constants returned by `constants` and the
  //  alpha-function slope returned by `m`; everything else is written once here
  //  and used by the property packages and the phase envelopes.
  //====================================================================

  type Kind = enumeration(
      PR "Peng-Robinson (1976)",
      PR78 "Peng-Robinson (1978): m(w) changed for w > 0.491",
      SRK "Soave-Redlich-Kwong (1972)") "Cubic equation of state";

  function constants "Constants of the cubic equation of state"
    extends Modelica.Icons.Function;
    input Kind eos;
    output Real u "sigma + epsilon";
    output Real w "sigma * epsilon";
    output Real sigma, epsilon;
    output Real d "sigma - epsilon";
    output Real Oa "Omega_a";
    output Real Ob "Omega_b";
  algorithm
    if eos == Kind.SRK then
      u := 1;
      w := 0;
      sigma := 1;
      epsilon := 0;
      d := 1;
      Oa := 0.42748;
      Ob := 0.08664;
    else
      u := 2;
      w := -1;
      sigma := 1 + sqrt(2);
      epsilon := 1 - sqrt(2);
      d := 2 * sqrt(2);
      Oa := 0.45724;
      Ob := 0.0778;
    end if;
  end constants;

  function m "Slope of the alpha function, alpha = [1 + m (1 - sqrt(T/Tc))]^2"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Real w "Acentric factor";
    output Real m;
  algorithm
    if eos == Kind.SRK then
      m := 0.48 + 1.574 * w - 0.176 * w ^ 2;
    elseif eos == Kind.PR78 and w > 0.491 then
      m := 0.379642 + 1.48503 * w - 0.164423 * w ^ 2 + 0.016666 * w ^ 3;
    else
      m := 0.37464 + 1.54226 * w - 0.26992 * w ^ 2;
    end if;
  end m;

  function compressibility "Compressibility factor: smallest (liquid) or largest (vapour) real root above B"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Real A, B;
    input Boolean liquid;
    output Real Z;
  protected
    Real u, w, sigma, epsilon, d, Oa, Ob;
    Real r[3, 2];
    Boolean found;
  algorithm
    (u, w, sigma, epsilon, d, Oa, Ob) := constants(eos);
//Z^3 + ((u - 1)B - 1) Z^2 + (A + (w - u)B^2 - uB) Z - (wB^3 + wB^2 + AB) = 0
    r := Modelica.Math.Polynomials.roots({1, (u - 1) * B - 1, A + (w - u) * B ^ 2 - u * B, -w * B ^ 3 - w * B ^ 2 - A * B});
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

  function mixture "Mixture parameters a, da/dT and b (van der Waals mixing rules)"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc], x[Nc], T;
    output Real am "a of the mixture";
    output Real dam "da/dT of the mixture";
    output Real ax[Nc] "sum_j x_j a_ij";
    output Real bm "b of the mixture";
    output Real b[Nc];
  protected
    constant Real R = Modelica.Constants.R;
    Real u, wc, sigma, epsilon, d, Oa, Ob;
    Real mi, s, a[Nc], da[Nc], q;
  algorithm
    (u, wc, sigma, epsilon, d, Oa, Ob) := constants(eos);
    for i in 1:Nc loop
      mi := m(eos, w[i]);
      q := Oa * R ^ 2 * Tc[i] ^ 2 / Pc[i];
      s := 1 + mi * (1 - sqrt(T / Tc[i]));
      a[i] := q * s ^ 2;
      da[i] := -q * mi * s / sqrt(T * Tc[i]);
      b[i] := Ob * R * Tc[i] / Pc[i];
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

  function lnPhi "Log fugacity coefficients"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real x[Nc], xfallback[Nc] "x of an absent phase is zero: the fallback keeps the (unused) result defined";
    input Real T, P;
    input Boolean liquid;
    output Real lnphi[Nc];
  protected
    constant Real R = Modelica.Constants.R;
    Real u, wc, sigma, epsilon, d, Oa, Ob;
    Real xn[Nc], am, dam, ax[Nc], bm, b[Nc], A, B, Z, L;
  algorithm
    (u, wc, sigma, epsilon, d, Oa, Ob) := constants(eos);
    xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
    (am, dam, ax, bm, b) := mixture(eos, Nc, Tc, Pc, w, kij, xn, T);
    A := am * max(P, 1e-6) / (R * T) ^ 2;
    B := bm * max(P, 1e-6) / (R * T);
    Z := compressibility(eos, A, B, liquid);
    L := log((Z + sigma * B) / (Z + epsilon * B));
    for i in 1:Nc loop
      lnphi[i] := b[i] / bm * (Z - 1) - log(Z - B) - A / (d * B) * (2 * ax[i] / am - b[i] / bm) * L;
    end for;
  end lnPhi;

  function departure "Enthalpy and entropy departures from the ideal gas at T, P (zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real H(unit = "kJ/kmol");
    output Real S(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R;
    Real u, wc, sigma, epsilon, d, Oa, Ob;
    Real am, dam, ax[Nc], bm, b[Nc], A, B, Z, L;
  algorithm
    (u, wc, sigma, epsilon, d, Oa, Ob) := constants(eos);
    if sum(x) > 1e-12 then
      (am, dam, ax, bm, b) := mixture(eos, Nc, Tc, Pc, w, kij, x / sum(x), T);
      A := am * max(P, 1e-6) / (R * T) ^ 2;
      B := bm * max(P, 1e-6) / (R * T);
      Z := compressibility(eos, A, B, liquid);
      L := log((Z + sigma * B) / (Z + epsilon * B));
      H := R * T * (Z - 1) + (T * dam - am) / (d * bm) * L;
      S := R * log(Z - B) + dam / (d * bm) * L;
    else
      H := 0;
      S := 0;
    end if;
  end departure;

  function saturation "Bubble (or dew) pressure of z at T by successive substitution from Wilson K-values, avoiding the trivial solution"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real z[Nc], T;
    input Boolean bubble "true: bubble point (z is the liquid); false: dew point (z is the vapour)";
    output Real Psat(unit = "Pa") "Bubble or dew pressure";
    output Real K[Nc] "K-values at the result";
    output Boolean converged;
  protected
    Real W[Nc] "Wilson: K = W/P", u[Nc] "Incipient phase", unew[Nc], S, Pn;
    Integer restarts;
  algorithm
    for i in 1:Nc loop
      W[i] := Pc[i] * exp(5.373 * (1 + w[i]) * (1 - Tc[i] / T));
    end for;
    if bubble then
      Psat := sum(z .* W);
      u := z .* W / Psat;
    else
      Psat := 1 / sum(z ./ W);
      u := z ./ W * Psat;
    end if;
    K := W / Psat;
    converged := false;
    restarts := 0;
    for it in 1:1000 loop
      if bubble then
        K := exp(lnPhi(eos, Nc, Tc, Pc, w, kij, z, z, T, Psat, true) - lnPhi(eos, Nc, Tc, Pc, w, kij, u, z, T, Psat, false));
      else
        K := exp(lnPhi(eos, Nc, Tc, Pc, w, kij, u, z, T, Psat, true) - lnPhi(eos, Nc, Tc, Pc, w, kij, z, z, T, Psat, false));
      end if;
      if max(abs(K .- 1)) < 1e-5 then
//Trivial solution (both phases on the same root): restart lower for a bubble point, higher for a dew point
        restarts := restarts + 1;
        if restarts > 60 then
          break; // no saturation point at this temperature
        end if;
        Psat := if bubble then 0.8 * Psat else 1.25 * Psat;
        u := if bubble then z .* W / sum(z .* W) else z ./ W / sum(z ./ W);
      else
        S := if bubble then sum(z .* K) else sum(z ./ K);
        unew := if bubble then z .* K / S else z ./ K / S;
        Pn := if bubble then Psat * S else Psat / S;
        converged := abs(S - 1) < 1e-13 and max(abs(unew - u)) < 1e-13;
        u := unew;
        Psat := Pn;
        if converged then
          break;
        end if;
      end if;
    end for;
  end saturation;

  function flashK "K-values of a two-phase PT flash by successive substitution, started from K interpolated between the dew and bubble points"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real z[Nc], T, P;
    input Real Pb, Kb[Nc] "Bubble pressure and K-values there";
    input Real Pd, Kd[Nc] "Dew pressure and K-values there";
    output Real K[Nc];
  protected
    Real f, beta, lo, hi, g, x[Nc], y[Nc], Knew[Nc];
  algorithm
    if P >= Pb then
      K := Kb;
    elseif P <= Pd then
      K := Kd;
    else
      f := log(P / Pd) / log(Pb / Pd);
      K := exp((1 - f) * log(Kd) + f * log(Kb));
      for it in 1:2000 loop
//Rachford-Rice by bisection on [0, 1] (the function decreases with beta)
        lo := 0;
        hi := 1;
        for k in 1:100 loop
          beta := (lo + hi) / 2;
          g := sum(z .* (K .- 1) ./ (1 .+ beta * (K .- 1)));
          if g > 0 then
            lo := beta;
          else
            hi := beta;
          end if;
        end for;
        x := z ./ (1 .+ beta * (K .- 1));
        y := K .* x;
        Knew := exp(lnPhi(eos, Nc, Tc, Pc, w, kij, x / sum(x), z, T, P, true) - lnPhi(eos, Nc, Tc, Pc, w, kij, y / sum(y), z, T, P, false));
        if max(abs(Knew ./ K .- 1)) < 1e-14 then
          K := Knew;
          break;
        end if;
        K := Knew;
      end for;
    end if;
  end flashK;
  annotation(
    Documentation(info = "<html><head></head><body><p>Functions for a two-parameter cubic equation of state</p><p>P = RT/(V - b) - a(T)/[(V + &sigma;b)(V + &epsilon;b)]</p><p>with a<sub>i</sub> = &Omega;<sub>a</sub> R<sup>2</sup>T<sub>c,i</sub><sup>2</sup>/P<sub>c,i</sub> [1 + m<sub>i</sub>(1 - &radic;(T/T<sub>c,i</sub>))]<sup>2</sup>, b<sub>i</sub> = &Omega;<sub>b</sub> RT<sub>c,i</sub>/P<sub>c,i</sub>, a = &Sigma;&Sigma; x<sub>i</sub>x<sub>j</sub>(1 - k<sub>ij</sub>)&radic;(a<sub>i</sub>a<sub>j</sub>) and b = &Sigma; x<sub>i</sub>b<sub>i</sub>.</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"3\"><tr><th>Kind</th><th>&sigma;</th><th>&epsilon;</th><th>&Omega;<sub>a</sub></th><th>&Omega;<sub>b</sub></th><th>m(&omega;)</th></tr><tr><td>PR</td><td>1 + &radic;2</td><td>1 - &radic;2</td><td>0.45724</td><td>0.0778</td><td>0.37464 + 1.54226&omega; - 0.26992&omega;<sup>2</sup></td></tr><tr><td>PR78</td><td>1 + &radic;2</td><td>1 - &radic;2</td><td>0.45724</td><td>0.0778</td><td>as PR for &omega; &le; 0.491, else 0.379642 + 1.48503&omega; - 0.164423&omega;<sup>2</sup> + 0.016666&omega;<sup>3</sup></td></tr><tr><td>SRK</td><td>1</td><td>0</td><td>0.42748</td><td>0.08664</td><td>0.48 + 1.574&omega; - 0.176&omega;<sup>2</sup></td></tr></table><p>Fugacity coefficients and departures, with A = aP/(RT)<sup>2</sup>, B = bP/(RT) and L = ln[(Z + &sigma;B)/(Z + &epsilon;B)]:</p><p>ln &phi;<sub>i</sub> = b<sub>i</sub>/b (Z - 1) - ln(Z - B) - A/[(&sigma; - &epsilon;)B] (2&Sigma;<sub>j</sub>x<sub>j</sub>a<sub>ij</sub>/a - b<sub>i</sub>/b) L</p><p>H<sup>R</sup> = RT(Z - 1) + (T da/dT - a)/[(&sigma; - &epsilon;)b] L,&nbsp;&nbsp;S<sup>R</sup> = R ln(Z - B) + (da/dT)/[(&sigma; - &epsilon;)b] L</p><p>Used by <a href=\"modelica://Simulator.Files.ThermodynamicPackages.CubicEquationOfState\">CubicEquationOfState</a> and the phase envelopes in <a href=\"modelica://Simulator.BinaryPhaseEnvelope\">BinaryPhaseEnvelope</a>.</p></body></html>"));
end CubicEOS;
