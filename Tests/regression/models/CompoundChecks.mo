package CompoundChecks "Compounds with a correction in getComp.py: wrong values in the ChemSep files"
  model CorrectedValues "R23, R236fa, pentadecanal, heptadecanal and nonadecanal"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    import TF = OMChemSim.Files.ThermodynamicFunctions;
    parameter data.Trifluoromethane r23;
    parameter data.OneOneOneThreeThreeThreeHexafluoropropane r236fa;
    parameter data.Pentadecanal c15;
    parameter data.Heptadecanal c17;
    parameter data.Nonadecanal c19;
    parameter data.GeneralProperties C[5] = {r23, r236fa, c15, c17, c19};
    Real Pb[5](each unit = "Pa") = {TF.Psat(C[i].VP, C[i].Tb) for i in 1:5} "Vapour pressure at the normal boiling point: 1 atm";
    Real rho[3](each unit = "kg/m3") = {TF.Dens(C[i].LiqDen, C[i].Tc, 298.15, 101325) * C[i].MW / 1000 for i in 3:5} "Liquid density at 25 degC; about 835 for the neighbours";
    Real rhoTb = TF.Dens(c19.LiqDen, c19.Tc, c19.Tb, 101325) * c19.MW / 1000 "Nonadecanal at its boiling point";
    Real P23 = TF.Psat(r23.VP, 250), rho23 = TF.Dens(r23.LiqDen, r23.Tc, 250, 1e6) * r23.MW / 1000;
    Real PPR(start = 5e5) "Vapour pressure of R236fa at 320 K with Peng-Robinson, which uses the acentric factor";
    Real K[1];
    Boolean found;
  equation
    (PPR, K, found) = TF.CubicEOS.saturation(TF.CubicEOS.Kind.PR, 1, {r236fa.Tc}, {r236fa.Pc}, {r236fa.AF}, zeros(1, 1), {1}, 320, true);
    for i in 1:5 loop
      assert(abs(Pb[i] / 101325 - 1) < 0.04, C[i].name + ": vapour pressure at the normal boiling point " + String(Pb[i]) + " Pa");
    end for;
    for i in 1:3 loop
      assert(abs(rho[i] / 836 - 1) < 0.01, C[i + 2].name + ": liquid density " + String(rho[i]) + " kg/m3");
    end for;
    assert(rhoTb > 550 and rhoTb < 700, "Nonadecanal: liquid density at the boiling point " + String(rhoTb) + " kg/m3");
    assert(abs(P23 / 1.262826e6 - 1) < 0.01 and abs(rho23 / 1184.16 - 1) < 0.01, "R23 at 250 K differs from its equation of state");
    assert(found and abs(PPR / 5.33259e5 - 1) < 0.02, "R236fa at 320 K with Peng-Robinson: " + String(PPR) + " Pa, equation of state 533259 Pa");
  end CorrectedValues;
end CompoundChecks;
