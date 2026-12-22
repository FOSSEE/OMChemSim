within Simulator.Files.ThermodynamicPackages;

model PengRobinson "Peng-Robinson equation of state property package"
  //====================================================================
  //  K_i = phi_liq,i / phi_vap,i, both from the Peng-Robinson equation of state
  //  (van der Waals mixing rules, binary interaction parameters from BIPPR).
  //  The bubble- and dew-point quantities are computed with the same model, so
  //  the phase-region test of the stream agrees with its flash K-values.
  //  Enthalpy and entropy of both phases are ideal gas + Peng-Robinson departure;
  //  Hres_p and Sres_p carry the departure together with the terms that cancel the
  //  ideal-liquid part (heat of vaporisation, vapour pressure) of the stream's
  //  liquid component properties. Heat capacity is ideal (Cpres_p = 0).
  //====================================================================
  import Simulator.Files.ThermodynamicFunctions.*;
  parameter Integer Nc "Number of components";
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
  parameter Real kij_c[Nc, Nc] = Simulator.Files.ThermodynamicFunctions.BIPPR(Nc, C.CAS) "Binary interaction parameters";
  parameter Real Tc_c[Nc](each unit = "K") = C.Tc;
  parameter Real Pc_c[Nc](each unit = "Pa") = C.Pc;
  parameter Real w_c[Nc] = C.AF "Acentric factors";
  //====================================================================
  //Variables shared with the material stream
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1);
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure";
  Real Pdew(unit = "Pa", min = 0) "dew point pressure";
  Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3];
  Real gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  //Internal variables
  Real Pbublc(unit = "Pa") "Bubble pressure from the equation of state";
  Real Pdewc(unit = "Pa") "Dew pressure from the equation of state";
  Real Kbubl_c[Nc], Kdew_c[Nc] "K-values at the bubble and dew points";
  Boolean bublok, dewok "Saturation iterations converged (false: no bubble or dew point, e.g. above the cricondentherm)";
  Real HdepL(unit = "kJ/kmol"), HdepV(unit = "kJ/kmol") "Enthalpy departures from the ideal gas";
  Real SdepL(unit = "kJ/(kmol.K)"), SdepV(unit = "kJ/(kmol.K)") "Entropy departures from the ideal gas at T, P";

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

  function departure "Peng-Robinson enthalpy and entropy departures from the ideal gas at T, P (zero for an absent phase)"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], w[Nc], kij[Nc, Nc];
    input Real x[Nc], T, P;
    input Boolean liquid;
    output Real H(unit = "kJ/kmol");
    output Real S(unit = "kJ/(kmol.K)");
  protected
    constant Real R = Modelica.Constants.R, s2 = sqrt(2);
    Real am, dam, ax[Nc], bm, b[Nc], A, B, Z, L;
  algorithm
    if sum(x) > 1e-12 then
      (am, dam, ax, bm, b) := mixture(Nc, Tc, Pc, w, kij, x / sum(x), T);
      A := am * max(P, 1e-6) / (R * T) ^ 2;
      B := bm * max(P, 1e-6) / (R * T);
      Z := compressibility(A, B, liquid);
      L := log((Z + (1 + s2) * B) / (Z + (1 - s2) * B));
      H := R * T * (Z - 1) + (T * dam - am) / (2 * s2 * bm) * L;
      S := R * log(Z - B) + dam / (2 * s2 * bm) * L;
    else
      H := 0;
      S := 0;
    end if;
  end departure;

  function saturation "Bubble (or dew) pressure of z at T by successive substitution from Wilson K-values, avoiding the trivial solution"
    extends Modelica.Icons.Function;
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
        K := exp(lnPhi(Nc, Tc, Pc, w, kij, z, z, T, Psat, true) - lnPhi(Nc, Tc, Pc, w, kij, u, z, T, Psat, false));
      else
        K := exp(lnPhi(Nc, Tc, Pc, w, kij, u, z, T, Psat, true) - lnPhi(Nc, Tc, Pc, w, kij, z, z, T, Psat, false));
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
        Knew := exp(lnPhi(Nc, Tc, Pc, w, kij, x / sum(x), z, T, P, true) - lnPhi(Nc, Tc, Pc, w, kij, y / sum(y), z, T, P, false));
        if max(abs(Knew ./ K .- 1)) < 1e-14 then
          K := Knew;
          break;
        end if;
        K := Knew;
      end for;
    end if;
  end flashK;
equation
  for i in 1:Nc loop
    Pvap_c[i] = Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
    gma_c[i] = 1;
  end for;
//Flash at T and P: K-values from an internal flash of the feed, so the stream's Rachford-Rice
//equation sees K-values that depend on z, T and P only (at the solution these are
//phi_liq(x)/phi_vap(y) for the stream's own x and y)
  K_c = flashK(Nc, Tc_c, Pc_c, w_c, kij_c, x_pc[1, :], T, P, Pbubl, Kbubl_c, Pdew, Kdew_c);
//Bubble and dew points of the feed, solved inside a function so that the trivial solution
//(incipient phase = feed, both on the same root of the cubic) cannot be reached.
//The stream computes Pbubl = sum(gmabubl_c z Psat / philiqbubl_c) and
//Pdew = 1 / sum(z phivapdew_c / (gmadew_c Psat)); with the K-values at the saturation point
//these reproduce Pbublc and Pdewc.
  (Pbublc, Kbubl_c, bublok) = saturation(Nc, Tc_c, Pc_c, w_c, kij_c, x_pc[1, :], T, true);
  (Pdewc, Kdew_c, dewok) = saturation(Nc, Tc_c, Pc_c, w_c, kij_c, x_pc[1, :], T, false);
//Without a bubble point (temperature above the mixture critical point) the dew pressure bounds
//the liquid side; without either (above the cricondentherm) the fluid is treated as vapour.
  for i in 1:Nc loop
    gmabubl_c[i] = if bublok then Kbubl_c[i] * Pbublc / Pvap_c[i] elseif dewok then Pdewc / Pvap_c[i] else 1e12 / Pvap_c[i];
    philiqbubl_c[i] = 1;
    gmadew_c[i] = if dewok then Kdew_c[i] * Pdewc / Pvap_c[i] elseif bublok then Pbublc / Pvap_c[i] else 1e12 / Pvap_c[i];
    phivapdew_c[i] = 1;
  end for;
//Enthalpy and entropy: ideal gas + departure. The stream's liquid component properties are
//ideal gas - heat of vaporisation (enthalpy) and ideal gas at Psat - heat of vaporisation / T
//(entropy), so those terms are added back here.
  (HdepL, SdepL) = departure(Nc, Tc_c, Pc_c, w_c, kij_c, x_pc[2, :], T, P, true);
  (HdepV, SdepV) = departure(Nc, Tc_c, Pc_c, w_c, kij_c, x_pc[3, :], T, P, false);
  Hres_p[1] = 0;
  Sres_p[1] = 0;
  Hres_p[2] = HdepL + sum(x_pc[2, i] * HV(C[i].HOV, C[i].Tc, T) for i in 1:Nc);
  Sres_p[2] = SdepL + sum(x_pc[2, i] * (HV(C[i].HOV, C[i].Tc, T) / T + Modelica.Constants.R * log(Pvap_c[i] / P)) for i in 1:Nc);
  Hres_p[3] = HdepV;
  Sres_p[3] = SdepV;
  Cpres_p[:] = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body><p>Peng-Robinson equation of state with van der Waals mixing rules and binary interaction parameters from <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.BIPPR\">BIPPR</a>.</p><p>K<sub>i</sub> = &phi;<sub>i</sub><sup>L</sup> / &phi;<sub>i</sub><sup>V</sup>. The liquid uses the smallest real root of the cubic above B and the vapour the largest; where the cubic has a single real root both phases use it. Bubble and dew pressures are computed from the same equation of state, so the stream's phase region agrees with its flash.</p><p>Enthalpy and entropy of both phases are ideal gas plus the Peng-Robinson departure:</p><p>H<sup>R</sup> = RT(Z - 1) + (T da/dT - a)/(2&radic;2 b) ln[(Z + (1+&radic;2)B)/(Z + (1-&radic;2)B)]</p><p>S<sup>R</sup> = R ln(Z - B) + (da/dT)/(2&radic;2 b) ln[(Z + (1+&radic;2)B)/(Z + (1-&radic;2)B)]</p><p>The heat capacity is that of the ideal-gas and liquid correlations (no departure term).</p></body></html>"));
end PengRobinson;
