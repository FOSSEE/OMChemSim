within Simulator.Files.ThermodynamicPackages;

model PengRobinson1978 "Peng-Robinson (1978) equation of state property package"
  //Peng-Robinson with the 1978 alpha function for heavy components (w > 0.491)
  //and binary interaction parameters from BIPPR.
  extends Simulator.Files.ThermodynamicPackages.CubicEquationOfState(final eos = Simulator.Files.ThermodynamicFunctions.CubicEOS.Kind.PR78, kij_c = Simulator.Files.ThermodynamicFunctions.BIPPR(Nc, C.CAS));
  annotation(
    Documentation(info = "<html><head></head><body><p>Peng-Robinson equation of state with the alpha function of Robinson and Peng (1978), van der Waals mixing rules and binary interaction parameters from <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.BIPPR\">BIPPR</a>.</p><p>It differs from <a href=\"modelica://Simulator.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a> only in the slope of the alpha function of components with acentric factor &omega; &gt; 0.491:</p><p>m = 0.37464 + 1.54226&omega; - 0.26992&omega;<sup>2</sup> (&omega; &le; 0.491)</p><p>m = 0.379642 + 1.48503&omega; - 0.164423&omega;<sup>2</sup> + 0.016666&omega;<sup>3</sup> (&omega; &gt; 0.491)</p><p>so for mixtures of light components both give the same results. The 1978 form is better for heavy hydrocarbons and petroleum fractions.</p><p>Reference: D. B. Robinson, D.-Y. Peng, The characterization of the heptanes and heavier fractions for the GPA Peng-Robinson programs, GPA Research Report RR-28, 1978. Equations: see <a href=\"modelica://Simulator.Files.ThermodynamicPackages.CubicEquationOfState\">CubicEquationOfState</a>.</p></body></html>"));
end PengRobinson1978;
