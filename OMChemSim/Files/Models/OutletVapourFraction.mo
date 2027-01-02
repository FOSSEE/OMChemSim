within OMChemSim.Files.Models;

model OutletVapourFraction "Temperature at which the outlet of a unit has a given vapour mole fraction"
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Real v(unit = "1") "Vapour mole fraction: 0 bubble point, 1 dew point";
  parameter Real Pg(unit = "Pa") = 101325 "Pressure guess";
  parameter Real zguess[Nc](each unit = "1") = fill(1 / Nc, Nc) "Composition guess";
  replaceable model Equilibrium = OMChemSim.Files.Models.MixtureStateRaoult constrainedby OMChemSim.Files.Models.MixtureState "Phase equilibrium of the outlet, with the thermodynamic package of the streams";
  final parameter Real Tstart(unit = "K") = OMChemSim.GuessModels.FeedTemperature(C[:].Tc, C[:].Pc, C[:].AF, zguess / sum(zguess), Pg, min(1, max(0, v))) "Start value of the temperature";
  Equilibrium eq(Nc = Nc, C = C, P(start = Pg), T(start = Tstart), Pbubl(start = Pg), Pdew(start = Pg), x_pc(start = {zguess, zguess, zguess}));
  OMChemSim.Files.Interfaces.matConn Port(Nc = Nc) "To be connected to the outlet connector of the unit";
equation
  assert(v >= 0 and v <= 1, "The vapour mole fraction of the outlet is " + String(v) + "; it must be between 0 and 1.");
  eq.P = Port.P;
  eq.T = Port.T;
  for i in 1:Nc loop
    eq.x_pc[1, i] = Port.x_pc[1, i];
    eq.x_pc[2, i] = if v <= 0 then eq.x_pc[1, i] else eq.x_pc[1, i] / (1 + v * (eq.K_c[i] - 1));
    eq.x_pc[3, i] = if v <= 0 then 0 else eq.K_c[i] * eq.x_pc[2, i];
  end for;
//Determines the temperature. (Port.xvap = v would not: the vapour fraction is constant outside the two-phase region)
  0 = OMChemSim.Files.OtherFunctions.FeedVapourFraction(v, false, {eq.x_pc[1, i] for i in 1:Nc}, C[:].Tc, eq.K_c, eq.T, eq.P, eq.Pbubl, eq.Pdew, eq.retrograde);
//Port.xvap comes from the stream connected to the outlet
  assert(abs(Port.xvap - v) < 1e-3, "The outlet stream has a vapour fraction of " + String(Port.xvap) + " instead of the specified " + String(v) + ". The State model of the unit must use the same thermodynamic package as the streams (default: Raoult's law). For a pure component only 0 and 1 are possible.");
  annotation(
    Documentation(info = "<html><head></head><body><p>Used by a unit whose outlet is specified by its vapour mole fraction, such as the <a href=\"modelica://OMChemSim.UnitOperations.Heater\">Heater</a> and the <a href=\"modelica://OMChemSim.UnitOperations.Cooler\">Cooler</a> with <code>Spec = VapourFraction</code>. It calculates the bubble and dew points at the outlet with a thermodynamic package and from them the temperature, also for 0 (saturated liquid) and 1 (saturated vapour).</p></body></html>"));
end OutletVapourFraction;
