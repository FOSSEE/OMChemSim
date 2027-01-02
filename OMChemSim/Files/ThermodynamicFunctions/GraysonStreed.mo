within OMChemSim.Files.ThermodynamicFunctions;

package GraysonStreed "Grayson-Streed (Chao-Seader) functions: fugacities, bubble and dew points, flash"
  extends Modelica.Icons.FunctionsPackage;
  constant Real Pmax(unit = "Pa") = 1e8 "The searches end here (1000 bar), far above the range of the correlation";

  function liquidFugacity "Grayson-Streed pure-liquid fugacity coefficient"
    extends Modelica.Icons.Function;
    input Real T, P, Tc, Pc, w;
    input Integer kind "0 general, 1 hydrogen, 2 methane";
    output Real nu "Fugacity coefficient";
    output Real f(unit = "Pa") "Pure-liquid fugacity nu*P, computed without the 1/P singularity";
  protected
    Real Tr = T / Tc, Pr = max(P, 1e-60) / Pc;
    Real A[10], log10nu0, log10nu1;
  algorithm
    if kind == 1 then
      A := {1.50709, 2.74283, -0.0211, 0.00011, 0, 0.008585, 0, 0, 0, 0};
    elseif kind == 2 then
      A := {1.36822, -1.54831, 0, 0.02889, -0.01076, 0.10486, -0.02529, 0, 0, 0};
    else
      A := {2.05135, -2.10889, 0, -0.19396, 0.02282, 0.08852, 0, -0.00872, -0.00353, 0.00203};
    end if;
    log10nu0 := A[1] + A[2] / Tr + A[3] * Tr + A[4] * Tr ^ 2 + A[5] * Tr ^ 3 + (A[6] + A[7] * Tr + A[8] * Tr ^ 2) * Pr + (A[9] + A[10] * Tr) * Pr ^ 2 - log10(Pr);
    log10nu1 := -4.23893 + 8.65808 * Tr - 1.2206 / Tr - 3.15224 * Tr ^ 3 - 0.025 * (Pr - 0.6);
    nu := 10 ^ (log10nu0 + w * log10nu1);
    // f = nu * P: the -log10(Pr) term cancels, so f stays finite as P -> 0
    f := Pc * 10 ^ (log10nu0 + log10(Pr) + w * log10nu1);
  end liquidFugacity;

  function activity "Regular-solution activity coefficients"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real V[Nc] "cm3/mol", SP[Nc] "(J/m3)^0.5", x[Nc], xfallback[Nc], T;
    output Real gma[Nc];
  protected
    Real xn[Nc], SPmix;
  algorithm
    // An absent phase has x = 0: use the fallback composition so that the
    // (unused) coefficients stay well defined.
    xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
    SPmix := sum(xn .* V .* SP) / sum(xn .* V);
    for i in 1:Nc loop
      gma[i] := exp(V[i] * (SP[i] - SPmix) ^ 2 / (8.31447e6 * T));
    end for;
  end activity;

  function vapourFugacity "Redlich-Kwong vapour fugacity coefficients"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], y[Nc], yfallback[Nc], T, P;
    output Real phi[Nc];
    output Boolean dense "true: below the critical temperature of the equation for y, and denser than its critical point: there is no vapour root, and this is a liquid";
  protected
    constant Real R = 8.314;
    Real yn[Nc], a[Nc], b[Nc], am, bm, A, B, Z;
  algorithm
    yn := if sum(y) > 1e-12 then y / sum(y) else yfallback / sum(yfallback);
    for i in 1:Nc loop
      a[i] := 0.42748 * R ^ 2 * Tc[i] ^ 2.5 / (Pc[i] * T ^ 0.5);
      b[i] := 0.08664 * R * Tc[i] / Pc[i];
    end for;
    am := sum(yn .* sqrt(a)) ^ 2;
    bm := sum(yn .* b);
    A := am * max(P, 1e-60) / (R * T) ^ 2;
    B := bm * max(P, 1e-60) / (R * T);
//Largest root of Z^3 - Z^2 + (A - B - B^2) Z - A B = 0, the same cubic as Soave-Redlich-Kwong
    Z := CubicEOS.compressibility(CubicEOS.Kind.SRK, A, B, false);
    dense := A / B > 0.42748 / 0.08664 and Z < 3.847 * B;
    for i in 1:Nc loop
      phi[i] := exp(b[i] / bm * (Z - 1) - log(Z - B) + A / B * (b[i] / bm - 2 * sqrt(a[i] / am)) * log(1 + B / Z));
    end for;
  end vapourFugacity;

  function incipientVapour "ln(sum(K z)) of a liquid z with the vapour in equilibrium with it at T, P: > 0 below the bubble point pressure"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], W[Nc], SP[Nc], V[Nc];
    input Integer Kind[Nc];
    input Real z[Nc], T, P, y0[Nc] "Start composition of the vapour";
    output Real lnS;
    output Real K[Nc];
    output Real y[Nc] "Vapour composition";
    output Boolean dense "true: no vapour root";
  protected
    Real f[Nc], phi[Nc], S, yn[Nc], e;
  algorithm
    f := activity(Nc, V, SP, z, z, T);
    for i in 1:Nc loop
      f[i] := f[i] * liquidFugacity(T, P, Tc[i], Pc[i], W[i], Kind[i]);
    end for;
    y := y0;
    for it in 1:300 loop
      (phi, dense) := vapourFugacity(Nc, Tc, Pc, y, z, T, P);
      K := f ./ phi;
      S := sum(K .* z);
      yn := K .* z / S;
      e := max(abs(yn - y));
      y := if it > 50 then 0.5 * (y + yn) else yn; // damped if it does not settle
      if e < 1e-14 then
        break;
      end if;
    end for;
    lnS := log(S);
  end incipientVapour;

  function incipientLiquid "ln(sum(z/K)) of a vapour z with the liquid in equilibrium with it at T, P: > 0 where liquid condenses"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], W[Nc], SP[Nc], V[Nc];
    input Integer Kind[Nc];
    input Real z[Nc], T, P, x0[Nc] "Start composition of the liquid";
    output Real lnS;
    output Real K[Nc];
    output Real x[Nc] "Liquid composition";
    output Boolean dense "true: no vapour root";
  protected
    Real r[Nc], S, xn[Nc], e;
  algorithm
    (r, dense) := vapourFugacity(Nc, Tc, Pc, z, z, T, P);
    for i in 1:Nc loop
      r[i] := 1 / r[i] * liquidFugacity(T, P, Tc[i], Pc[i], W[i], Kind[i]);
    end for;
    x := x0;
    for it in 1:300 loop
      K := r .* activity(Nc, V, SP, x, z, T);
      S := sum(z ./ K);
      xn := z ./ K / S;
      e := max(abs(xn - x));
      x := if it > 50 then 0.5 * (x + xn) else xn; // damped if it does not settle
      if e < 1e-14 then
        break;
      end if;
    end for;
    lnS := log(S);
  end incipientLiquid;

  function closeIn "Pressure between Pa and Pb where the incipient phase of z appears or disappears"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], W[Nc], SP[Nc], V[Nc];
    input Integer Kind[Nc];
    input Real z[Nc], T;
    input Boolean bubble "true: incipient vapour, false: incipient liquid";
    input Real Pa, fa, Pb, fb "Bracket and ln(S) there, of opposite signs";
    input Real u0[Nc] "Start composition of the incipient phase";
    output Real P(unit = "Pa");
    output Real K[Nc];
  protected
    Real a, b, ga, gb, c, f, u[Nc], un[Nc];
    Integer side;
  algorithm
    a := log(Pa);
    b := log(Pb);
    ga := fa;
    gb := fb;
    u := u0;
    side := 0;
    for it in 1:200 loop
//Regula falsi (Illinois) in ln(P), with a bisection now and then
      c := if mod(it, 8) == 0 then (a + b) / 2 else (a * gb - b * ga) / (gb - ga);
      P := exp(c);
      if bubble then
        (f, K, un) := incipientVapour(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, u);
      else
        (f, K, un) := incipientLiquid(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, u);
      end if;
      u := un;
      if abs(f) < 1e-14 or abs(b - a) < 1e-14 then
        break;
      end if;
      if (f > 0) == (ga > 0) then
        a := c;
        ga := f;
        if side == 1 then
          gb := gb / 2;
        end if;
        side := 1;
      else
        b := c;
        gb := f;
        if side == (-1) then
          ga := ga / 2;
        end if;
        side := -1;
      end if;
    end for;
  end closeIn;

  function supercritical "true: T is above the critical temperature of the Redlich-Kwong equation for the composition y"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], y[Nc], T;
    output Boolean above;
  algorithm
//Critical point of the equation: a/(b R T^1.5) = 0.42748/0.08664
    above := sum(y .* sqrt(Tc .^ 2.5 ./ Pc)) ^ 2 / sum(y .* Tc ./ Pc) < T ^ 1.5;
  end supercritical;

  function anyLiquid "false: T is above the critical temperature of every component present, so that there is only a gas"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], z[Nc], T;
    output Boolean any;
  algorithm
    any := false;
    for i in 1:Nc loop
      any := any or z[i] > 0 and T < Tc[i];
    end for;
  end anyLiquid;

  function dewPoint "Dew point pressure of z at T: the lowest pressure at which liquid condenses"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], W[Nc], SP[Nc], V[Nc];
    input Integer Kind[Nc];
    input Real z[Nc], T;
    output Real Pd(unit = "Pa") "1e12 Pa if there is none";
    output Real K[Nc];
    output Boolean found;
  protected
    Real nu, f[Nc], x[Nc], xn[Nc], K0[Nc], g, g0, P, P0, P1;
    Boolean dense;
  algorithm
//Start from the dew point with an ideal vapour and gamma = 1, and go up in small steps. The liquid model has no
//trivial solution, so that the first change of sign is the dew point
    for i in 1:Nc loop
      (nu, f[i]) := liquidFugacity(T, 1, Tc[i], Pc[i], W[i], Kind[i]);
    end for;
    P := 1 / sum(z ./ f);
    x := z ./ f * P;
    Pd := 1e12;
    K := fill(1, Nc);
    found := false;
    if not anyLiquid(Nc, Tc, z, T) then
      return;
    end if;
    (g, K, xn, dense) := incipientLiquid(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, x);
    x := xn;
    while (g > 0 or dense) and P > 1e-200 loop
      P := 0.5 * P;
      (g, K, xn, dense) := incipientLiquid(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, x);
      x := xn;
    end while;
    P0 := P;
    g0 := g;
    P1 := 0;
    for it in 1:2000 loop
//Up in steps of 5 %. If the vapour root of the equation of state ends within a step, halve the interval towards this end
      P := if P1 > 0 then (P0 + P1) / 2 else 1.05 * P0;
      (g, K, xn, dense) := incipientLiquid(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, x);
      if dense then
        P1 := P;
      elseif g >= 0 then
        (Pd, K) := closeIn(Nc, Tc, Pc, W, SP, V, Kind, z, T, false, P0, g0, P, g, xn);
        found := true;
        break;
      else
        P0 := P;
        g0 := g;
        x := xn;
        K0 := K;
      end if;
      if P1 > 0 and P1 / P0 - 1 < 1e-13 then
//Close to the critical temperature the models of the liquid and the vapour may not meet before the vapour root ends:
//its end is then the dew point (K-values scaled to sum(z/K) = 1)
        Pd := P0;
        K := K0 * exp(g0);
        found := true;
        break;
      end if;
      if P > Pmax then
        break;
      end if;
    end for;
    if not found then
      K := fill(1, Nc);
    end if;
  end dewPoint;

  function upperBoundary "Upper pressure limit of the two-phase region of z at T: bubble point, or upper dew point above the critical temperature of the mixture"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], W[Nc], SP[Nc], V[Nc];
    input Integer Kind[Nc];
    input Real z[Nc], T;
    output Real Pb(unit = "Pa") "Bubble point pressure or upper dew pressure, 1e12 Pa if there is none";
    output Real K[Nc] "K-values there";
    output Boolean found;
    output Boolean retrograde "true: Pb is an upper dew point (z is the vapour)";
  protected
    Real nu, f[Nc], y[Nc], yn[Nc], x[Nc], xn[Nc], K0[Nc], Kd[Nc], g, g0, P, P0, P1, Pd;
    Boolean dewok, dense, ended;
  algorithm
    f := activity(Nc, V, SP, z, z, T);
    for i in 1:Nc loop
      (nu, P) := liquidFugacity(T, 1, Tc[i], Pc[i], W[i], Kind[i]);
      f[i] := f[i] * P;
    end for;
    P := sum(z .* f);
    y := z .* f / P;
    Pb := 1e12;
    K := fill(1, Nc);
    found := false;
    retrograde := false;
    ended := false;
    if not anyLiquid(Nc, Tc, z, T) then
      return;
    end if;
    (g, K, yn, dense) := incipientVapour(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, y);
    y := yn;
    while (g < 0 or dense) and P > 1e-200 loop
      P := 0.5 * P;
      (g, K, yn, dense) := incipientVapour(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, y);
      y := yn;
    end while;
    P0 := P;
    g0 := g;
    P1 := 0;
    for it in 1:2000 loop
//Up in steps of 5 %. If the vapour root of the equation of state ends within a step, halve the interval towards this end
      P := if P1 > 0 then (P0 + P1) / 2 else 1.05 * P0;
      (g, K, yn, dense) := incipientVapour(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, y);
      if dense then
        P1 := P;
      elseif g <= 0 then
        (Pb, K) := closeIn(Nc, Tc, Pc, W, SP, V, Kind, z, T, true, P0, g0, P, g, yn);
        found := true;
        break;
      else
        P0 := P;
        g0 := g;
        y := yn;
        K0 := K;
      end if;
      if P1 > 0 and P1 / P0 - 1 < 1e-13 then
//Close to the critical temperature the models of the liquid and the vapour may not meet before the vapour root ends:
//its end is then the bubble point (K-values scaled to sum(K z) = 1)
        Pb := P0;
        K := K0 / exp(g0);
        found := true;
        ended := true;
        break;
      end if;
      if P > Pmax then
        break;
      end if;
    end for;
//Above the critical temperature of the equation of state for z, the region can end at an upper dew point first:
//liquid must condense from the mixture up to the pressure found above
    if not ended and supercritical(Nc, Tc, Pc, z, T) then
      (Pd, Kd, dewok) := dewPoint(Nc, Tc, Pc, W, SP, V, Kind, z, T);
      P1 := if found then Pb else Pmax;
      if not dewok then
//No liquid at any pressure: the fluid is taken as vapour
        Pb := 1e12;
        found := false;
      elseif Pd < P1 then
        x := z ./ Kd;
        P := Pd;
        g := 0;
        while P < P1 loop
          P0 := P;
          g0 := g;
          P := min(1.03 * P0, P1);
          (g, Kd, xn) := incipientLiquid(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, x);
          x := xn;
          if g < -1e-9 then
            if g0 > 0 then
              (Pb, K) := closeIn(Nc, Tc, Pc, W, SP, V, Kind, z, T, false, P0, g0, P, g, x);
            else
              Pb := P0;
              K := Kd;
            end if;
            found := true;
            retrograde := true;
            break;
          end if;
        end while;
      end if;
    end if;
    if not found then
      K := fill(1, Nc);
    end if;
  end upperBoundary;

  function flash "K-values of a two-phase PT flash by successive substitution"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], W[Nc], SP[Nc], V[Nc];
    input Integer Kind[Nc];
    input Real z[Nc], T, P;
    input Real Pb, Kb[Nc] "Upper pressure limit of the two-phase region and K-values there";
    input Real Pd, Kd[Nc] "Dew pressure and K-values there";
    output Real K[Nc];
  protected
    Real nu[Nc], beta, x[Nc], y[Nc], Knew[Nc], e;
  algorithm
    if P >= Pb then
      K := Kb;
    elseif P <= Pd * (1 + 1e-7) then // same tolerance as the stream: a dew-point vapour is one phase whatever the last-digit rounding
      K := Kd;
    else
      for i in 1:Nc loop
        nu[i] := liquidFugacity(T, P, Tc[i], Pc[i], W[i], Kind[i]);
      end for;
      K := nu; // start: ideal vapour and gamma = 1
      for start in 1:2 loop
        for it in 1:2000 loop
          beta := RachfordRice(Nc, z, K);
          x := z ./ (1 .+ beta * (K .- 1));
          y := K .* x;
          Knew := nu .* activity(Nc, V, SP, x, z, T) ./ vapourFugacity(Nc, Tc, Pc, y, z, T, P);
          e := max(abs(Knew ./ K .- 1));
          K := Knew;
          if e < 1e-14 then
            break;
          end if;
        end for;
        if beta > 0 and beta < 1 then
          break;
        end if;
//One phase only, although P is within the two-phase region: close to its upper limit. Start once more from the
//first bubble of vapour
        (e, K) := incipientVapour(Nc, Tc, Pc, W, SP, V, Kind, z, T, P, z .* nu / sum(z .* nu));
      end for;
    end if;
  end flash;
  annotation(
    Documentation(info = "<html><head></head><body><p>Functions of the <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.GraysonStreed\">GraysonStreed</a> package:</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th>Function</th><th>Use</th></tr><tr><td>liquidFugacity</td><td>Fugacity coefficient of a pure liquid (Chao-Seader form with the Grayson-Streed coefficients; special ones for hydrogen and methane)</td></tr><tr><td>activity</td><td>Activity coefficients from the regular solution theory</td></tr><tr><td>vapourFugacity</td><td>Fugacity coefficients of the vapour from the Redlich-Kwong equation of state</td></tr><tr><td>dewPoint, upperBoundary</td><td>Limits of the two-phase region at a given temperature</td></tr><tr><td>flash</td><td>K-values at a given temperature and pressure</td></tr></table><p>K<sub>i</sub> = &nu;<sub>i</sub> &gamma;<sub>i</sub> / &phi;<sub>i</sub>. The other functions are parts of the searches for the bubble and dew points.</p></body></html>"));
end GraysonStreed;
