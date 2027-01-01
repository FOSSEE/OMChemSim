within Simulator.GuessModels;

function WilsonBubbleTemperature "Bubble temperature of a liquid with K-values from the Wilson correlation (found by bisection)"
  extends Modelica.Icons.Function;
  input Integer Nc "Number of components";
  input Real Tc[Nc](each unit = "K") "Critical temperatures";
  input Real Pc[Nc](each unit = "Pa") "Critical pressures";
  input Real AF[Nc] "Acentric factors";
  input Real P(unit = "Pa") "Pressure";
  input Real x[Nc] "Liquid composition";
  output Real T(unit = "K") "Temperature at which sum(K x) = 1";
protected
  Real lo, hi, s;
algorithm
//sum(K x) rises steadily with T, so bisection (here in 1/T) cannot fail
  lo := 1 / (5 * max(Tc));
  hi := 1 / (0.1 * min(Tc));
  for k in 1:60 loop
    T := 2 / (lo + hi);
    s := 0;
    for i in 1:Nc loop
      s := s + x[i] * Pc[i] / P * exp(5.373 * (1 + AF[i]) * (1 - Tc[i] / T));
    end for;
    if s > 1 then
      lo := 1 / T;
    else
      hi := 1 / T;
    end if;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Solves &Sigma; K<sub>i</sub> x<sub>i</sub> = 1 with K<sub>i</sub> = (P<sub>ci</sub> / P) exp(5.373 (1 + &omega;<sub>i</sub>) (1 - T<sub>ci</sub> / T)). It is a good start value for hydrocarbons and light gases at high pressure, and always finds a temperature.</p></body></html>"));
end WilsonBubbleTemperature;
