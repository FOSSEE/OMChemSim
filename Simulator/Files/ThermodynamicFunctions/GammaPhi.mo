within Simulator.Files.ThermodynamicFunctions;

package GammaPhi "Dew point and flash with an activity coefficient model and an ideal vapour"
  extends Modelica.Icons.FunctionsPackage;
  type Model = enumeration(
      NRTL "a = A_ij, b = alpha_ij; r and q are not used",
      UNIQUAC "a = a_ij; r and q as given; b is not used") "Activity coefficient model and the meaning of its parameters";

  function gamma "Activity coefficients of the chosen model"
    extends Modelica.Icons.Function;
    input Model activity;
    input Integer Nc;
    input Real a[Nc, Nc], b[Nc, Nc], r[Nc], q[Nc] "Parameters, see Model";
    input Real x[Nc], xfallback[Nc], T;
    output Real gma[Nc];
  algorithm
    if activity == Model.NRTL then
      gma := gammaNRTL(Nc, a, b, x, xfallback, T);
    else
      gma := gammaUNIQUAC(Nc, a, r, q, x, xfallback, T);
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
    output Real gma[Nc] "Activity coefficients in the first drop of liquid";
    output Real x[Nc] "Composition of the first drop of liquid";
    output Real Pd(unit = "Pa") "Dew point pressure";
  protected
    Real x1[Nc], xn[Nc], g1[Nc], P1, e, e0, damp;
  algorithm
//The dew point is the lowest pressure at which a liquid can exist: P = 1 / sum(z / (gamma Psat)), x = z P / (gamma Psat).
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
        for it in 1:1000 loop
          g1 := gamma(activity, Nc, a, b, r, q, x1, z, T);
          xn := z ./ (g1 .* Psat);
          P1 := 1 / sum(xn);
          xn := xn * P1;
          e := max(abs(xn - x1));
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

  function flash "K-values of a PT flash by successive substitution"
    extends Modelica.Icons.Function;
    input Model activity;
    input Integer Nc;
    input Real a[Nc, Nc], b[Nc, Nc], r[Nc], q[Nc] "Parameters, see Model";
    input Real z[Nc];
    input Real Psat[Nc](each unit = "Pa") "Vapour pressures at T";
    input Real T(unit = "K"), P(unit = "Pa");
    input Real Pb(unit = "Pa"), gb[Nc] "Bubble point pressure and activity coefficients there";
    input Real Pd(unit = "Pa"), gd[Nc] "Dew point pressure and activity coefficients there";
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
          g := gamma(activity, Nc, a, b, r, q, x, z, T);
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
    Documentation(info = "<html><head></head><body><p>Used by the packages <a href=\"modelica://Simulator.Files.ThermodynamicPackages.NRTL\">NRTL</a> and <a href=\"modelica://Simulator.Files.ThermodynamicPackages.UNIQUAC\">UNIQUAC</a>. The dew point and the flash are solved inside functions, so they need no start values from the stream.</p></body></html>"));
end GammaPhi;
