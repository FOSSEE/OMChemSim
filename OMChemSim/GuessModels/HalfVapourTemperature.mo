within OMChemSim.GuessModels;

function HalfVapourTemperature "Temperature at which a mixture is half vaporised at pressure P (Raoult's law, found by bisection)"
  extends Modelica.Icons.Function;
  input Real VP[:, 6] "Vapour-pressure coefficients of the components";
  input Real z[size(VP, 1)] "Overall composition";
  input Real P(unit = "Pa") "Pressure";
  input Real Tlo(unit = "K") "Lower bound (bubble temperature)";
  input Real Thi(unit = "K") "Upper bound (dew temperature)";
  output Real T(unit = "K") "Temperature at which the vapour fraction is 0.5";
protected
  Real a, b, f;
algorithm
//Rachford-Rice residual at a vapour fraction of 0.5 rises with T: it is negative at the bubble
//temperature and positive at the dew temperature, so bisection on [Tlo, Thi] cannot fail
  a := min(Tlo, Thi);
  b := max(Tlo, Thi);
  for it in 1:60 loop
    T := (a + b) / 2;
    f := 0;
    for i in 1:size(VP, 1) loop
      f := f + z[i] * (OMChemSim.Files.ThermodynamicFunctions.Psat(VP[i, :], T) / P - 1) / (1 + 0.5 * (OMChemSim.Files.ThermodynamicFunctions.Psat(VP[i, :], T) / P - 1));
    end for;
    if f > 0 then
      b := T;
    else
      a := T;
    end if;
  end for;
  T := (a + b) / 2;
  annotation(
    Documentation(info = "<html><head></head><body><p>Solves the Rachford-Rice equation for a vapour fraction of 0.5 with K<sub>i</sub> = P<sub>i</sub><sup>sat</sup> / P. It is used for start values, if the mixture contains a gas above its critical temperature: the average of the bubble and dew temperatures is then far too low.</p></body></html>"));
end HalfVapourTemperature;
