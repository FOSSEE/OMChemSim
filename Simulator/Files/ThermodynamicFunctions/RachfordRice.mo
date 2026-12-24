within Simulator.Files.ThermodynamicFunctions;

function RachfordRice "Vapour fraction from feed composition and K-values: the unique root of the Rachford-Rice equation between its asymptotes"
  extends Modelica.Icons.Function;
  input Integer Nc "Number of components";
  input Real z[Nc] "Feed mole fractions";
  input Real K[Nc] "K-values";
  output Real beta "Vapour fraction";
protected
  Real lo, hi, g, Kmin, Kmax;
algorithm
//g(beta) = sum(z (K - 1)/(1 + beta (K - 1))) decreases between the asymptotes 1/(1 - Kmax) and 1/(1 - Kmin),
//so bisection finds its root without the spurious solutions of an equation-based form (beta -> infinity).
  Kmin := Modelica.Constants.inf;
  Kmax := -Modelica.Constants.inf;
  for i in 1:Nc loop
    if z[i] > 0 then
      Kmin := min(Kmin, K[i]);
      Kmax := max(Kmax, K[i]);
    end if;
  end for;
  if Kmax <= 1 then
    beta := 0; // no component more volatile: all liquid
  elseif Kmin >= 1 then
    beta := 1; // all vapour
  else
    lo := 1 / (1 - Kmax);
    hi := 1 / (1 - Kmin);
    beta := (lo + hi) / 2;
    for it in 1:200 loop
      beta := (lo + hi) / 2;
      if beta <= lo or beta >= hi then
        break;
      end if;
      g := 0;
      for i in 1:Nc loop
        //Only components present, as for Kmin and Kmax: an absent one's asymptote may lie in (lo, hi)
        if z[i] > 0 then
          g := g + z[i] * (K[i] - 1) / (1 + beta * (K[i] - 1));
        end if;
      end for;
      if g > 0 then
        lo := beta;
      else
        hi := beta;
      end if;
    end for;
  end if;
  annotation(
    Documentation(info = "<html><head></head><body>Solves &Sigma; z<sub>i</sub>(K<sub>i</sub> - 1)/(1 + &beta;(K<sub>i</sub> - 1)) = 0 by bisection between the asymptotes 1/(1 - K<sub>max</sub>) and 1/(1 - K<sub>min</sub>), where the function is monotonic and has a single root. A result outside [0, 1] means the K-values say the feed is single-phase.</body></html>"));
end RachfordRice;
