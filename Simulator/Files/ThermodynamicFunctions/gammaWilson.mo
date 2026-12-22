within Simulator.Files.ThermodynamicFunctions;

function gammaWilson "Activity coefficients from the Wilson equation"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input Real A[Nc, Nc] "Interaction parameters A_ij (cal/mol)";
  input Real V[Nc](each unit = "m3/mol") "Liquid molar volumes";
  input Real x[Nc] "Liquid mole fractions";
  input Real xfallback[Nc] "Used when x is all zero (no liquid): keeps the unused result defined";
  input Real T(unit = "K");
  output Real gma[Nc];
protected
  constant Real R = 1.98721 "cal/(mol.K)";
  Real xn[Nc], L[Nc, Nc], S[Nc];
algorithm
  xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
  for i in 1:Nc loop
    for j in 1:Nc loop
      L[i, j] := V[j] / V[i] * exp(-A[i, j] / (R * T));
    end for;
  end for;
  for i in 1:Nc loop
    S[i] := sum(xn[j] * L[i, j] for j in 1:Nc);
  end for;
  for i in 1:Nc loop
    gma[i] := exp(1 - log(S[i]) - sum(xn[k] * L[k, i] / S[k] for k in 1:Nc));
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Wilson (1964) activity coefficients:</p><p>ln &gamma;<sub>i</sub> = 1 - ln(&Sigma;<sub>j</sub> x<sub>j</sub>&Lambda;<sub>ij</sub>) - &Sigma;<sub>k</sub> x<sub>k</sub>&Lambda;<sub>ki</sub> / &Sigma;<sub>j</sub> x<sub>j</sub>&Lambda;<sub>kj</sub>,&nbsp;&nbsp;&Lambda;<sub>ij</sub> = (V<sub>j</sub>/V<sub>i</sub>) exp(-A<sub>ij</sub>/RT)</p><p>with A<sub>ij</sub> in cal/mol (<a href=\"modelica://Simulator.Files.ThermodynamicFunctions.BIPWilson\">BIPWilson</a>), R = 1.98721 cal/(mol K) and V from <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.WilsonVolume\">WilsonVolume</a>.</p></body></html>"));
end gammaWilson;
