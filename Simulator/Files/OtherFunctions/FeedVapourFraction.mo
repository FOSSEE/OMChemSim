within Simulator.Files.OtherFunctions;

function FeedVapourFraction "Deviation of a stream from the specified vapour fraction, also outside the two-phase region"
  extends Modelica.Icons.Function;
  input Real v "Specified vapour mole fraction, 0 to 1";
  input Boolean Tgiven "true: temperature given, pressure unknown; false: pressure given, temperature unknown";
  input Real z[:] "Composition";
  input Real Tc[size(z, 1)](each unit = "K") "Critical temperatures";
  input Real K[size(z, 1)] "K-values";
  input Real T(unit = "K") "Temperature";
  input Real P(unit = "Pa") "Pressure";
  input Real Pbubl(unit = "Pa") "Bubble point pressure, or upper dew pressure (retrograde)";
  input Real Pdew(unit = "Pa") "Dew point pressure";
  input Boolean retrograde "true: Pbubl is an upper dew pressure";
  output Real f "0 when the stream has the specified vapour fraction, > 0 with more vapour";
protected
  Real b, d;
algorithm
  b := log(max(Pbubl, 1e-60) / max(P, 1e-60)); // > 0 below the bubble point pressure
  d := log(max(Pdew, 1e-60) / max(P, 1e-60)); // > 0 below the dew point pressure
  if Pbubl > 1e11 and not Tgiven then
//Above the highest temperature with two phases: more vapour than any specification. The slope leads the solver back
    f := 2 - v + 30 * log(max(T, 1) / sum(z .* Tc));
  elseif v <= 0 or v < 1 and abs(b - d) < 1e-6 then
//Bubble point (xvap = 0 would hold for every state below it). Also for a pure component (or an azeotrope), which boils
//at one temperature whatever its vapour fraction
    f := if retrograde and not Tgiven then 0.1 + abs(b) else b;
  elseif v >= 1 then
//Dew point: the lower or, between the critical temperature and the highest temperature with two phases, the upper one.
//Lower by a factor 1 - 2e-7: a stream takes P within 1e-7 of the bubble point as liquid, also for a pure component
    f := (if retrograde and not Tgiven then max(d, -b) else d) - 2e-7;
  elseif d >= 0 then
    f := 1 + d - v;
  elseif b <= 0 then
    f := if retrograde then 1 - b - v else b - v;
  else
//From the K-values, not from the xvap of the stream, which would bring its switching between the phase regions into
//the solution of the temperature or pressure
    f := Simulator.Files.ThermodynamicFunctions.RachfordRice(size(z, 1), z, K) - v;
  end if;
//Not inlined: OpenModelica would solve the logarithm for a pressure, and the solver would then work on rounding errors in Pa
  annotation(
    Inline = false,
    Documentation(info = "<html><head></head><body><p>Used by a <a href=\"modelica://Simulator.Streams.MaterialStream\">MaterialStream</a> with <code>IsFeed = true</code> and a given vapour fraction. Between the bubble and dew points it is the difference in vapour fraction; beyond them, where the vapour fraction is constant, it continues with the logarithm of the pressure ratio, so that the solver knows which way to go.</p></body></html>"));
end FeedVapourFraction;
