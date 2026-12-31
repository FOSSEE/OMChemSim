within Simulator.GuessModels;

function AbsorberProfile "Approximate flows and compositions of every tray of an absorption column, from which its initialisation starts"
  extends Modelica.Icons.Function;
  input Integer Nt "Number of trays, 1 = top";
  input Integer Nc "Number of components";
  input Real Tc[Nc](each unit = "K") "Critical temperatures";
  input Real Pc[Nc](each unit = "Pa") "Critical pressures";
  input Real AF[Nc] "Acentric factors";
  input Real P(unit = "Pa") "Pressure";
  input Real Ttop(unit = "K") "Temperature of the solvent (top inlet)";
  input Real Tbot(unit = "K") "Temperature of the gas (bottom inlet)";
  input Real Ftop(unit = "mol/s") "Flow of the solvent (top inlet)";
  input Real Fbot(unit = "mol/s") "Flow of the gas (bottom inlet)";
  input Real xtop[Nc] "Composition of the solvent (top inlet)";
  input Real ybot[Nc] "Composition of the gas (bottom inlet)";
  input Real xvaptop = 0 "Vapour fraction of the top inlet";
  input Real xvapbot = 1 "Vapour fraction of the bottom inlet";
  output Real R[Nt, 3 + 2 * Nc] "Per tray: T, liquid flow, vapour flow, liquid composition, vapour composition";
protected
  Real K[Nt, Nc], T[Nt], F, l0[Nc], v0[Nc], L[Nt], V[Nt], l[Nt, Nc], S[Nt], g[Nt], h[Nt], den, Ln, Vn, change;
  Integer it;
algorithm
  assert(xvaptop < 1 - 1e-9 or xvapbot > 1e-9, "Absorption column: the top inlet is a gas and the bottom inlet a liquid. Connect the solvent to In_Top and the gas to In_Bot.");
  l0 := {max(Ftop * xtop[i], 0) for i in 1:Nc};
  v0 := {max(Fbot * ybot[i], 0) for i in 1:Nc};
  F := max(sum(l0) + sum(v0), 1e-10);
  T := {max(Ttop + (Tbot - Ttop) * (j - 0.5) / Nt, 1) for j in 1:Nt};
  K := {{Pc[i] / max(P, 1) * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / T[j])) for i in 1:Nc} for j in 1:Nt};
  L := fill(max(sum(l0), 1e-3 * F), Nt);
  V := fill(max(sum(v0), 1e-3 * F), Nt);
  it := 0;
  change := 1;
  while it < 50 and change > 1e-4 loop
    it := it + 1;
//Component balances for the present flows, tridiagonal in the liquid flows: l[j-1] + v[j+1] = l[j] + v[j], v[j] = S[j] l[j]
    for i in 1:Nc loop
      S := {K[j, i] * V[j] / L[j] for j in 1:Nt};
      for j in 1:Nt loop
        den := 1 + S[j] - (if j > 1 then h[j - 1] else 0);
        h[j] := if j < Nt then S[j + 1] / den else 0;
        g[j] := ((if j > 1 then g[j - 1] else l0[i]) + (if j == Nt then v0[i] else 0)) / den;
      end for;
      l[Nt, i] := g[Nt];
      for j in Nt - 1:(-1):1 loop
        l[j, i] := g[j] + h[j] * l[j + 1, i];
      end for;
    end for;
//New flows: the sums of the component flows
    change := 0;
    for j in 1:Nt loop
      Ln := max(sum({l[j, i] for i in 1:Nc}), 1e-3 * F);
      Vn := max(sum({K[j, i] * V[j] / L[j] * l[j, i] for i in 1:Nc}), 1e-3 * F);
      change := max(change, max(abs(Ln - L[j]), abs(Vn - V[j])) / F);
      L[j] := (L[j] + Ln) / 2;
      V[j] := (V[j] + Vn) / 2;
    end for;
  end while;
  for j in 1:Nt loop
    R[j, 1] := T[j];
    R[j, 2] := L[j];
    R[j, 3] := V[j];
    for i in 1:Nc loop
      R[j, 3 + i] := l[j, i] / max(sum({l[j, k] for k in 1:Nc}), 1e-10 * F);
      R[j, 3 + Nc + i] := K[j, i] * l[j, i] / max(sum({K[j, k] * l[j, k] for k in 1:Nc}), 1e-10 * F);
    end for;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Sum-rates method, the usual one for absorbers, with simplified data: tray temperatures on a straight line between those of the two feeds, and K-values from the Wilson correlation. The initialisation of an <a href=\"modelica://Simulator.UnitOperations.AbsorptionColumn.AbsCol\">absorption column</a> starts from it.</p><p>Each step solves the component balances of all trays for the current flows (one tridiagonal system per component) and then moves the flows halfway to the sums of the component flows. It stops when no flow changes by more than 0.01 % of the feeds, or after 50 steps.</p></body></html>"));
end AbsorberProfile;
