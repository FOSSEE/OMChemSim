within Simulator.GuessModels;

function FeedTemperature "Approximate temperature of a feed of given pressure and vapour fraction, used only as a start value"
  extends Modelica.Icons.Function;
  input Real Tc[:](each unit = "K") "Critical temperatures";
  input Real Pc[size(Tc, 1)](each unit = "Pa") "Critical pressures";
  input Real AF[size(Tc, 1)] "Acentric factors";
  input Real z[size(Tc, 1)] "Mole fractions";
  input Real P(unit = "Pa") "Pressure";
  input Real v "Vapour mole fraction, 0 to 1";
  output Real T(unit = "K") "Temperature";
protected
  Real lo, hi, f, K;
algorithm
  assert(v >= 0 and v <= 1, "Feed stream: the vapour mole fraction xvap_feed is " + String(v) + "; it must be between 0 and 1.");
  assert(P > 0, "Feed stream: the pressure P_feed (Pa) must be greater than 0.");
//Here, because the start values are calculated first: the message appears before the solver starts to search
  assert(P < sum(z .* Pc), "Feed stream: the pressure P_feed is above the average critical pressure of the components. If no temperature with the given vapour fraction exists, the calculation can take minutes and then fails.", AssertionLevel.warning);
//Rachford-Rice equation with K-values from the Wilson correlation; it rises steadily with the temperature
  lo := 1;
  hi := 5000;
  for k in 1:60 loop
    T := (lo + hi) / 2;
    f := 0;
    for i in 1:size(Tc, 1) loop
      K := min(Pc[i] / P * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / T)), 1e15);
      f := f + z[i] * (K - 1) / max(1 + v * (K - 1), 1e-30);
    end for;
    if f > 0 then
      hi := T;
    else
      lo := T;
    end if;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a <a href=\"modelica://Simulator.Streams.MaterialStream\">MaterialStream</a> with <code>IsFeed = true</code> and <code>FlashSpec = PVF</code>. Bisection of the Rachford-Rice equation with Wilson K-values.</p></body></html>"));
end FeedTemperature;
