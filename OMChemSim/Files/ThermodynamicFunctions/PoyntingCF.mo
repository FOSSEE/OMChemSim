within OMChemSim.Files.ThermodynamicFunctions;

function PoyntingCF "Poynting correction factors of the components, exp(V (P - Psat) / RT)"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input Real cpoy[Nc](each unit = "1/Pa") "V / RT, from PoyntingExponent";
  input Real Psat[Nc](each unit = "Pa") "Vapour pressures at T";
  input Real P(unit = "Pa");
  output Real PCF[Nc](each unit = "1");
algorithm
  PCF := {exp(cpoy[i] * (P - Psat[i])) for i in 1:Nc};
  annotation(
    Documentation(info = "<html><head></head><body><p>The Poynting factor corrects the fugacity of a pure liquid from its vapour pressure to the pressure of the system: f<sub>i</sub> = P<sub>i</sub><sup>sat</sup> exp(V<sub>i</sub> (P - P<sub>i</sub><sup>sat</sup>) / RT). It is above 1 for a component below its boiling point and below 1 for one above it.</p><p>DWSIM uses |P - P<sub>i</sub><sup>sat</sup>| in its code, although its documentation gives (P - P<sub>i</sub><sup>sat</sup>), so its factor is never below 1.</p></body></html>"));
end PoyntingCF;
