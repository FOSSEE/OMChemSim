within OMChemSim.Files.ThermodynamicFunctions;

function gammaNRTL "Activity coefficients from the NRTL equation"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input Real A[Nc, Nc] "Interaction parameters A_ij (cal/mol)";
  input Real alpha[Nc, Nc] "Non-randomness parameters";
  input Real x[Nc] "Liquid mole fractions";
  input Real xfallback[Nc] "Used when x is all zero (no liquid): keeps the unused result defined";
  input Real T(unit = "K");
  output Real gma[Nc];
protected
  constant Real R = 1.98721 "cal/(mol.K)";
  Real xn[Nc], tau[Nc, Nc], G[Nc, Nc], S[Nc], D[Nc];
algorithm
  xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
  for i in 1:Nc loop
    for j in 1:Nc loop
      tau[i, j] := A[i, j] / (R * T);
      G[i, j] := exp(-alpha[i, j] * tau[i, j]);
    end for;
  end for;
  for i in 1:Nc loop
    S[i] := sum(xn[j] * G[j, i] for j in 1:Nc);
    D[i] := sum(xn[j] * tau[j, i] * G[j, i] for j in 1:Nc) / S[i];
  end for;
  for i in 1:Nc loop
    gma[i] := exp(D[i] + sum(xn[j] * G[i, j] / S[j] * (tau[i, j] - D[j]) for j in 1:Nc));
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>NRTL (Renon and Prausnitz, 1968) activity coefficients:</p><p>ln &gamma;<sub>i</sub> = D<sub>i</sub> + &Sigma;<sub>j</sub> x<sub>j</sub>G<sub>ij</sub>/S<sub>j</sub> (&tau;<sub>ij</sub> - D<sub>j</sub>), with S<sub>i</sub> = &Sigma;<sub>j</sub> x<sub>j</sub>G<sub>ji</sub>, D<sub>i</sub> = &Sigma;<sub>j</sub> x<sub>j</sub>&tau;<sub>ji</sub>G<sub>ji</sub>/S<sub>i</sub>, &tau;<sub>ij</sub> = A<sub>ij</sub>/(RT) and G<sub>ij</sub> = exp(-&alpha;<sub>ij</sub>&tau;<sub>ij</sub>).</p></body></html>"));
end gammaNRTL;
