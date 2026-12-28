package CorrelationChecks "Property functions for components whose ChemSep correlations are not the usual equation 101/16/105 (values from an independent calculation)"
  extends Modelica.Icons.ExamplesPackage;

  model Functions "Property functions across the ChemSep correlation forms (values from the chemicals package's DIPPR equations and direct formulas)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import TF = Simulator.Files.ThermodynamicFunctions;
    parameter data.DiButylCarbonate dbc;
    parameter data.Diethanolamine dea;
    parameter data.Water wat;
    parameter data.HeliumFour he;
    parameter data.Air air;
    parameter data.Benzene ben;
    parameter data.DiPhenylCarbonate dpc;
    parameter data.Diphenyldisulfide dpds;
    parameter data.Hydrogen h2;
    parameter data.OneTwoPropyleneglycol pg;
    parameter data.OneOneDifluoroethane dfe;
    parameter data.Methane meth;
    parameter data.Nnonane non;
    parameter data.Bromine br2;
    parameter data.Sulfurdioxide so2;
    parameter data.Ethyleneoxide eto;
    constant Integer n = 28;
    constant Real ref[n] = {47801.42222079389, 29186.549410160078, 34.2452087750835, 20.786, 29.336670719999997, 112.98319519213602, 158.72747999999999, 314.92383599999994, 366.58840000000004, 54032.28345309602, 10483.242549611423, 40.090785014242016, 106517.7876168766, 101006.95742243004, 0.0, 4883.109702450582, 0.000607153709112461, 0.0, 10895.640128613275, 107.24051663450459, 61.15821825153978, 35.89680787767059, 35.89680787767059, 298.74040629862833, 75.351, 87.27822322354652, 86.99384891279276, 284.5624443807263};
    Real val[n], relerr[n];
    Real slope "Change of the liquid enthalpy of methane with temperature at 300 K, kJ/(kmol.K)";
  equation
    val[1] = TF.Psat(dbc.VP, 450) "eq. 10";
    val[2] = TF.Psat(dea.VP, 500) "eq. 10";
    val[3] = TF.VapCpId(wat.VapCp, 400) "eq. 107";
    val[4] = TF.VapCpId(he.VapCp, 400) "eq. 1";
    val[5] = TF.VapCpId(air.VapCp, 400) "eq. 100";
    val[6] = TF.VapCpId(ben.VapCp, 400) "eq. 16";
    val[7] = TF.LiqCpId(dpc.LiqCp, 400) "eq. 3";
    val[8] = TF.LiqCpId(dea.LiqCp, 400) "eq. 4";
    val[9] = TF.LiqCpId(dpds.LiqCp, 400) "eq. 100";
    val[10] = TF.Dens(wat.LiqDen, wat.Tc, 350, 101325) "eq. 106";
    val[11] = TF.Dens(ben.LiqDen, ben.Tc, 350, 101325) "eq. 105";
    val[12] = TF.Dens(h2.LiqDen, h2.Tc, 300, 100000) "above Tc: ideal gas, mol/m3";
    val[13] = TF.Psat(dbc.VP, dbc.Tb) "eq. 10 at the normal boiling point";
    val[14] = TF.Psat(pg.VP, pg.Tb) "eq. 16 at the normal boiling point";
    val[15] = TF.LiqCpId(dbc.LiqCp, 400) "no data: 0";
    val[16] = TF.Dens(dbc.LiqDen, dbc.Tc, 400, 101325) "eq. 106";
    val[17] = Simulator.Files.TransportProperties.LiqVis(dbc.LiqVis, 350) "eq. 115";
    val[18] = TF.LiqCpId(dfe.LiqCp, 250) "eq. 114 without the Tc it needs: 0";
    val[19] = TF.Psat(pg.VP, 400) "eq. 16";
    val[20] = TF.LiqCpId(dfe.LiqCp, 250, dfe.Tc, dfe.VapCp) "eq. 114";
    val[21] = TF.LiqCpId(meth.LiqCp, 150, meth.Tc, meth.VapCp) "eq. 16, below Tc";
    val[22] = TF.LiqCpId(meth.LiqCp, 300, meth.Tc, meth.VapCp) "above Tc: ideal gas";
    val[23] = val[22] + (if abs(slope / val[22] - 1) < 1e-5 then 0 else 1) "above Tc: also the slope of the liquid enthalpy";
    val[24] = TF.LiqCpId(non.LiqCp, 420, non.Tc, non.VapCp, non.LiqCpT) "above the fitted range: value at its end, 325 K";
    val[25] = TF.LiqCpId(br2.LiqCp, 500, br2.Tc, br2.VapCp, br2.LiqCpT) "above the fitted range (331.9 K); infinite without the limit";
    val[26] = TF.LiqCpId(so2.LiqCp, 100, so2.Tc, so2.VapCp, so2.LiqCpT) "below the fitted range: value at its start, 197.67 K";
    val[27] = TF.LiqCpId(eto.LiqCp, 453.766, eto.Tc, eto.VapCp, eto.LiqCpT) "above the fitted range";
    val[28] = TF.LiqCpId(non.LiqCp, 300, non.Tc, non.VapCp, non.LiqCpT) "within the fitted range";
    slope = (TF.HLiqId(meth.SH, meth.VapCp, meth.HOV, meth.Tc, 301) - TF.HLiqId(meth.SH, meth.VapCp, meth.HOV, meth.Tc, 299)) / 2;
    for k in 1:n loop
      relerr[k] = if ref[k] == 0 then abs(val[k]) else abs(val[k] / ref[k] - 1);
    end for;
    assert(max(relerr) < 1e-12, "A property function differs from the reference: largest relative error " + String(max(relerr)));
  end Functions;

  model CorrectedValues "Values that getComp.py corrects because they are wrong or too narrow in the ChemSep files, against literature values"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    import TF = Simulator.Files.ThermodynamicFunctions;
    parameter data.TwoThreeThreeThreeTetrafluoroPropene r1234yf;
    parameter data.Diisopropylamine dipa;
    parameter data.Water wat;
    //Saturated liquid of R1234yf (equation of state of Lemmon and Akasaka, 2022), kg/m3
    constant Real T1[3] = {250, 298.15, 330}, rho1[3] = {1245.33, 1091.74, 956.86};
    Real rho[3] = {TF.LiquidDensity(r1234yf.LiqDen, r1234yf.Tc, T1[i]) * r1234yf.MW * 1e-3 for i in 1:3};
    Real Zc = dipa.Pc * dipa.Vc * 1e-3 / (Modelica.Constants.R * dipa.Tc) "Critical compressibility of diisopropylamine from its Tc, Pc and Vc";
    //Saturated water, IAPWS, kJ/(kmol.K)
    constant Real T3[3] = {500, 573.15, 620}, Cp3[3] = {83.9, 103.6, 168.5};
    Real Cp[3] = {TF.LiqCpId(wat.LiqCp, T3[i], wat.Tc, wat.VapCp, wat.LiqCpT) for i in 1:3};
  equation
    for i in 1:3 loop
      assert(abs(rho[i] / rho1[i] - 1) < 0.003, "R1234yf at " + String(T1[i]) + " K: " + String(rho[i]) + " kg/m3, literature " + String(rho1[i]));
      assert(abs(Cp[i] / Cp3[i] - 1) < 0.02, "Water at " + String(T3[i]) + " K: " + String(Cp[i]) + " kJ/(kmol.K), IAPWS " + String(Cp3[i]));
    end for;
    assert(abs(Zc / dipa.Cc - 1) < 0.01, "Diisopropylamine: Zc = " + String(Zc) + " from Vc, listed " + String(dipa.Cc));
  end CorrectedValues;

  model CarbonateAmineBubble "Raoult stream of diethyl carbonate and diethanolamine (vapour pressures: ChemSep equation 10; carbonate Cp: equation 4) at 1 atm, half vaporised"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.DiEthylCarbonate dec;
    parameter data.Diethanolamine dea;
    parameter data.GeneralProperties C[2] = {dec, dea};
    Simulator.Examples.Flash.MS S1(Nc = 2, C = C, T(start = 420));
    Real Psum "Liquid-phase sum of x Psat at the stream temperature (Raoult: equals P)";
  equation
    S1.P = 101325; S1.xvap = 0.5; S1.x_pc[1, :] = {0.5, 0.5}; S1.F_p[1] = 10;
    Psum = sum(S1.x_pc[2, :] .* Simulator.Files.ThermodynamicFunctions.Psat(C[:].VP, S1.T));
    assert(abs(Psum / 101325 - 1) < 1e-8, "Two-phase stream inconsistent with the vapour pressures");
    assert(abs(S1.T - 482.5313755841598) < 1e-6, "Temperature differs from an independent Rachford-Rice solution (482.5314 K): " + String(S1.T));
  end CarbonateAmineBubble;
end CorrelationChecks;
