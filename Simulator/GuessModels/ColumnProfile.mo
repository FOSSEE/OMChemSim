within Simulator.GuessModels;

function ColumnProfile "Approximate temperature, flows and compositions of every stage of a distillation column, used only as start values"
  extends Modelica.Icons.Function;
  input Integer Nt "Number of stages, 1 = condenser, Nt = reboiler";
  input Integer Nc "Number of components";
  input Integer Ni "Number of feeds";
  input Integer InT_s[Ni] "Feed stages";
  input Real Tc[Nc](each unit = "K") "Critical temperatures";
  input Real Pc[Nc](each unit = "Pa") "Critical pressures";
  input Real AF[Nc] "Acentric factors";
  input Real P(unit = "Pa") "Pressure";
  input Real F(unit = "mol/s") "Total feed flow";
  input Real z[Nc] "Feed composition";
  input Real RR "Reflux ratio";
  input Real DF "Distillate flow / feed flow";
  input Boolean Partial "true: partial condenser (vapour distillate)";
  input Integer Nout = 0 "Number of side draws";
  input Integer OutT_s[Nout] = fill(2, Nout) "Stages of the side draws";
  input Integer Draw_t[Nt] = fill(0, Nt) "Side draw of each stage: 0 none, 1 liquid, 2 vapour";
  input Real SF[Nout] = fill(0, Nout) "Side draw flows / feed flow";
  output Real R[Nt, 3 + 2 * Nc] "Per stage: T, liquid flow, vapour flow, liquid composition, vapour composition";
protected
  Real T[Nt], Told, L[Nt], V[Nt + 1], K[Nt, Nc], x[Nt, Nc], f[Nt], zn[Nc], D, Bt, U[Nt], W[Nt], S, dT, xe[Nc];
  Real a, b, c, g[Nt], h[Nt], den;
  Integer it;
algorithm
  zn := {max(z[i], 0) for i in 1:Nc} / sum({max(z[i], 0) for i in 1:Nc});
  D := max(0.01, min(0.99, DF)) * F;
//Side draws: liquid U and vapour W. Together with the distillate they leave at least 2 % of the feed for the bottoms
  U := zeros(Nt);
  W := zeros(Nt);
  S := 0;
  for i in 1:Nout loop
    S := S + max(SF[i], 0) * F;
  end for;
  S := if S > 0 then min(1, max(0.98 * F - D, 0) / S) else 0;
  for i in 1:Nout loop
    if Draw_t[OutT_s[i]] == 2 then
      W[OutT_s[i]] := S * max(SF[i], 0) * F;
    else
      U[OutT_s[i]] := S * max(SF[i], 0) * F;
    end if;
  end for;
  Bt := F - D - sum(U) - sum(W);
  f := zeros(Nt);
  for i in 1:Ni loop
    f[InT_s[i]] := f[InT_s[i]] + F / Ni;
  end for;
//Constant molar flows, feeds taken as saturated liquid
  V := fill(D * (max(RR, 0) + 1), Nt + 1);
  V[1] := if Partial then D else 0;
  for j in 3:Nt loop
    V[j] := V[j - 1] + W[j - 1];
  end for;
  V[Nt + 1] := 0;
  L[1] := max(RR, 0) * D + f[1];
  for j in 2:Nt loop
    L[j] := max(L[j - 1] + f[j] - U[j], 0.01 * F);
  end for;
  L[Nt] := Bt;
//Linear temperature profile between the bubble points of a rough split
  Told := WilsonBubbleTemperature(Nc, Tc, Pc, AF, P, zn);
  for i in 1:Nc loop
    K[1, i] := Pc[i] / P * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / Told));
  end for;
  for i in 1:Nc loop
    xe[i] := zn[i] * K[1, i] ^ 2 / (1 + K[1, i] ^ 2);
  end for;
  T[1] := WilsonBubbleTemperature(Nc, Tc, Pc, AF, P, xe / sum(xe));
  T[Nt] := WilsonBubbleTemperature(Nc, Tc, Pc, AF, P, (zn - xe) / sum(zn - xe));
  for j in 2:Nt - 1 loop
    T[j] := T[1] + (T[Nt] - T[1]) * (j - 1) / (Nt - 1);
  end for;
  it := 0;
  dT := 1e3;
  while it < 100 and dT > 0.05 loop
    it := it + 1;
    for j in 1:Nt loop
      for i in 1:Nc loop
        K[j, i] := Pc[i] / P * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / T[j]));
      end for;
    end for;
//Component balances, tridiagonal: a x[j-1] - b x[j] + c x[j+1] = -f z
    for i in 1:Nc loop
      for j in 1:Nt loop
        a := if j > 1 then L[j - 1] else 0;
        b := if j == 1 then L[1] + (if Partial then D * K[1, i] else D) else L[j] + U[j] + (V[j] + W[j]) * K[j, i];
        c := if j < Nt then V[j + 1] * K[j + 1, i] else 0;
        den := b - (if j > 1 then a * h[j - 1] else 0);
        h[j] := c / den;
        g[j] := (f[j] * zn[i] + (if j > 1 then a * g[j - 1] else 0)) / den;
      end for;
      x[Nt, i] := g[Nt];
      for j in Nt - 1:(-1):1 loop
        x[j, i] := g[j] + h[j] * x[j + 1, i];
      end for;
    end for;
    dT := 0;
    for j in 1:Nt loop
      x[j, :] := x[j, :] / sum(x[j, :]);
      Told := T[j];
      T[j] := WilsonBubbleTemperature(Nc, Tc, Pc, AF, P, x[j, :]);
      dT := max(dT, abs(T[j] - Told));
    end for;
  end while;
  for j in 1:Nt loop
    R[j, 1] := T[j];
    R[j, 2] := L[j];
    R[j, 3] := V[j];
    for i in 1:Nc loop
      K[j, i] := Pc[i] / P * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / T[j]));
      R[j, 3 + i] := x[j, i];
      R[j, 3 + Nc + i] := K[j, i] * x[j, i];
    end for;
    if j == 1 and not Partial then
      R[j, 4 + Nc:3 + 2 * Nc] := x[j, :];
    end if;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Bubble-point method (Wang and Henke) with simplified data: constant molar flows, feeds as saturated liquid, side draws with guessed flows, and K-values from the Wilson correlation, K = Pc/P exp(5.373 (1 + &omega;)(1 - Tc/T)). It gives the start values of a <a href=\"modelica://Simulator.UnitOperations.DistillationColumn.DistCol\">distillation column</a>, not its result: the column's own equations then use its thermodynamic package and energy balances.</p><p>Each step solves the component balances of all stages for the current temperatures (one tridiagonal system per component) and then sets every temperature to the bubble temperature of the new liquid. It starts from a linear temperature profile and stops when no temperature changes by more than 0.05 K, or after 100 steps.</p><p>Rows of the result: stage 1 is the condenser, stage Nt the reboiler. Columns: temperature, liquid flow, vapour flow, Nc liquid mole fractions, Nc vapour mole fractions.</p></body></html>"));
end ColumnProfile;
