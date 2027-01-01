within Simulator.Files.OtherFunctions;

function OrificeCoefficient "Discharge coefficient of an orifice plate (Reader-Harris/Gallagher equation, ISO 5167-2)"
  extends Modelica.Icons.Function;
  input Real Re(unit = "1") "Reynolds number in the pipe";
  input Real beta(unit = "1") "Diameter ratio: orifice / pipe";
  input Real D(unit = "m") "Inside diameter of the pipe";
  input Simulator.Types.OrificeTaps Taps "Position of the pressure taps";
  output Real Cd(unit = "1") "Discharge coefficient";
protected
  Real L1 "Distance of the upstream tap from the plate / pipe diameter";
  Real L2 "Distance of the downstream tap from the plate / pipe diameter";
  Real R "1e6 / Re; Re is limited, for iterations with a flow near zero or negative";
  Real A, M2;
algorithm
  L1 := if Taps == Simulator.Types.OrificeTaps.Flange then 0.0254 / D elseif Taps == Simulator.Types.OrificeTaps.Radius then 1 else 0;
  L2 := if Taps == Simulator.Types.OrificeTaps.Flange then 0.0254 / D elseif Taps == Simulator.Types.OrificeTaps.Radius then 0.47 else 0;
  R := 1e6 / max(abs(Re), 1);
  A := (0.019 * beta * R) ^ 0.8;
  M2 := 2 * L2 / (1 - beta);
  Cd := 0.5961 + 0.0261 * beta ^ 2 - 0.216 * beta ^ 8 + 0.000521 * (beta * R) ^ 0.7 + (0.0188 + 0.0063 * A) * beta ^ 3.5 * R ^ 0.3;
//Position of the taps
  Cd := Cd + (0.043 + 0.08 * exp(-10 * L1) - 0.123 * exp(-7 * L1)) * (1 - 0.11 * A) * beta ^ 4 / (1 - beta ^ 4) - 0.031 * (M2 - 0.8 * M2 ^ 1.1) * beta ^ 1.3;
//Small pipes
  if D < 0.07112 then
    Cd := Cd + 0.011 * (0.75 - beta) * (2.8 - D / 0.0254);
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Returns the discharge coefficient of a concentric, square-edged orifice plate, used in <a href=\"modelica://Simulator.UnitOperations.OrificePlate\">OrificePlate</a>. The equation of Reader-Harris and Gallagher in ISO 5167-2 is valid for an orifice of at least 12.5 mm, a pipe of 50 to 1000 mm, a diameter ratio of 0.1 to 0.75 and a Reynolds number in the pipe of at least 5000.</p></body></html>"));
end OrificeCoefficient;
