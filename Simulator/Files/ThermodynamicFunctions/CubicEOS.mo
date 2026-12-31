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
    Real r[3], c2, c1, c0, df, dZ, p, q, dis, t;
    Boolean found;
  algorithm
    (u, w, sigma, epsilon, d, Oa, Ob) := constants(eos);
//Z^3 + ((u - 1)B - 1) Z^2 + (A + (w - u)B^2 - uB) Z - (wB^3 + wB^2 + AB) = 0
    c2 := (u - 1) * B - 1;
    c1 := A + (w - u) * B ^ 2 - u * B;
    c0 := -w * B ^ 3 - w * B ^ 2 - A * B;
    found := false;
    Z := 0;
    if liquid and B > 0 and B < 3e-3 then
//Liquid root at low pressure. Polynomial roots are only accurate in absolute terms, which is not
//enough for ln(Z - B) when Z is 1e-8 (saturation pressures of a few Pa). The cubic is negative at
//Z = B and concave above it, so Newton steps from B rise to the liquid root without overshooting.
      Z := B;
      for k in 1:100 loop
        df := (3 * Z + 2 * c2) * Z + c1;
        if not df > 0 or Z > 1e-2 then
          break; // no liquid root: use the polynomial roots
        end if;
        dZ := -(((Z + c2) * Z + c1) * Z + c0) / df;
        Z := Z + dZ;
        if abs(dZ) <= 1e-12 * Z then
          found := Z > B;
          break;
        end if;
      end for;
    end if;
    if not found then
//Closed-form roots (Cardano; three real roots with the cosine formula), refined below with Newton steps
      p := c1 - c2 ^ 2 / 3;
      q := c2 * (2 * c2 ^ 2 / 27 - c1 / 3) + c0;
      dis := (q / 2) ^ 2 + (p / 3) ^ 3;
      if dis > 0 then
        t := (abs(q) / 2 + sqrt(dis)) ^ (1 / 3);
        r := fill((if q > 0 then -1 else 1) * (t - p / (3 * t)) - c2 / 3, 3);
      else
        t := acos(max(-1, min(1, if p < 0 then 3 * q / (2 * p) * sqrt(-3 / p) else 0))) / 3;
        r := {2 * sqrt(max(-p / 3, 0)) * cos(t - 2 * Modelica.Constants.pi * k / 3) - c2 / 3 for k in 0:2};
      end if;
      Z := 0;
      for k in 1:3 loop
        if r[k] > B and (not found or (liquid and r[k] < Z) or (not liquid and r[k] > Z)) then
          Z := r[k];
          found := true;
        end if;
      end for;
      if found then
        for k in 1:4 loop
          df := (3 * Z + 2 * c2) * Z + c1;
          dZ := if abs(df) > 1e-12 then -(((Z + c2) * Z + c1) * Z + c0) / df else 0;
          if abs(dZ) > 1e-4 * Z or not Z + dZ > B then
            break; // next to a double root: keep the closed-form value
          end if;
          Z := Z + dZ;
          if abs(dZ) <= 1e-15 * Z then
            break;
          end if;
        end for;
      end if;
      if not found then
        Z := if liquid then 1.1 * B else 1 + B; // no physical root (only during solver iterations)
      end if;
    end if;
  end compressibility;

  function pureTerms "sqrt(a), (da/dT)/a and b of the pure components at T"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], T;
    output Real sa[Nc] "sqrt(a)";
    output Real da[Nc] "(da/dT) / a";
    output Real b[Nc];
  protected
    constant Real R = Modelica.Constants.R;
    Real u, wc, sigma, epsilon, d, Oa, Ob;
    Real mi, s, q;
  algorithm
    (u, wc, sigma, epsilon, d, Oa, Ob) := constants(eos);
    for i in 1:Nc loop
      mi := m(eos, w[i]);
      q := Oa * R ^ 2 * Tc[i] ^ 2 / Pc[i];
      s := 1 + mi * (1 - sqrt(T / Tc[i]));
      sa[i] := sqrt(q) * abs(s);
      da[i] := -mi / (s * sqrt(T * Tc[i]));
      b[i] := Ob * R * Tc[i] / Pc[i];
    end for;
  end pureTerms;

  function pairTerms "a_ij = (1 - kij) sqrt(a_i a_j) and b_i at T: they do not depend on composition or pressure, so an iteration at fixed T needs them only once"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc], T;
    output Real aij[Nc, Nc];
    output Real b[Nc];
  protected
    Real sa[Nc], da[Nc];
  algorithm
    (sa, da, b) := pureTerms(eos, Nc, Tc, Pc, w, T);
    for i in 1:Nc loop
      for j in 1:Nc loop
        aij[i, j] := (1 - kij[i, j]) * sa[i] * sa[j];
      end for;
    end for;
  end pairTerms;

  function mixingRules "Mixture a and b (van der Waals mixing rules) from the pair terms"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real aij[Nc, Nc], b[Nc] "From pairTerms";
    input Real x[Nc] "Composition; it need not add up to 1";
    output Real am "a of the mixture";
    output Real ax[Nc] "sum_j x_j a_ij";
    output Real bm "b of the mixture";
  protected
    Real s, t;
  algorithm
    s := 0;
    for i in 1:Nc loop
      s := s + x[i];
    end for;
    am := 0;
    bm := 0;
    for i in 1:Nc loop
      t := 0;
      for j in 1:Nc loop
        t := t + x[j] * aij[i, j];
      end for;
      ax[i] := t / s;
      am := am + x[i] * ax[i];
      bm := bm + x[i] * b[i];
    end for;
    am := am / s;
    bm := bm / s;
  end mixingRules;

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
    Real sa[Nc] "sqrt(a)", da[Nc] "(da/dT) / a";
  algorithm
    (sa, da, b) := pureTerms(eos, Nc, Tc, Pc, w, T);
    am := 0;
    dam := 0;
    for i in 1:Nc loop
      ax[i] := 0;
      for j in 1:Nc loop
        ax[i] := ax[i] + x[j] * (1 - kij[i, j]) * sa[j];
      end for;
      ax[i] := ax[i] * sa[i];
      am := am + x[i] * ax[i];
      dam := dam + x[i] * ax[i] * da[i]; // kij is symmetric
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
    Real aij[Nc, Nc], b[Nc];
  algorithm
    (aij, b) := pairTerms(eos, Nc, Tc, Pc, w, kij, T);
    lnphi := lnPhiPairs(eos, Nc, aij, b, x, xfallback, T, P, liquid);
  end lnPhi;

  function lnPhiPairs "Log fugacity coefficients of the composition x, from the pair terms at T"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real aij[Nc, Nc], b[Nc] "From pairTerms";
    input Real x[Nc] "Composition; it need not add up to 1";
    input Real xfallback[Nc] "x of an absent phase is zero: the fallback keeps the (unused) result defined";
    input Real T, P;
    input Boolean liquid;
    output Real lnphi[Nc];
  protected
    Real am, ax[Nc], bm;
  algorithm
    (am, ax, bm) := mixingRules(Nc, aij, b, if sum(x) > 1e-12 then x else xfallback);
    lnphi := lnPhiMixture(eos, Nc, b, am, ax, bm, T, P, liquid);
  end lnPhiPairs;

  function lnPhiMixture "Log fugacity coefficients from the mixture terms: for a composition that stays the same while the pressure changes"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real b[Nc] "From pairTerms";
    input Real am, ax[Nc], bm "From mixingRules";
    input Real T, P;
    input Boolean liquid;
    output Real lnphi[Nc];
  protected
    constant Real R = Modelica.Constants.R;
    Real u, wc, sigma, epsilon, d, Oa, Ob;
    Real A, B, Z, L, q, c;
  algorithm
    (u, wc, sigma, epsilon, d, Oa, Ob) := constants(eos);
    A := am * max(P, 1e-60) / (R * T) ^ 2;
    B := bm * max(P, 1e-60) / (R * T);
    Z := compressibility(eos, A, B, liquid);
    L := log((Z + sigma * B) / (Z + epsilon * B));
    q := A / (d * B) * L;
    c := log(Z - B);
    for i in 1:Nc loop
      lnphi[i] := b[i] / bm * (Z - 1) - c - q * (2 * ax[i] / am - b[i] / bm);
    end for;
  end lnPhiMixture;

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
      A := am * max(P, 1e-60) / (R * T) ^ 2;
      B := bm * max(P, 1e-60) / (R * T);
      Z := compressibility(eos, A, B, liquid);
      L := log((Z + sigma * B) / (Z + epsilon * B));
      H := R * T * (Z - 1) + (T * dam - am) / (d * bm) * L;
      S := R * log(Z - B) + dam / (d * bm) * L;
    else
      H := 0;
      S := 0;
    end if;
  end departure;

  function heatCapacity "Heat capacity departure from the ideal gas at T, P: the temperature derivative of the enthalpy of departure (zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real Cp(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R;
    Real u, wc, sigma, epsilon, d, Oa, Ob;
    Real sa[Nc], da[Nc], b[Nc], y[Nc], am, dam, s2, bm, A, B, Z, D, PT, PV;
  algorithm
    (u, wc, sigma, epsilon, d, Oa, Ob) := constants(eos);
    if sum(x) > 1e-12 then
      y := x / sum(x);
      (sa, da, b) := pureTerms(eos, Nc, Tc, Pc, w, T);
      am := 0;
      dam := 0;
      s2 := 0;
      for i in 1:Nc loop
        for j in 1:Nc loop
          am := am + y[i] * y[j] * (1 - kij[i, j]) * sa[i] * sa[j];
          dam := dam + y[i] * y[j] * (1 - kij[i, j]) * sa[i] * sa[j] * da[i];
          s2 := s2 + y[i] * y[j] * (1 - kij[i, j]) * sa[i] * da[i] * sa[j] * da[j] / 4;
        end for;
      end for;
      bm := sum(y .* b);
      A := am * max(P, 1e-60) / (R * T) ^ 2;
      B := bm * max(P, 1e-60) / (R * T);
      Z := compressibility(eos, A, B, liquid);
      D := (Z + sigma * B) * (Z + epsilon * B);
//(T/P) dP/dT at constant volume, and (RT/P^2) dP/dV at constant temperature
      PT := 1 / (Z - B) - T * dam * max(P, 1e-60) / (R * T) ^ 2 / D;
      PV := A * (2 * Z + u * B) / D ^ 2 - 1 / (Z - B) ^ 2;
//sqrt(a_i) is linear in sqrt(T): T a'' = -a'/2 + 2 T sum(x_i x_j (1 - kij) sqrt(a_i)' sqrt(a_j)').
//PV is zero at the limit of stability, where the heat capacity is infinite
      Cp := (2 * T * s2 - dam / 2) / (d * bm) * log((Z + sigma * B) / (Z + epsilon * B)) - R * PT ^ 2 / min(PV, -1e-6 / (Z - B) ^ 2) - R;
    else
      Cp := 0;
    end if;
  end heatCapacity;

  function pureSaturation "Saturation pressure of a pure component at T"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Real Tc, Pc, w, T;
    output Real Psat(unit = "Pa") "Saturation pressure, 1e12 Pa if there is none";
    output Real K "Fugacity coefficient of the liquid / of the vapour at Psat";
    output Boolean converged "false: none, T is at or above the critical temperature";
  protected
    constant Real R = Modelica.Constants.R;
    Real a, da, ax[1], b, bi[1], ZL, ZV, dl, lo, hi, Pn, phL[1], phV[1];
  algorithm
    Psat := Pc * exp(5.373 * (1 + w) * (1 - Tc / T));
    K := 1;
    converged := false;
    if T < Tc then
      (a, da, ax, b, bi) := mixture(eos, 1, {Tc}, {Pc}, {w}, {{0}}, {1}, T);
      lo := 0;
      hi := 0;
      for it in 1:200 loop
        ZL := compressibility(eos, a * Psat / (R * T) ^ 2, b * Psat / (R * T), true);
        ZV := compressibility(eos, a * Psat / (R * T) ^ 2, b * Psat / (R * T), false);
        if ZV - ZL < 1e-7 * ZV then
//One phase only: a dense fluid is above the saturation pressure, a light one below it
          if ZV * R * T / Psat < 0.32 * R * Tc / Pc then
            hi := Psat;
            Pn := if lo > 0 then sqrt(lo * hi) else 0.95 * Psat;
          else
            lo := Psat;
            Pn := if hi > 0 then sqrt(lo * hi) else 1.05 * Psat;
          end if;
        else
          phL := lnPhi(eos, 1, {Tc}, {Pc}, {w}, {{0}}, {1}, {1}, T, Psat, true);
          phV := lnPhi(eos, 1, {Tc}, {Pc}, {w}, {{0}}, {1}, {1}, T, Psat, false);
          dl := phL[1] - phV[1];
          K := exp(dl);
          converged := abs(dl) < 1e-13 * max(1, abs(phL[1]));
          if dl > 0 then
            lo := Psat;
          else
            hi := Psat;
          end if;
//Newton step in ln(P): d(ln phi)/d(ln P) = Z - 1
          Pn := Psat * exp(max(-2, min(2, dl / (ZV - ZL))));
          if lo > 0 and hi > 0 and (Pn < lo or Pn > hi) then
            Pn := sqrt(lo * hi);
          end if;
        end if;
        if converged or lo > 0 and hi > 0 and hi - lo < 1e-15 * lo then
          converged := true;
          break;
        end if;
        Psat := Pn;
      end for;
    end if;
    if not converged then
      Psat := 1e12;
      K := 1;
    end if;
  end pureSaturation;

  function saturation "Bubble (or dew) pressure of z at T by successive substitution from Wilson K-values, avoiding the trivial solution"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real z[Nc], T;
    input Boolean bubble "true: bubble point (z is the liquid); false: dew point (z is the vapour)";
    input Real P0(unit = "Pa") = 0 "Start pressure; 0: start from Wilson K-values";
    input Real u0[Nc] = zeros(Nc) "Start composition of the incipient phase, used if P0 > 0";
    output Real Psat(unit = "Pa") "Bubble or dew pressure";
    output Real K[Nc] "K-values at the result";
    output Boolean converged;
  protected
    Real W[Nc] "Wilson: K = W/P", u[Nc] "Incipient phase", unew[Nc], S, Pn;
    Real l[Nc + 1] "ln of the incipient phase and of Psat", l1[Nc + 1], dl[Nc + 1], dl0[Nc + 1], lam;
    Real aij[Nc, Nc], b[Nc], am, ax[Nc], bm "Pair terms at T, and mixture terms of z";
    Boolean near, extrapolated;
    Integer restarts, n "Steps since the last extrapolation or restart";
  algorithm
    for i in 1:Nc loop
      W[i] := Pc[i] * exp(5.373 * (1 + w[i]) * (1 - Tc[i] / T));
    end for;
    if Nc == 1 then
//Pure component: K = 1 is the solution, not a sign of the trivial one
      (Psat, S, converged) := pureSaturation(eos, Tc[1], Pc[1], w[1], T);
      K := fill(S, Nc);
      return;
    end if;
//a_ij and b at T, and the mixture terms of z, are the same in every step
    (aij, b) := pairTerms(eos, Nc, Tc, Pc, w, kij, T);
    (am, ax, bm) := mixingRules(Nc, aij, b, z);
//Accelerated; if that finds nothing, once more without extrapolation, which can step over a
//saturation point close to the highest temperature of the two-phase region
    for accelerate in {true, false} loop
      if bubble then
        Psat := sum(z .* W);
        u := z .* W / Psat;
      else
        Psat := 1 / sum(z ./ W);
        u := z ./ W * Psat;
      end if;
      if P0 > 0 then
        Psat := P0;
        u := u0;
      end if;
      K := W / Psat;
      converged := false;
      extrapolated := false;
      restarts := 0;
      n := 0;
      dl := zeros(Nc + 1);
      dl0 := dl;
      for it in 1:1000 loop
        if bubble then
          K := exp(lnPhiMixture(eos, Nc, b, am, ax, bm, T, Psat, true) - lnPhiPairs(eos, Nc, aij, b, u, z, T, Psat, false));
        else
          K := exp(lnPhiPairs(eos, Nc, aij, b, u, z, T, Psat, true) - lnPhiMixture(eos, Nc, b, am, ax, bm, T, Psat, false));
        end if;
        if max(abs(K .- 1)) < 1e-5 then
//Trivial solution (both phases on the same root): restart lower for a bubble point, higher for a dew point
          restarts := restarts + 1;
          if P0 > 0 or restarts > (if bubble then 15 else 60) then
//No saturation point at this temperature. (In a scan of 300 mixtures from 90 K to above their critical
//temperatures, no bubble point needed more than 6 restarts, but dew points at high pressure up to 25.)
            break;
          end if;
          Psat := if bubble then 0.8 * Psat else 1.25 * Psat;
          u := if bubble then z .* W / sum(z .* W) else z ./ W / sum(z ./ W);
          n := 0;
        else
          S := if bubble then sum(z .* K) else sum(z ./ K);
          if not (S > 0 and (if bubble then Psat * S else Psat / max(S, 1e-300)) < 1e10) then
//The search runs away to pressures where the equation has no meaning: there is no such point
            Psat := 1e12;
            K := fill(1, Nc);
            break;
          end if;
          unew := if bubble then z .* K / S else z ./ K / S;
          Pn := if bubble then Psat * S else Psat / S;
          converged := abs(S - 1) < 1e-13 and max(abs(unew - u)) < 1e-13;
//Successive substitution, extrapolated along the dominant eigenvector once it converges steadily
//(not towards the trivial solution, where all K-values approach 1)
          near := abs(S - 1) < 0.1 and max(abs(K .- 1)) > 0.05;
          if near then
            l := cat(1, log({max(u[i], 1e-250) for i in 1:Nc}), {log(Psat)});
            l1 := cat(1, log({max(unew[i], 1e-250) for i in 1:Nc}), {log(Pn)});
            dl := l1 - l;
          end if;
          n := if near then n + 1 else 0;
          u := unew;
          Psat := Pn;
          if converged then
            break;
          end if;
          if accelerate and n >= 4 and max(abs(dl)) < 0.1 and max(abs(dl)) > 1e-12 then
            lam := sum(dl .* dl0) / max(sum(dl0 .* dl0), 1e-300);
            if lam > 0.05 and lam < 0.98 and sum((dl - lam * dl0) .^ 2) < 0.01 * sum(dl .^ 2) then
              l := l1 + dl * lam / (1 - lam);
              if max(abs(l - l1)) < 0.2 then
                u := {if z[i] > 0 then exp(l[i]) else 0 for i in 1:Nc};
                u := u / sum(u);
                Psat := exp(l[Nc + 1]);
                n := 0;
                extrapolated := true;
              end if;
            end if;
          end if;
          dl0 := dl;
        end if;
      end for;
      if converged or not extrapolated then
        break;
      end if;
    end for;
  end saturation;

  function stationaryPoint "Stationary point of the tangent plane distance of z at T, P, from a liquid-like or vapour-like start (Michelsen, 1982)"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real aij[Nc, Nc], b[Nc] "From pairTerms";
    input Real z[Nc], T, P;
    input Real d[Nc] "ln(z) + ln(phi(z)) of the mixture";
    input Real U0[Nc] "Start: mole numbers of the trial phase";
    input Boolean liquid "Trial phase on the liquid (true) or vapour (false) root";
    input Real tol;
    output Real lnS "log of the sum of U: > 0 if the mixture is unstable with respect to this trial phase";
    output Real U[Nc] "Mole numbers of the trial phase at the stationary point";
    output Boolean nontrivial "false: the trial phase became the mixture itself";
  protected
    Real l[Nc], ln[Nc], lz[Nc], dl[Nc], dl0[Nc], e, lam;
  algorithm
    l := log({max(U0[i], 1e-250) for i in 1:Nc});
    lz := log({max(z[i], 1e-250) for i in 1:Nc});
    dl0 := zeros(Nc);
    nontrivial := true;
    for it in 1:1000 loop
      ln := d - lnPhiPairs(eos, Nc, aij, b, exp(l), z, T, P, liquid);
      dl := ln - l;
      if sum((ln - lz) .^ 2) < 1e-4 then
        l := ln;
        nontrivial := false;
        break;
      end if;
      e := max(abs(dl));
      if not e < 1e6 then
        nontrivial := false; // not a number: unphysical T or P during solver iterations
        break;
      end if;
//Successive substitution, accelerated every fifth step along the dominant eigenvector
      if mod(it, 5) == 0 and e > tol then
        lam := sum(dl .* dl0) / max(sum(dl0 .* dl0), 1e-300);
        if lam > 0 and lam < 0.98 then
          ln := ln + dl * lam / (1 - lam);
        end if;
      end if;
      l := ln;
      dl0 := dl;
      if e < tol then
        break;
      end if;
    end for;
    U := exp(l);
    lnS := if nontrivial then log(sum(U)) else 0;
  end stationaryPoint;

  function dewPoint "Dew pressure of z at T: the lowest pressure at which a liquid forms, also when that is nearly pure water or another component that does not mix with the rest"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real z[Nc], T;
    output Real Psat(unit = "Pa") "Dew pressure";
    output Real K[Nc] "K-values at the result";
    output Boolean found;
  protected
    Real P1, K1[Nc], x[Nc], lnV[Nc], lnL[Nc], aij[Nc, Nc], b[Nc];
    Boolean ok, tried, known;
  algorithm
    (Psat, K, found) := saturation(eos, Nc, Tc, Pc, w, kij, z, T, false);
    if Nc > 1 then
//The search above starts from a liquid in which all components are mixed. If one of them hardly mixes
//with the others (water with hydrocarbons), the first liquid can be that component, nearly pure, and the
//search misses it: it finds the other liquid, at a higher pressure, or nothing at all.
//So try the pure liquid of each component. If a dew point is known, one evaluation there tells whether
//the pure liquid would have formed already at a lower pressure.
      (aij, b) := pairTerms(eos, Nc, Tc, Pc, w, kij, T);
      known := found;
      if known then
        lnV := lnPhiPairs(eos, Nc, aij, b, z, z, T, Psat, false);
      end if;
      for i in 1:Nc loop
        tried := z[i] > 0;
        if tried then
          x := {if j == i then 1 else 0 for j in 1:Nc};
          if known then
            tried := z[i] / K[i] < 0.9;
            if tried then
              lnL := lnPhiPairs(eos, Nc, aij, b, x, x, T, Psat, true);
              tried := log(z[i]) + lnV[i] > lnL[i];
              P1 := Psat;
            end if;
          else
            P1 := min(1e8, Pc[i] / z[i] * exp(5.373 * (1 + w[i]) * (1 - Tc[i] / T)));
          end if;
        end if;
        if tried then
          (P1, K1, ok) := saturation(eos, Nc, Tc, Pc, w, kij, z, T, false, P1, x);
          if ok and P1 < (if found then Psat else 1e9) then
            Psat := P1;
            K := K1;
            found := true;
            if known then
              lnV := lnPhiPairs(eos, Nc, aij, b, z, z, T, Psat, false);
            end if;
          end if;
        end if;
      end for;
    end if;
  end dewPoint;

  function upperBoundary "Upper pressure limit of the two-phase region of z at T: bubble point below the mixture critical temperature, upper (retrograde) dew point above it"
    extends Modelica.Icons.Function;
    input Kind eos;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real z[Nc], T;
    output Real Psat(unit = "Pa") "Bubble pressure or upper dew pressure";
    output Real K[Nc] "K-values there";
    output Boolean found "false: no upper limit; Psat is then 1e12 Pa";
    output Boolean retrograde "true: Psat is an upper dew point (z is the vapour)";
  protected
    Real lz[Nc], P, Pd, Kd[Nc], lo, hi, flo, fhi, f, step, tol, d[Nc], dL[Nc], dV[Nc];
    Real aij[Nc, Nc], b[Nc], am, ax[Nc], bm "Pair terms at T, and mixture terms of z";
    Real UL[Nc], UV[Nc], UL1[Nc], UV1[Nc], sL, sV;
    Boolean dewok, nL, nV, haslo, hashi, inside;
    Integer side;
  algorithm
    retrograde := false;
    (Psat, K, found) := saturation(eos, Nc, Tc, Pc, w, kij, z, T, true);
    if not found then
      (Pd, Kd, dewok) := dewPoint(eos, Nc, Tc, Pc, w, kij, z, T);
      if dewok and Pd > 0 and Pd < 1e10 then
//No bubble point from successive substitution, but there is a (lower) dew point: follow the
//two-phase region up from it until the mixture is stable against both a liquid-like and a
//vapour-like trial phase, then close in on that limit.
        lz := log({max(z[i], 1e-250) for i in 1:Nc});
        (aij, b) := pairTerms(eos, Nc, Tc, Pc, w, kij, T);
        (am, ax, bm) := mixingRules(Nc, aij, b, z);
        UL := exp(lz) ./ Kd;
        UV := exp(lz) .* Kd;
        lo := Pd;
        hi := 0;
        haslo := false;
        hashi := false;
        flo := 0;
        fhi := 0;
        side := 0;
        step := 0.01;
        P := Pd;
        for k in 1:300 loop
          if hi <= 0 then
            P := P * (1 + step);
//Larger steps at low pressure, where the dew point of a heavy component can be far below 1 Pa
            step := min(if P < 1e4 then 2 else 0.1, 1.5 * step);
            tol := 1e-6;
          else
            P := if haslo and hashi then lo + (hi - lo) * flo / (flo - fhi) else (lo + hi) / 2;
            tol := 1e-13;
          end if;
//Mixture on its stable root
          dL := lnPhiMixture(eos, Nc, b, am, ax, bm, T, P, true);
          dV := lnPhiMixture(eos, Nc, b, am, ax, bm, T, P, false);
          d := lz + (if sum(z .* dL) < sum(z .* dV) then dL else dV);
          (sL, UL1, nL) := stationaryPoint(eos, Nc, aij, b, z, T, P, d, UL, true, tol);
          (sV, UV1, nV) := stationaryPoint(eos, Nc, aij, b, z, T, P, d, UV, false, tol);
          f := if nL and nV then max(sL, sV) elseif nL then sL elseif nV then sV else 0;
          inside := (nL or nV) and f > (if hi <= 0 then 1e-9 else 0);
          if inside then
            if haslo and hashi and side == 1 then
              fhi := fhi / 2;
            end if;
            lo := P;
            side := 1;
            if hi > 0 then
              flo := f;
              haslo := true;
            end if;
            if nL then
              UL := UL1;
            end if;
            if nV then
              UV := UV1;
            end if;
            retrograde := nL and (not nV or sL >= sV);
          else
            if haslo and hashi and side == (-1) then
              flo := flo / 2;
            end if;
            hi := P;
            side := -1;
            hashi := (nL or nV) and f < 0;
            fhi := f;
          end if;
          if hi > 0 and ((nL or nV) and abs(f) < 1e-13 or hi / lo - 1 < 1e-13) then
//K-values from this last pressure, also when it is just outside the two-phase region
            if nL then
              UL := UL1;
            end if;
            if nV then
              UV := UV1;
            end if;
            break;
          end if;
          if hi <= 0 and P > 1e9 then // 10 000 bar: beyond the use of the equation
            break;
          end if;
        end for;
        found := hi > 0;
        if found then
          Psat := P;
          K := if retrograde then exp(lz - log(UL)) else exp(log(UV) - lz);
        else
          retrograde := false;
        end if;
      end if;
      if not found then
//No upper limit (two phases at any pressure above the dew point, as for many mixtures with hydrogen),
//or no saturation at all (then the fluid is taken as vapour)
        Psat := 1e12;
        K := fill(1, Nc);
      end if;
    end if;
  end upperBoundary;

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
    Real aij[Nc, Nc], b[Nc] "Pair terms at T, the same in every step";
  algorithm
    if P >= Pb then
      K := Kb;
    elseif P <= Pd then
      K := Kd;
    else
      if Pb > 1e11 then
//No upper limit of the two-phase region: from the dew point, with K inversely proportional to the pressure
        K := Kd * Pd / P;
      else
        f := log(P / Pd) / log(Pb / Pd);
        K := exp((1 - f) * log(Kd) + f * log(Kb));
      end if;
      (aij, b) := pairTerms(eos, Nc, Tc, Pc, w, kij, T);
      for it in 1:2000 loop
//Rachford-Rice by bisection on [0, 1] (the function decreases with beta)
        lo := 0;
        hi := 1;
        for k in 1:100 loop
          beta := (lo + hi) / 2;
          g := 0;
          for i in 1:Nc loop
            g := g + z[i] * (K[i] - 1) / (1 + beta * (K[i] - 1));
          end for;
          if g > 0 then
            lo := beta;
          else
            hi := beta;
          end if;
        end for;
        x := z ./ (1 .+ beta * (K .- 1));
        y := K .* x;
        Knew := exp(lnPhiPairs(eos, Nc, aij, b, x, z, T, P, true) - lnPhiPairs(eos, Nc, aij, b, y, z, T, P, false));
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
