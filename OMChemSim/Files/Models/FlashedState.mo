within OMChemSim.Files.Models;

model FlashedState "Phase split and molar enthalpy of a mixture at a given temperature and pressure, with the thermodynamic package chosen by a unit"
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Real Pg(unit = "Pa") = 101325 "Pressure guess";
  parameter Real Tg(unit = "K") = 298.15 "Temperature guess";
  parameter Real zguess[Nc](each unit = "1") = fill(1 / Nc, Nc) "Composition guess";
  replaceable model Equilibrium = OMChemSim.Files.Models.MixtureStateRaoult constrainedby OMChemSim.Files.Models.MixtureState "Phase equilibrium, with the thermodynamic package of the streams";
  Equilibrium eq(Nc = Nc, C = C, P(start = Pg), T(start = Tg), Pbubl(start = Pg), Pdew(start = Pg), x_pc(start = {zguess, zguess, zguess}));
  Real xvap(unit = "1", min = 0, max = 1) "Vapour phase mole fraction";
  Real H_p[3](each unit = "kJ/kmol") "Molar enthalpy: 1 mixture, 2 liquid, 3 vapour";
equation
//The unit gives eq.T, eq.P and eq.x_pc[1, :]. Phase split as in FlashCore
  xvap = if eq.P >= eq.Pbubl * (1 - 1e-7) and not eq.retrograde then 0
    elseif eq.P > eq.Pdew * (1 + 1e-7) and eq.P < eq.Pbubl * (1 - 1e-7) then OMChemSim.Files.ThermodynamicFunctions.RachfordRice(Nc, {eq.x_pc[1, i] for i in 1:Nc}, eq.K_c)
    else 1;
  for i in 1:Nc loop
    eq.x_pc[2, i] = if eq.P >= eq.Pbubl * (1 - 1e-7) and not eq.retrograde then eq.x_pc[1, i]
      elseif eq.P > eq.Pdew * (1 + 1e-7) and eq.P < eq.Pbubl * (1 - 1e-7) then eq.x_pc[1, i] / (1 + xvap * (eq.K_c[i] - 1))
      else 0;
    eq.x_pc[3, i] = if eq.P >= eq.Pbubl * (1 - 1e-7) and not eq.retrograde then 0
      elseif eq.P > eq.Pdew * (1 + 1e-7) and eq.P < eq.Pbubl * (1 - 1e-7) then eq.K_c[i] * eq.x_pc[1, i] / (1 + xvap * (eq.K_c[i] - 1))
      else eq.x_pc[1, i];
  end for;
//Enthalpy as in PhaseProperties: ideal mixture plus the residual from the thermodynamic package
  H_p[2] = sum(eq.x_pc[2, i] * OMChemSim.Files.ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, eq.T) for i in 1:Nc) + eq.Hres_p[2];
  H_p[3] = sum(eq.x_pc[3, i] * OMChemSim.Files.ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, eq.T) for i in 1:Nc) + eq.Hres_p[3];
  H_p[1] = (1 - xvap) * H_p[2] + xvap * H_p[3];
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a unit that needs the enthalpy of a stream at another temperature or pressure, such as the <a href=\"modelica://OMChemSim.UnitOperations.HeatExchanger\">HeatExchanger</a> for the largest possible heat. The unit gives the temperature <code>eq.T</code>, the pressure <code>eq.P</code> and the composition <code>eq.x_pc[1, :]</code>; the model flashes the mixture there and calculates the vapour fraction <code>xvap</code> and the molar enthalpies <code>H_p</code> on the same basis as the material stream. The thermodynamic package is that of <code>Equilibrium</code>, a <a href=\"modelica://OMChemSim.Files.Models.MixtureState\">MixtureState</a>.</p></body></html>"));
end FlashedState;
