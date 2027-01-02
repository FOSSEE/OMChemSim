within OMChemSim.Files.ThermodynamicFunctions;

package LeeKesler "Lee-Kesler corresponding-states functions: Lee-Kesler-Plocker property package and Lee-Kesler departures of PR/LK"
  extends Modelica.Icons.FunctionsPackage;
  //====================================================================
  //  Lee-Kesler (1975): z = z(s) + (w/w(h)) (z(h) - z(s)), each fluid from a modified
  //  Benedict-Webb-Rubin equation in reduced variables (simple fluid s, n-octane reference h).
  //  Mixtures use pseudo-critical constants:
  //    Lee-Kesler (1975), for the PR/LK departures:  eta = 1, k_ij = 1, Vc_i = (0.2905 - 0.085 w_i) R Tc_i/Pc_i
  //    Plocker et al. (1978), for LKP:                eta = 1/4, k_ij from BIPLKP, Vc from the database
  //  with v_ij = (Vc_i^(1/3) + Vc_j^(1/3))^3/8, t_ij = k_ij sqrt(Tc_i Tc_j),
  //  Vcm = sum x_i x_j v_ij, Tcm = sum x_i x_j v_ij^eta t_ij / Vcm^eta,
  //  wm = sum x_i w_i, Pcm = (0.2905 - 0.085 wm) R Tcm / Vcm.
  //====================================================================
  constant Real wh = 0.3978 "Acentric factor of the reference fluid";

  function constants "Constants of the simple (reference = false) or reference (reference = true) fluid"
    extends Modelica.Icons.Function;
    input Boolean reference;
    output Real b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma;
  algorithm
    if reference then
      b1 := 0.2026579;
      b2 := 0.331511;
      b3 := 0.027655;
      b4 := 0.203488;
      c1 := 0.0313385;
      c2 := 0.0503618;
      c3 := 0.016901;
      c4 := 0.041577;
      d1 := 0.000048736;
      d2 := 0.00000740336;
      beta := 1.226;
      gamma := 0.03754;
    else
      b1 := 0.1181193;
      b2 := 0.265728;
      b3 := 0.15479;
      b4 := 0.030323;
      c1 := 0.0236744;
      c2 := 0.0186984;
      c3 := 0;
      c4 := 0.042724;
      d1 := 0.0000155488;
      d2 := 0.0000623689;
      beta := 0.65392;
      gamma := 0.060167;
    end if;
  end constants;

  function residual "Pr Vr/Tr - z(Vr, Tr) of one fluid (zero at a root)"
    extends Modelica.Icons.Function;
    input Boolean reference;
    input Real Tr, Pr, Vr;
    output Real f;
  protected
    Real b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma, B, C, D;
  algorithm
    (b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma) := constants(reference);
    B := b1 - b2 / Tr - b3 / Tr ^ 2 - b4 / Tr ^ 3;
    C := c1 - c2 / Tr + c3 / Tr ^ 3;
    D := d1 + d2 / Tr;
    f := Pr * Vr / Tr - (1 + B / Vr + C / Vr ^ 2 + D / Vr ^ 5 + c4 / (Tr ^ 3 * Vr ^ 2) * (beta + gamma / Vr ^ 2) * exp(-gamma / Vr ^ 2));
  end residual;

  function reducedVolume "Reduced volume of one fluid: smallest root (liquid) or largest root (vapour)"
    extends Modelica.Icons.Function;
    input Boolean reference;
    input Real Tr, Pr;
    input Boolean liquid;
    output Real Vr;
  protected
    Real lo, hi, flo, fhi, fm, Vm;
  algorithm
//The residual is -inf at Vr -> 0 and +inf at Vr -> inf. Above the critical temperature or pressure of the fluid
//(checked numerically for both fluids: Tr > 0.998, or Pr > 1 with Tr > 0.4) it has one root only: bracket it at once.
//Otherwise scan in small steps, so that the first sign change from below is the smallest root and the first from
//above the largest. Below Vr = 0.07 there is at most one root.
    if Tr > 1.01 or Pr > 1.1 and Tr > 0.4 then
      lo := 1e-3;
      hi := max(1, Tr / max(Pr, 1e-70));
      flo := residual(reference, Tr, Pr, hi);
      if flo > 0 then
        while flo > 0 and hi > 2e-3 loop
          hi := hi / 2;
          flo := residual(reference, Tr, Pr, hi);
        end while;
        lo := if flo > 0 then 1e-3 else hi;
        hi := 2 * hi;
      else
        while flo <= 0 and hi < 1e300 loop
          lo := hi;
          hi := 2 * hi;
          flo := residual(reference, Tr, Pr, hi);
        end while;
      end if;
    elseif liquid then
      lo := 1e-3;
      hi := 0.07;
      fhi := residual(reference, Tr, Pr, hi);
      while fhi < 0 and hi < 1e300 loop
        lo := hi;
        hi := hi * (if hi < 10 then 1.02 else 2);
        fhi := residual(reference, Tr, Pr, hi);
      end while;
    else
      hi := max(10, 2 * Tr / max(Pr, 1e-70));
      fhi := residual(reference, Tr, Pr, hi);
      while fhi <= 0 and hi < 1e7 loop
        hi := hi * 10;
        fhi := residual(reference, Tr, Pr, hi);
      end while;
      lo := hi;
      flo := fhi;
      while flo > 0 and lo > 1e-3 loop
        hi := lo;
        lo := lo / 1.02;
        flo := residual(reference, Tr, Pr, lo);
      end while;
    end if;
//Bisection to machine precision
    for k in 1:200 loop
      Vm := (lo + hi) / 2;
      if Vm <= lo or Vm >= hi then
        break;
      end if;
      fm := residual(reference, Tr, Pr, Vm);
      if fm < 0 then
        lo := Vm;
      else
        hi := Vm;
      end if;
    end for;
    Vr := (lo + hi) / 2;
  end reducedVolume;

  function fluid "z, ln(phi), (H - Hig)/(R Tc) and (S - Sig)/R of one fluid at Tr, Pr"
    extends Modelica.Icons.Function;
    input Boolean reference;
    input Real Tr, Pr;
    input Boolean liquid;
    output Real z, lnphi, h, s;
  protected
    Real b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma, B, C, D, E, Vr;
  algorithm
    (b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma) := constants(reference);
    Vr := reducedVolume(reference, Tr, Pr, liquid);
    z := Pr * Vr / Tr;
    B := b1 - b2 / Tr - b3 / Tr ^ 2 - b4 / Tr ^ 3;
    C := c1 - c2 / Tr + c3 / Tr ^ 3;
    D := d1 + d2 / Tr;
    E := c4 / (2 * Tr ^ 3 * gamma) * (beta + 1 - (beta + 1 + gamma / Vr ^ 2) * exp(-gamma / Vr ^ 2));
    lnphi := z - 1 - log(z) + B / Vr + C / (2 * Vr ^ 2) + D / (5 * Vr ^ 5) + E;
    h := Tr * (z - 1 - (b2 + 2 * b3 / Tr + 3 * b4 / Tr ^ 2) / (Tr * Vr) - (c2 - 3 * c3 / Tr ^ 2) / (2 * Tr * Vr ^ 2) + d2 / (5 * Tr * Vr ^ 5) + 3 * E);
    s := log(z) - (b1 + b3 / Tr ^ 2 + 2 * b4 / Tr ^ 3) / Vr - (c1 - 2 * c3 / Tr ^ 3) / (2 * Vr ^ 2) - d1 / (5 * Vr ^ 5) + 2 * E;
  end fluid;

  function corresponding "Corresponding-states interpolation between the two fluids"
    extends Modelica.Icons.Function;
    input Real Tr, Pr, w;
    input Boolean liquid;
    output Real z, lnphi, h "(H - Hig)/(R Tc)", s "(S - Sig)/R";
    output Real dlnphidw "d ln(phi)/dw at constant Tr, Pr";
  protected
    Real z0, l0, h0, s0, z1, l1, h1, s1;
  algorithm
    (z0, l0, h0, s0) := fluid(false, Tr, Pr, liquid);
    (z1, l1, h1, s1) := fluid(true, Tr, Pr, liquid);
    z := z0 + w / wh * (z1 - z0);
    lnphi := l0 + w / wh * (l1 - l0);
    h := h0 + w / wh * (h1 - h0);
    s := s0 + w / wh * (s1 - s0);
    dlnphidw := (l1 - l0) / wh;
  end corresponding;

  function fluidCp "(Cp - Cpig)/R of one fluid at Tr, Pr"
    extends Modelica.Icons.Function;
    input Boolean reference;
    input Real Tr, Pr;
    input Boolean liquid;
    output Real cp;
  protected
    Real b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma, B, C, D, E, g, Vr, cv, PT, PV;
  algorithm
    (b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, beta, gamma) := constants(reference);
    Vr := reducedVolume(reference, Tr, Pr, liquid);
    B := b1 - b2 / Tr - b3 / Tr ^ 2 - b4 / Tr ^ 3;
    C := c1 - c2 / Tr + c3 / Tr ^ 3;
    D := d1 + d2 / Tr;
    g := exp(-gamma / Vr ^ 2);
    E := c4 / (2 * Tr ^ 3 * gamma) * (beta + 1 - (beta + 1 + gamma / Vr ^ 2) * g);
    cv := 2 * (b3 + 3 * b4 / Tr) / (Tr ^ 2 * Vr) - 3 * c3 / (Tr ^ 3 * Vr ^ 2) - 6 * E;
//dPr/dTr at constant Vr and dPr/dVr at constant Tr
    PT := 1 / Vr * (1 + (b1 + b3 / Tr ^ 2 + 2 * b4 / Tr ^ 3) / Vr + (c1 - 2 * c3 / Tr ^ 3) / Vr ^ 2 + d1 / Vr ^ 5 - 2 * c4 / (Tr ^ 3 * Vr ^ 2) * (beta + gamma / Vr ^ 2) * g);
    PV := -Tr / Vr ^ 2 * (1 + 2 * B / Vr + 3 * C / Vr ^ 2 + 6 * D / Vr ^ 5 + c4 / (Tr ^ 3 * Vr ^ 2) * (3 * beta + (5 - 2 * (beta + gamma / Vr ^ 2)) * gamma / Vr ^ 2) * g);
    cp := cv - 1 - Tr * PT ^ 2 / PV;
  end fluidCp;

  function effective "Critical constants used in the LKP mixing rules: hydrogen gets the effective (quantum-corrected) constants of Gunn, Chueh and Prausnitz"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc] "m3/mol", w[Nc], MW[Nc] "g/mol";
    input Boolean H2[Nc] "true for hydrogen";
    input Real T;
    output Real Tce[Nc], Vce[Nc], we[Nc];
  algorithm
    for i in 1:Nc loop
      if H2[i] then
        Tce[i] := 43.6 / (1 + 21.8 / (MW[i] * T));
        Vce[i] := 51.5e-6 / (1 - 9.91 / (MW[i] * T));
        we[i] := 0;
      else
        Tce[i] := Tc[i];
        Vce[i] := Vc[i];
        we[i] := w[i];
      end if;
    end for;
  end effective;

  function pseudoCritical "Pseudo-critical constants of a mixture"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc] "m3/mol", w[Nc], kij[Nc, Nc], x[Nc];
    input Real eta "1/4 (Plocker) or 1 (Lee-Kesler)";
    output Real Tcm, Pcm, Vcm, wm;
    output Real v[Nc, Nc] "Pair critical volumes", t[Nc, Nc] "Pair critical temperatures";
  protected
    constant Real R = Modelica.Constants.R;
    Real W;
  algorithm
    for i in 1:Nc loop
      for j in 1:Nc loop
        v[i, j] := (Vc[i] ^ (1 / 3) + Vc[j] ^ (1 / 3)) ^ 3 / 8;
        t[i, j] := sqrt(Tc[i] * Tc[j]) * (if i == j then 1 else kij[i, j]);
      end for;
    end for;
    Vcm := 0;
    W := 0;
    for i in 1:Nc loop
      for j in 1:Nc loop
        Vcm := Vcm + x[i] * x[j] * v[i, j];
        W := W + x[i] * x[j] * v[i, j] ^ eta * t[i, j];
      end for;
    end for;
    Tcm := W / Vcm ^ eta;
    wm := sum(x .* w);
    Pcm := (0.2905 - 0.085 * wm) * R * Tcm / Vcm;
  end pseudoCritical;

  function lnPhiLKP "Lee-Kesler-Plocker log fugacity coefficients"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc] "m3/mol", w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
    input Real x[Nc], xfallback[Nc] "x of an absent phase is zero: the fallback keeps the (unused) result defined";
    input Real T, P;
    input Boolean liquid;
    output Real lnphi[Nc];
  protected
    constant Real eta = 0.25;
    Real xn[Nc], Tce[Nc], Vce[Nc], we[Nc], Tcm, Pcm, Vcm, wm, v[Nc, Nc], t[Nc, Nc];
    Real z, lnphim, h, s, dw, zcm, W, nV, nW, nT, nP;
  algorithm
    xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
    (Tce, Vce, we) := effective(Nc, Tc, Vc, w, MW, H2, T);
    (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(Nc, Tce, Vce, we, kij, xn, eta);
    (z, lnphim, h, s, dw) := corresponding(T / Tcm, max(P, 1e-60) / Pcm, wm, liquid);
    zcm := 0.2905 - 0.085 * wm;
    W := Tcm * Vcm ^ eta;
//ln phi_i = d(n ln phi_m)/dn_i through Tcm, Pcm and wm at fixed T, P:
//d ln phi_m/d Tcm = h/T, d ln phi_m/d Pcm = -(z - 1)/Pcm, d ln phi_m/d wm = dw
    for i in 1:Nc loop
      nV := 2 * sum(xn[l] * v[l, i] for l in 1:Nc) - 2 * Vcm;
      nW := 2 * sum(xn[l] * v[l, i] ^ eta * t[l, i] for l in 1:Nc) - 2 * W;
      nT := (nW - eta * Tcm * Vcm ^ (eta - 1) * nV) / Vcm ^ eta;
      nP := Pcm * (-0.085 * (we[i] - wm) / zcm + nT / Tcm - nV / Vcm);
      lnphi[i] := lnphim + h / T * nT - (z - 1) / Pcm * nP + dw * (we[i] - wm);
    end for;
  end lnPhiLKP;

  function departureLKP "Lee-Kesler-Plocker enthalpy and entropy departures from the ideal gas at T, P (zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc] "m3/mol", w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real H(unit = "kJ/kmol");
    output Real S(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R;
    Real Tce[Nc], Vce[Nc], we[Nc], Tcm, Pcm, Vcm, wm, v[Nc, Nc], t[Nc, Nc], z, lnphim, h, s, dw;
  algorithm
    if sum(x) > 1e-12 then
      (Tce, Vce, we) := effective(Nc, Tc, Vc, w, MW, H2, T);
      (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(Nc, Tce, Vce, we, kij, x / sum(x), 0.25);
      (z, lnphim, h, s, dw) := corresponding(T / Tcm, max(P, 1e-60) / Pcm, wm, liquid);
      H := R * Tcm * h;
      S := R * s;
    else
      H := 0;
      S := 0;
    end if;
  end departureLKP;

  function heatCapacityLKP "Lee-Kesler-Plocker heat capacity departure from the ideal gas at T, P: the temperature derivative of the enthalpy of departureLKP (zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc] "m3/mol", w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real Cp(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R;
    Real Tce[Nc], Vce[Nc], we[Nc], Tcm, Pcm, Vcm, wm, v[Nc, Nc], t[Nc, Nc], cp0, cp1, z, lnphim, h, s, dw, H[2], dT;
    Boolean mixH2;
  algorithm
    Cp := 0;
    if sum(x) > 1e-12 then
      (Tce, Vce, we) := effective(Nc, Tc, Vc, w, MW, H2, T);
      (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(Nc, Tce, Vce, we, kij, x / sum(x), 0.25);
      cp0 := fluidCp(false, T / Tcm, max(P, 1e-60) / Pcm, liquid);
      cp1 := fluidCp(true, T / Tcm, max(P, 1e-60) / Pcm, liquid);
      Cp := R * (cp0 + wm / wh * (cp1 - cp0));
      mixH2 := false;
      for i in 1:Nc loop
        mixH2 := mixH2 or H2[i] and x[i] > 0;
      end for;
      if mixH2 then
//The effective critical constants of hydrogen depend on T as well: their part of dH/dT, by a central difference
        dT := 1e-4 * T;
        for k in 1:2 loop
          (Tce, Vce, we) := effective(Nc, Tc, Vc, w, MW, H2, T + (2 * k - 3) * dT);
          (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(Nc, Tce, Vce, we, kij, x / sum(x), 0.25);
          (z, lnphim, h, s, dw) := corresponding(T / Tcm, max(P, 1e-60) / Pcm, wm, liquid);
          H[k] := R * Tcm * h;
        end for;
        Cp := Cp + (H[2] - H[1]) / (2 * dT);
      end if;
    end if;
  end heatCapacityLKP;

  function departureLK "Lee-Kesler (1975) enthalpy and entropy departures (used by PR/LK; zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real H(unit = "kJ/kmol");
    output Real S(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R;
    Real Vc[Nc], Tcm, Pcm, Vcm, wm, v[Nc, Nc], t[Nc, Nc], z, lnphim, h, s, dw;
  algorithm
    if sum(x) > 1e-12 then
      Vc := {(0.2905 - 0.085 * w[i]) * R * Tc[i] / Pc[i] for i in 1:Nc};
      (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(Nc, Tc, Vc, w, ones(Nc, Nc), x / sum(x), 1);
      (z, lnphim, h, s, dw) := corresponding(T / Tcm, max(P, 1e-60) / Pcm, wm, liquid);
      H := R * Tcm * h;
      S := R * s;
    else
      H := 0;
      S := 0;
    end if;
  end departureLK;

  function heatCapacityLK "Lee-Kesler (1975) heat capacity departure from the ideal gas at T, P: the temperature derivative of the enthalpy of departureLK (zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real Cp(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R;
    Real Vc[Nc], Tcm, Pcm, Vcm, wm, v[Nc, Nc], t[Nc, Nc], cp0, cp1;
  algorithm
    if sum(x) > 1e-12 then
      Vc := {(0.2905 - 0.085 * w[i]) * R * Tc[i] / Pc[i] for i in 1:Nc};
      (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(Nc, Tc, Vc, w, ones(Nc, Nc), x / sum(x), 1);
      cp0 := fluidCp(false, T / Tcm, max(P, 1e-60) / Pcm, liquid);
      cp1 := fluidCp(true, T / Tcm, max(P, 1e-60) / Pcm, liquid);
      Cp := R * (cp0 + wm / wh * (cp1 - cp0));
    else
      Cp := 0;
    end if;
  end heatCapacityLK;

  function pureSaturationLKP "Saturation pressure of a pure component at T with LKP"
    extends Modelica.Icons.Function;
    input Real Tc, Pc, Vc, w, MW;
    input Boolean H2;
    input Real T;
    output Real Psat(unit = "Pa") "Saturation pressure, 1e12 Pa if there is none";
    output Real K "Fugacity coefficient of the liquid / of the vapour at Psat";
    output Boolean converged "false: none, T is at or above the critical temperature";
  protected
    Real Tce[1], Vce[1], we[1], Tcm, Pcm, Vcm, wm, v[1, 1], t[1, 1], zL, zV, lL, lV, h, s, dw, dl, lo, hi, Pn;
  algorithm
    Psat := Pc * exp(5.373 * (1 + w) * (1 - Tc / T));
    K := 1;
    converged := false;
    (Tce, Vce, we) := effective(1, {Tc}, {Vc}, {w}, {MW}, {H2}, T);
    (Tcm, Pcm, Vcm, wm, v, t) := pseudoCritical(1, Tce, Vce, we, {{1}}, {1}, 0.25);
    if T < Tcm then
      lo := 0;
      hi := 0;
      for it in 1:200 loop
        (zL, lL, h, s, dw) := corresponding(T / Tcm, Psat / Pcm, wm, true);
        (zV, lV, h, s, dw) := corresponding(T / Tcm, Psat / Pcm, wm, false);
        if zV - zL < 1e-7 * abs(zV) then
//One phase only: a dense fluid is above the saturation pressure, a light one below it
          if zV * T / Psat < 0.3 * Tcm / Pcm then
            hi := Psat;
            Pn := if lo > 0 then sqrt(lo * hi) else 0.95 * Psat;
          else
            lo := Psat;
            Pn := if hi > 0 then sqrt(lo * hi) else 1.05 * Psat;
          end if;
        else
          dl := lL - lV;
          K := exp(dl);
          converged := abs(dl) < 1e-13 * max(1, abs(lL));
          if dl > 0 then
            lo := Psat;
          else
            hi := Psat;
          end if;
//Newton step in ln(P): d(ln phi)/d(ln P) = z - 1
          Pn := Psat * exp(max(-2, min(2, dl / (zV - zL))));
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
  end pureSaturationLKP;

  function saturationLKP "Bubble (or dew) pressure of z at T with LKP, by successive substitution from Wilson K-values, avoiding the trivial solution"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], Vc[Nc], w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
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
    if Nc == 1 then
//Pure component: K = 1 is the solution, not a sign of the trivial one
      (Psat, S, converged) := pureSaturationLKP(Tc[1], Pc[1], Vc[1], w[1], MW[1], H2[1], T);
      K := fill(S, Nc);
      return;
    end if;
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
        K := exp(lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, z, z, T, Psat, true) - lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, u, z, T, Psat, false));
      else
        K := exp(lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, u, z, T, Psat, true) - lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, z, z, T, Psat, false));
      end if;
      if max(abs(K .- 1)) < 1e-5 then
//Trivial solution: restart lower for a bubble point, higher for a dew point
        restarts := restarts + 1;
        if restarts > 60 then
          break;
        end if;
        Psat := if bubble then 0.8 * Psat else 1.25 * Psat;
        u := if bubble then z .* W / sum(z .* W) else z ./ W / sum(z ./ W);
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
        u := unew;
        Psat := Pn;
        if converged then
          break;
        end if;
      end if;
    end for;
  end saturationLKP;

  function stationaryPointLKP "Stationary point of the tangent plane distance of z at T, P, from a liquid-like or vapour-like start (Michelsen, 1982)"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc], w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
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
      ln := d - lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, exp(l), z, T, P, liquid);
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
  end stationaryPointLKP;

  function upperBoundaryLKP "Upper pressure limit of the two-phase region of z at T: bubble point below the mixture critical temperature, upper (retrograde) dew point above it"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], Vc[Nc], w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
    input Real z[Nc], T;
    output Real Psat(unit = "Pa") "Bubble pressure or upper dew pressure";
    output Real K[Nc] "K-values there";
    output Boolean found "false: no upper limit; Psat is then 1e12 Pa";
    output Boolean retrograde "true: Psat is an upper dew point (z is the vapour)";
  protected
    Real lz[Nc], P, Pd, Kd[Nc], lo, hi, flo, fhi, f, step, tol, d[Nc], dL[Nc], dV[Nc];
    Real UL[Nc], UV[Nc], UL1[Nc], UV1[Nc], sL, sV;
    Boolean dewok, nL, nV, haslo, hashi, inside;
    Integer side;
  algorithm
    retrograde := false;
    (Psat, K, found) := saturationLKP(Nc, Tc, Pc, Vc, w, MW, H2, kij, z, T, true);
    if not found then
      (Pd, Kd, dewok) := saturationLKP(Nc, Tc, Pc, Vc, w, MW, H2, kij, z, T, false);
      if dewok and Pd > 0 and Pd < 1e10 then
//No bubble point from successive substitution, but there is a (lower) dew point: follow the
//two-phase region up from it until the mixture is stable against both a liquid-like and a
//vapour-like trial phase, then close in on that limit.
        lz := log({max(z[i], 1e-250) for i in 1:Nc});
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
          dL := lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, z, z, T, P, true);
          dV := lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, z, z, T, P, false);
          d := lz + (if sum(z .* dL) < sum(z .* dV) then dL else dV);
          (sL, UL1, nL) := stationaryPointLKP(Nc, Tc, Vc, w, MW, H2, kij, z, T, P, d, UL, true, tol);
          (sV, UV1, nV) := stationaryPointLKP(Nc, Tc, Vc, w, MW, H2, kij, z, T, P, d, UV, false, tol);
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
  end upperBoundaryLKP;

  function flashKLKP "K-values of a two-phase PT flash with LKP by successive substitution, started from K interpolated between the dew and bubble points"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Vc[Nc], w[Nc], MW[Nc];
    input Boolean H2[Nc];
    input Real kij[Nc, Nc];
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
      if Pb > 1e11 then
//No upper limit of the two-phase region: from the dew point, with K inversely proportional to the pressure
        K := Kd * Pd / P;
      else
        f := log(P / Pd) / log(Pb / Pd);
        K := exp((1 - f) * log(Kd) + f * log(Kb));
      end if;
      for it in 1:2000 loop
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
        Knew := exp(lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, x / sum(x), z, T, P, true) - lnPhiLKP(Nc, Tc, Vc, w, MW, H2, kij, y / sum(y), z, T, P, false));
        if max(abs(Knew ./ K .- 1)) < 1e-14 then
          K := Knew;
          break;
        end if;
        K := Knew;
      end for;
    end if;
  end flashKLKP;
  annotation(
    Documentation(info = "<html><head></head><body><p>Lee-Kesler corresponding-states functions. Each of the two fluids (simple fluid and n-octane reference) follows a modified Benedict-Webb-Rubin equation in reduced variables,</p><p>z = P<sub>r</sub>V<sub>r</sub>/T<sub>r</sub> = 1 + B/V<sub>r</sub> + C/V<sub>r</sub><sup>2</sup> + D/V<sub>r</sub><sup>5</sup> + c<sub>4</sub>/(T<sub>r</sub><sup>3</sup>V<sub>r</sub><sup>2</sup>) (&beta; + &gamma;/V<sub>r</sub><sup>2</sup>) exp(-&gamma;/V<sub>r</sub><sup>2</sup>),</p><p>and a fluid of acentric factor &omega; interpolates: X = X<sup>(0)</sup> + (&omega;/0.3978)(X<sup>(r)</sup> - X<sup>(0)</sup>) for z, ln &phi;, (H - H<sup>ig</sup>)/RT<sub>c</sub> and (S - S<sup>ig</sup>)/R. The liquid uses the smallest and the vapour the largest root in V<sub>r</sub>.</p><p>Mixtures use pseudo-critical constants v<sub>ij</sub> = (V<sub>c,i</sub><sup>1/3</sup> + V<sub>c,j</sub><sup>1/3</sup>)<sup>3</sup>/8, t<sub>ij</sub> = k<sub>ij</sub>(T<sub>c,i</sub>T<sub>c,j</sub>)<sup>1/2</sup>, V<sub>cm</sub> = &Sigma;&Sigma;x<sub>i</sub>x<sub>j</sub>v<sub>ij</sub>, T<sub>cm</sub> = &Sigma;&Sigma;x<sub>i</sub>x<sub>j</sub>v<sub>ij</sub><sup>&eta;</sup>t<sub>ij</sub>/V<sub>cm</sub><sup>&eta;</sup>, &omega;<sub>m</sub> = &Sigma;x<sub>i</sub>&omega;<sub>i</sub>, P<sub>cm</sub> = (0.2905 - 0.085&omega;<sub>m</sub>)RT<sub>cm</sub>/V<sub>cm</sub>:</p><ul><li>Lee-Kesler-Pl&ouml;cker: &eta; = 1/4, k<sub>ij</sub> from BIPLKP, V<sub>c</sub> from the database, and for hydrogen the effective constants T<sub>c</sub> = 43.6/(1 + 21.8/(MT)) K, V<sub>c</sub> = 51.5/(1 - 9.91/(MT)) cm<sup>3</sup>/mol, &omega; = 0 (Gunn, Chueh and Prausnitz, 1966);</li><li>Lee-Kesler (departures of PR/LK): &eta; = 1, k<sub>ij</sub> = 1, V<sub>c,i</sub> = (0.2905 - 0.085&omega;<sub>i</sub>)RT<sub>c,i</sub>/P<sub>c,i</sub>.</li></ul><p>The component fugacity coefficients are the exact composition derivatives ln &phi;<sub>i</sub> = &part;(n ln &phi;<sub>m</sub>)/&part;n<sub>i</sub> through T<sub>cm</sub>, P<sub>cm</sub> and &omega;<sub>m</sub>, using &part;ln &phi;/&part;T<sub>cm</sub> = (H - H<sup>ig</sup>)/(RTT<sub>cm</sub>) and &part;ln &phi;/&part;P<sub>cm</sub> = -(z - 1)/P<sub>cm</sub> (the same expression as DWSIM).</p><p>References: B. I. Lee, M. G. Kesler, AIChE J. 21 (1975) 510-527; U. Pl&ouml;cker, H. Knapp, J. Prausnitz, Ind. Eng. Chem. Process Des. Dev. 17 (1978) 324-332; R. D. Gunn, P. L. Chueh, J. M. Prausnitz, AIChE J. 12 (1966) 937-941.</p></body></html>"));
end LeeKesler;
