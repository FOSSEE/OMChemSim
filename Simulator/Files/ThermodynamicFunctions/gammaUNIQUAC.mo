within Simulator.Files.ThermodynamicFunctions;

function gammaUNIQUAC "Activity coefficients from the UNIQUAC equation"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input Real a[Nc, Nc] "Interaction parameters a_ij (cal/mol)";
  input Real r[Nc] "Volume parameters";
  input Real q[Nc] "Surface area parameters";
  input Real x[Nc] "Liquid mole fractions";
  input Real xfallback[Nc] "Used when x is all zero (no liquid): keeps the unused result defined";
  input Real T(unit = "K");
  output Real gma[Nc];
protected
  constant Real z = 10 "Coordination number";
  Real xn[Nc], tau[Nc, Nc], theta[Nc], S[Nc], rm, qm, V, F;
algorithm
  for i in 1:Nc loop
    assert(r[i] > 0 and q[i] > 0, "UNIQUAC: the database has no R and Q parameters for component number " + String(i) + " of this stream or unit.");
  end for;
  xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
  rm := sum(xn .* r);
  qm := sum(xn .* q);
  tau := TowUNIQUAC(Nc, a, T);
  theta := xn .* q / qm;
  for i in 1:Nc loop
    S[i] := sum(theta[j] * tau[j, i] for j in 1:Nc);
  end for;
  for i in 1:Nc loop
//Combinatorial part with V = r_i / rm and F = V / (q_i / qm), then the residual part
    V := r[i] / rm;
    F := V * qm / q[i];
    gma[i] := exp(1 - V + log(V) - z / 2 * q[i] * (1 - F + log(F)) + q[i] * (1 - log(S[i]) - sum(theta[j] * tau[i, j] / S[j] for j in 1:Nc)));
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>UNIQUAC (Abrams and Prausnitz, 1975) activity coefficients, ln &gamma;<sub>i</sub> = ln &gamma;<sub>i</sub><sup>C</sup> + ln &gamma;<sub>i</sub><sup>R</sup>:</p><p>ln &gamma;<sub>i</sub><sup>C</sup> = 1 - V<sub>i</sub> + ln V<sub>i</sub> - 5 q<sub>i</sub> (1 - V<sub>i</sub>/F<sub>i</sub> + ln(V<sub>i</sub>/F<sub>i</sub>)), with V<sub>i</sub> = r<sub>i</sub>/&Sigma;<sub>j</sub>x<sub>j</sub>r<sub>j</sub> and F<sub>i</sub> = q<sub>i</sub>/&Sigma;<sub>j</sub>x<sub>j</sub>q<sub>j</sub></p><p>ln &gamma;<sub>i</sub><sup>R</sup> = q<sub>i</sub> (1 - ln S<sub>i</sub> - &Sigma;<sub>j</sub> &theta;<sub>j</sub>&tau;<sub>ij</sub>/S<sub>j</sub>), with S<sub>i</sub> = &Sigma;<sub>j</sub> &theta;<sub>j</sub>&tau;<sub>ji</sub>, &theta;<sub>i</sub> = x<sub>i</sub>q<sub>i</sub>/&Sigma;<sub>j</sub>x<sub>j</sub>q<sub>j</sub> and &tau;<sub>ij</sub> = exp(-a<sub>ij</sub>/(RT))</p></body></html>"));
end gammaUNIQUAC;
