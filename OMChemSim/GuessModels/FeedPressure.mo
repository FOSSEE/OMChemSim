within OMChemSim.GuessModels;

function FeedPressure "Approximate pressure of a feed of given temperature and vapour fraction, used only as a start value"
  extends Modelica.Icons.Function;
  input Real Tc[:](each unit = "K") "Critical temperatures";
  input Real Pc[size(Tc, 1)](each unit = "Pa") "Critical pressures";
  input Real AF[size(Tc, 1)] "Acentric factors";
  input Real z[size(Tc, 1)] "Mole fractions";
  input Real T(unit = "K") "Temperature";
  input Real v "Vapour mole fraction, 0 to 1";
  output Real P(unit = "Pa") "Pressure";
protected
  Real lo, hi, f, K, W[size(Tc, 1)];
algorithm
  assert(v >= 0 and v <= 1, "Feed stream: the vapour mole fraction xvap_feed is " + String(v) + "; it must be between 0 and 1.");
  assert(T > 0, "Feed stream: the temperature T_feed (K) must be greater than 0.");
  W := {Pc[i] * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / T)) for i in 1:size(Tc, 1)};
//Rachford-Rice equation with K-values from the Wilson correlation; it falls steadily with the pressure
  lo := log(1e-6);
  hi := log(1e10);
  for k in 1:60 loop
    P := exp((lo + hi) / 2);
    f := 0;
    for i in 1:size(Tc, 1) loop
      K := min(W[i] / P, 1e15);
      f := f + z[i] * (K - 1) / max(1 + v * (K - 1), 1e-30);
    end for;
    if f > 0 then
      lo := log(P);
    else
      hi := log(P);
    end if;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a <a href=\"modelica://OMChemSim.Streams.MaterialStream\">MaterialStream</a> with <code>IsFeed = true</code> and <code>FlashSpec = TVF</code>. Bisection of the Rachford-Rice equation with Wilson K-values.</p></body></html>"));
end FeedPressure;
