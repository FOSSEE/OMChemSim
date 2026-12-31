within Simulator.Files.ThermodynamicFunctions;

package GammaPhi "Dew point and flash with an activity coefficient model and an ideal vapour"
  extends Modelica.Icons.FunctionsPackage;
  type Model = enumeration(
      NRTL "a = A_ij, b = alpha_ij; r and q are not used",
      UNIQUAC "a = a_ij; r and q as given; b is not used",
      Wilson "a = A_ij, r = liquid molar volumes; b and q are not used",
      UNIFAC "groups as in gammaUNIFAC; a, b, r and q are not used") "Activity coefficient model and the meaning of its parameters";

  function gamma "Activity coefficients of the chosen model"
    extends Modelica.Icons.Function;
    input Model activity;
    input Integer Nc;
    input Real a[Nc, Nc], b[Nc, Nc], r[Nc], q[Nc] "Parameters, see Model";
    input Real x[Nc], xfallback[Nc], T;
    input Real groups[:, :] = zeros(0, 0) "Groups for UNIFAC, see gammaUNIFAC";
    output Real gma[Nc];
  algorithm
    if activity == Model.NRTL then
      gma := gammaNRTL(Nc, a, b, x, xfallback, T);
    elseif activity == Model.UNIQUAC then
      gma := gammaUNIQUAC(Nc, a, r, q, x, xfallback, T);
    elseif activity == Model.UNIFAC then
      gma := gammaUNIFAC(Nc, groups, x, xfallback, T);
    else
      gma := gammaWilson(Nc, a, r, x, xfallback, T);
    end if;
  end gamma;

  function dewPoint "Liquid in equilibrium with the vapour z at its dew point"
    extends Modelica.Icons.Function;
    input Model activity;
    input Integer Nc;
    input Real a[Nc, Nc], b[Nc, Nc], r[Nc], q[Nc] "Parameters, see Model";
    input Real z[Nc] "Vapour composition";
    input Real Psat[Nc](each unit = "Pa") "Vapour pressures at T";
    input Real T(unit = "K");
    input Real cpoy[Nc](each unit = "1/Pa") = zeros(Nc) "V / RT for the Poynting correction; zeros: no correction";
    input Real groups[:, :] = zeros(0, 0) "Groups for UNIFAC, see gammaUNIFAC";
    output Real gma[Nc] "Activity coefficients in the first drop of liquid";
    output Real x[Nc] "Composition of the first drop of liquid";
    output Real Pd(unit = "Pa") "Dew point pressure";
  protected
    Real x1[Nc], xn[Nc], g1[Nc], f[Nc], P1, P0, e, e0, damp;
  algorithm
//The dew point is the lowest pressure at which a liquid can exist: P = 1 / sum(z / (gamma Psat)), x = z P / (gamma Psat)
//(with the Poynting correction, Psat times its factor at P).
//With strongly non-ideal mixtures several liquids satisfy these equations. Substitution from the ideal liquid and from
//each pure component finds them; the one with the lowest pressure is the dew point.
    Pd := 1e300;
    gma := ones(Nc);
    x := z;
    for start in 0:Nc loop
      if (if start == 0 then true else z[max(start, 1)] > 0) then
        x1 := if start == 0 then z ./ Psat else {if i == start then 1 else 0 for i in 1:Nc};
        x1 := x1 / sum(x1);
        e0 := 1e300;
        damp := 1;
        f := Psat;
        P1 := 0;
        for it in 1:1000 loop
          P0 := P1;
          g1 := gamma(activity, Nc, a, b, r, q, x1, z, T, groups);
          xn := z ./ (g1 .* f);
          P1 := 1 / sum(xn);
          xn := xn * P1;
          f := Psat .* PoyntingCF(Nc, cpoy, Psat, P1);
          e := max(max(abs(xn - x1)), if max(cpoy) > 0 then abs(P0 / P1 - 1) else 0);
          if e < 1e-14 then
            break;
          end if;
//Smaller steps if the error grows (strong attraction between the components)
          if e > e0 then
            damp := max(0.1, 0.5 * damp);
          end if;
          e0 := e;
          x1 := (1 - damp) * x1 + damp * xn;
        end for;
        if P1 < Pd * (1 - 1e-12) then
          Pd := P1;
          gma := g1;
          x := xn;
        end if;
      end if;
    end for;
  end dewPoint;

  function bubblePressure "Bubble point pressure of the liquid z with the Poynting correction"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real z[Nc] "Liquid composition";
    input Real gma[Nc] "Activity coefficients of z";
    input Real Psat[Nc](each unit = "Pa") "Vapour pressures at T";
    input Real cpoy[Nc](each unit = "1/Pa") "V / RT";
    output Real Pb(unit = "Pa");
  protected
    Real P0;
  algorithm
//P = sum(z gamma Psat exp(V (P - Psat) / RT)): V P / RT is small, so substitution converges quickly
    Pb := sum(z .* gma .* Psat);
    for it in 1:200 loop
      P0 := Pb;
      Pb := sum(z .* gma .* Psat .* PoyntingCF(Nc, cpoy, Psat, P0));
      if abs(Pb / P0 - 1) < 1e-14 then
        break;
      end if;
    end for;
  end bubblePressure;

  function dewPressure "Dew point pressure with the Poynting correction, for given activity coefficients of the liquid"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real z[Nc] "Vapour composition";
    input Real gma[Nc] "Activity coefficients in the first drop of liquid";
    input Real Psat[Nc](each unit = "Pa") "Vapour pressures at T";
    input Real cpoy[Nc](each unit = "1/Pa") "V / RT";
    output Real Pd(unit = "Pa");
  protected
    Real P0;
  algorithm
    Pd := 1 / sum(z ./ (gma .* Psat));
    for it in 1:200 loop
      P0 := Pd;
      Pd := 1 / sum(z ./ (gma .* Psat .* PoyntingCF(Nc, cpoy, Psat, P0)));
      if abs(Pd / P0 - 1) < 1e-14 then
        break;
      end if;
    end for;
  end dewPressure;

  function flash "K-values of a PT flash by successive substitution"
    extends Modelica.Icons.Function;
    input Model activity;
    input Integer Nc;
    input Real a[Nc, Nc], b[Nc, Nc], r[Nc], q[Nc] "Parameters, see Model";
    input Real z[Nc];
    input Real Psat[Nc](each unit = "Pa") "Vapour pressures at T (times the Poynting factors at P, if used)";
    input Real T(unit = "K"), P(unit = "Pa");
    input Real Pb(unit = "Pa"), gb[Nc] "Bubble point pressure and activity coefficients there";
    input Real Pd(unit = "Pa"), gd[Nc] "Dew point pressure and activity coefficients there";
    input Real groups[:, :] = zeros(0, 0) "Groups for UNIFAC, see gammaUNIFAC";
    output Real K[Nc] "Outside the two-phase region: of the liquid, or of the first drop of liquid";
  protected
    Real f, G, Gmin, v, x[Nc], y[Nc], g[Nc], K1[Nc], Kn[Nc], e, e0, damp;
  algorithm
    if P >= Pb then
      K := gb .* Psat / P;
    elseif P <= Pd then
      K := gd .* Psat / P;
    else
//Several solutions can exist for strongly non-ideal mixtures: start from between the bubble and dew points and from
//each of them, and take the solution with the lowest Gibbs energy
      Gmin := 1e300;
      K := gb .* Psat / P;
      f := log(P / Pd) / log(Pb / Pd);
      for start in 1:3 loop
        K1 := (if start == 1 then exp(f * log(gb) + (1 - f) * log(gd)) elseif start == 2 then gb else gd) .* Psat / P;
        e0 := 1e300;
        damp := 1;
        for it in 1:2000 loop
          v := RachfordRice(Nc, z, K1);
          x := z ./ (1 .+ v * (K1 .- 1));
          g := gamma(activity, Nc, a, b, r, q, x, z, T, groups);
          Kn := g .* Psat / P;
          e := max(abs(Kn ./ K1 .- 1));
          if e < 1e-14 then
            break;
          end if;
          if e > e0 then
            damp := max(0.1, 0.5 * damp);
          end if;
          e0 := e;
          K1 := exp((1 - damp) * log(K1) + damp * log(Kn));
        end for;
        if v > 0 and v < 1 then
          y := K1 .* x;
          G := 0;
          for i in 1:Nc loop
            if z[i] > 0 then
              G := G + v * y[i] * log(y[i] * P) + (1 - v) * x[i] * log(x[i] * g[i] * Psat[i]);
            end if;
          end for;
          if G < Gmin - 1e-10 then
            Gmin := G;
            K := K1;
          end if;
        end if;
      end for;
    end if;
  end flash;
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by the packages <a href=\"modelica://Simulator.Files.ThermodynamicPackages.NRTL\">NRTL</a>, <a href=\"modelica://Simulator.Files.ThermodynamicPackages.UNIQUAC\">UNIQUAC</a>, <a href=\"modelica://Simulator.Files.ThermodynamicPackages.UNIFAC\">UNIFAC</a> and <a href=\"modelica://Simulator.Files.ThermodynamicPackages.Wilson\">Wilson</a>. The dew point and the flash are solved inside functions, so they need no start values from the stream.</p></body></html>"));
end GammaPhi;
