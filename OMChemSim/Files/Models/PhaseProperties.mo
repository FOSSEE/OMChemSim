within OMChemSim.Files.Models;

partial model PhaseProperties "Phase flows and fractions, and molar heat capacity, enthalpy and entropy of each phase and of the mixture"
  //Ideal part from the ChemSep correlations, residual part (Cpres_p, Hres_p, Sres_p) from the thermodynamic package.
  //The model that extends this one decides how the feed splits into liquid and vapour.
  extends OMChemSim.Files.Models.PhaseEquilibrium;
  import OMChemSim.Files.ThermodynamicFunctions;
  Real F_p[3](each unit = "mol/s", each min = 0) "Molar flow: 1 mixture, 2 liquid, 3 vapour";
  Real xliq(unit = "1", min = 0, max = 1) "Liquid phase mole fraction";
  Real xvap(unit = "1", min = 0, max = 1) "Vapour phase mole fraction";
  Real Cp_pc[3, Nc](each unit = "kJ/(kmol.K)") "Component molar heat capacity in phase";
  Real H_pc[3, Nc](each unit = "kJ/kmol") "Component molar enthalpy in phase";
  Real S_pc[3, Nc](each unit = "kJ/(kmol.K)") "Component molar entropy in phase";
  Real Cp_p[3](each unit = "kJ/(kmol.K)") "Phase molar heat capacity";
  Real H_p[3](each unit = "kJ/kmol") "Phase molar enthalpy";
  Real S_p[3](each unit = "kJ/(kmol.K)") "Phase molar entropy";
equation
//Phase mole fractions
  xliq = F_p[2] / F_p[1];
  xvap = F_p[3] / F_p[1];
//Ideal-gas and ideal-liquid component properties
  for i in 1:Nc loop
    Cp_pc[2, i] = ThermodynamicFunctions.LiqCpId(C[i].LiqCp, T, C[i].Tc, C[i].VapCp, C[i].LiqCpT);
    Cp_pc[3, i] = ThermodynamicFunctions.VapCpId(C[i].VapCp, T);
    H_pc[2, i] = ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
    H_pc[3, i] = ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, T);
    (S_pc[2, i], S_pc[3, i]) = ThermodynamicFunctions.SId(C[i].VapCp, C[i].HOV, C[i].Tb, C[i].Tc, T, P, x_pc[2, i], x_pc[3, i], C[i].VP);
  end for;
//Liquid and vapour: ideal mixture plus the residual from the thermodynamic package
  for i in 2:3 loop
    Cp_p[i] = sum(x_pc[i, :] .* Cp_pc[i, :]) + Cpres_p[i];
    H_p[i] = sum(x_pc[i, :] .* H_pc[i, :]) + Hres_p[i];
    S_p[i] = sum(x_pc[i, :] .* S_pc[i, :]) + Sres_p[i];
  end for;
//Mixture
  Cp_p[1] = xliq * Cp_p[2] + xvap * Cp_p[3];
  Cp_pc[1, :] = x_pc[1, :] .* Cp_p[1];
  H_p[1] = xliq * H_p[2] + xvap * H_p[3];
  H_pc[1, :] = x_pc[1, :] .* H_p[1];
  S_p[1] = xliq * S_p[2] + xvap * S_p[3];
  S_pc[1, :] = x_pc[1, :] * S_p[1];
  annotation(
    Documentation(info = "<html><head></head><body><p>Phase flows <code>F_p</code>, phase fractions <code>xliq</code> and <code>xvap</code>, and the molar heat capacity, enthalpy and entropy of the liquid, the vapour and the mixture. Shared by the material stream and the flash models; each of them adds its own equations for how the feed splits into the two phases.</p></body></html>"));
end PhaseProperties;
