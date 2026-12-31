within Simulator.Files.ThermodynamicFunctions;

function gammaUNIFAC "Activity coefficients from the UNIFAC group contribution method"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input Real groups[:, :] "One column for each group. Rows: number of these groups in each component (Nc rows), volume R, surface area Q, interaction parameters a_mn (K)";
  input Real x[Nc] "Liquid mole fractions";
  input Real xfallback[Nc] "Used when x is all zero (no liquid): keeps the unused result defined";
  input Real T(unit = "K");
  output Real gma[Nc];
protected
  function lnGroups "ln Gamma of every group"
    extends Modelica.Icons.Function;
    input Integer Ng;
    input Real nu[Ng] "Amount of each group";
    input Real Q[Ng] "Surface areas";
    input Real psi[Ng, Ng];
    output Real lnG[Ng];
  protected
    Real theta[Ng], S[Ng];
  algorithm
    theta := nu .* Q / sum(nu .* Q);
    S := {sum(theta[k] * psi[k, m] for k in 1:Ng) for m in 1:Ng};
    lnG := {Q[m] * (1 - log(S[m]) - sum(theta[k] * psi[m, k] / S[k] for k in 1:Ng)) for m in 1:Ng};
  end lnGroups;

  constant Real z = 10 "Coordination number";
  Integer Ng = size(groups, 2) "Number of groups";
  Real R[size(groups, 2)], Q[size(groups, 2)], psi[size(groups, 2), size(groups, 2)];
  Real xn[Nc], r[Nc], q[Nc], rm, qm, V, F, res[Nc];
  Real nu[size(groups, 2)], lnG[size(groups, 2)], lnGi[size(groups, 2)];
algorithm
  R := {groups[Nc + 1, m] for m in 1:Ng};
  Q := {groups[Nc + 2, m] for m in 1:Ng};
  psi := {{exp(-groups[Nc + 2 + m, n] / T) for n in 1:Ng} for m in 1:Ng};
  for i in 1:Nc loop
    r[i] := sum(groups[i, m] * R[m] for m in 1:Ng);
    q[i] := sum(groups[i, m] * Q[m] for m in 1:Ng);
    assert(r[i] > 0 and q[i] > 0, "UNIFAC: component number " + String(i) + " of this stream or unit has no groups. Enter them in nu_cg, and the volumes and surface areas of the groups in R_g and Q_g.");
  end for;
  xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
  rm := sum(xn .* r);
  qm := sum(xn .* q);
//Residual part: groups in the mixture, then in each pure component
  nu := {sum(xn[i] * groups[i, m] for i in 1:Nc) for m in 1:Ng};
  lnG := lnGroups(Ng, nu, Q, psi);
  for i in 1:Nc loop
    lnGi := lnGroups(Ng, {groups[i, m] for m in 1:Ng}, Q, psi);
    res[i] := sum(groups[i, m] * (lnG[m] - lnGi[m]) for m in 1:Ng);
  end for;
//Combinatorial part with V = r_i / rm and F = V / (q_i / qm), as in gammaUNIQUAC
  for i in 1:Nc loop
    V := r[i] / rm;
    F := V * qm / q[i];
    gma[i] := exp(1 - V + log(V) - z / 2 * q[i] * (1 - F + log(F)) + res[i]);
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Original UNIFAC method (Fredenslund, Jones and Prausnitz, 1975), ln &gamma;<sub>i</sub> = ln &gamma;<sub>i</sub><sup>C</sup> + ln &gamma;<sub>i</sub><sup>R</sup>. The combinatorial part is that of UNIQUAC with r<sub>i</sub> = &Sigma; &nu;<sub>i,m</sub> R<sub>m</sub> and q<sub>i</sub> = &Sigma; &nu;<sub>i,m</sub> Q<sub>m</sub>. The residual part is</p><p>ln &gamma;<sub>i</sub><sup>R</sup> = &Sigma;<sub>m</sub> &nu;<sub>i,m</sub> (ln &Gamma;<sub>m</sub> - ln &Gamma;<sub>m</sub><sup>(i)</sup>), ln &Gamma;<sub>m</sub> = Q<sub>m</sub> [1 - ln &Sigma;<sub>k</sub> &theta;<sub>k</sub> &psi;<sub>km</sub> - &Sigma;<sub>k</sub> &theta;<sub>k</sub> &psi;<sub>mk</sub> / &Sigma;<sub>n</sub> &theta;<sub>n</sub> &psi;<sub>nk</sub>], &psi;<sub>mn</sub> = exp(-a<sub>mn</sub>/T).</p></body></html>"));
end gammaUNIFAC;
