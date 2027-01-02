package HeaterChecks "Heater with the outlet given in the dialog (Spec)"
  import Given = OMChemSim.Types.ThermalSpec;

  partial model Feed "Methanol, ethanol and water at 320 K and 2 atm"
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 3;
    parameter data.GeneralProperties C[Nc] = {meth, eth, wat};
    replaceable model MS = OMChemSim.Examples.Heater.MS;
    MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 320, P_feed = 202650, F_feed = 100, z_feed = {0.33, 0.33, 0.34});
  end Feed;

  model FourSpecs "The same heating given in every way: by an equation, heat added, outlet temperature, temperature increase and vapour fraction"
    extends Feed;
    extends Modelica.Icons.Example;
    OMChemSim.UnitOperations.Heater E(C = C, Nc = Nc, Eff = 0.9, Pdel = 101325), Q(C = C, Nc = Nc, Eff = 0.9, Pdel = 101325, Spec = Given.HeatDuty, Q_spec = 2e6), T(C = C, Nc = Nc, Eff = 0.9, Pdel = 101325, Spec = Given.OutletTemperature, Tout_spec = TREF), D(C = C, Nc = Nc, Eff = 0.9, Pdel = 101325, Spec = Given.TemperatureChange, Tdel_spec = TREF - 320), V(C = C, Nc = Nc, Eff = 0.9, Pdel = 101325, Spec = Given.VapourFraction, xvapout_spec = VREF);
    MS SE(Nc = Nc, C = C), SQ(Nc = Nc, C = C), ST(Nc = Nc, C = C), SD(Nc = Nc, C = C), SV(Nc = Nc, C = C);
    parameter Real TREF = 353.4814547970 "Outlet temperature with 2 MW, from E";
    parameter Real VREF = 0.382709877037 "Vapour fraction with 2 MW, from E";
  equation
    connect(S1.Out, E.In);
    connect(S1.Out, Q.In);
    connect(S1.Out, T.In);
    connect(S1.Out, D.In);
    connect(S1.Out, V.In);
    connect(E.Out, SE.In);
    connect(Q.Out, SQ.In);
    connect(T.Out, ST.In);
    connect(D.Out, SD.In);
    connect(V.Out, SV.In);
    E.Q = 2e6;
    assert(max(abs({Q.Q, T.Q, D.Q, V.Q} / 2e6 .- 1)) < 1e-6, "Heat added: " + String(Q.Q) + ", " + String(T.Q) + ", " + String(D.Q) + ", " + String(V.Q) + " W, expected 2e6");
    assert(max(abs({Q.Tout, T.Tout, D.Tout, V.Tout} .- E.Tout)) < 1e-6, "The outlet temperatures differ");
  end FourSpecs;

  model BubbleDew "Heated to the bubble point (0) and to the dew point (1): Raoult's law checked by hand"
    extends Feed;
    extends Modelica.Icons.Example;
    OMChemSim.UnitOperations.Heater B(C = C, Nc = Nc, Eff = 1, Pdel = 101325, Spec = Given.VapourFraction, xvapout_spec = 0), D(C = C, Nc = Nc, Eff = 1, Pdel = 101325, Spec = Given.VapourFraction, xvapout_spec = 1);
    MS SB(Nc = Nc, C = C), SD(Nc = Nc, C = C);
    Real pb = sum(S1.z_feed[i] * OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, B.Tout) for i in 1:Nc) "Bubble point pressure";
    Real pd = 1 / sum(S1.z_feed[i] / OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, D.Tout) for i in 1:Nc) "Dew point pressure";
  equation
    connect(S1.Out, B.In);
    connect(S1.Out, D.In);
    connect(B.Out, SB.In);
    connect(D.Out, SD.In);
    assert(abs(pb / 101325 - 1) < 1e-6 and abs(pd / 101325 - 1) < 1e-6, "Bubble and dew pressures " + String(pb) + " and " + String(pd) + " Pa, expected 101325");
  end BubbleDew;

  model MSNRTL
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.NRTL;
  end MSNRTL;

  model StateNRTL
    extends OMChemSim.Files.Models.MixtureState;
    extends OMChemSim.Files.ThermodynamicPackages.NRTL;
  end StateNRTL;

  model VapourFractionNRTL "Vapour fraction with the NRTL package, also in the State model of the heater"
    extends Feed(redeclare model MS = MSNRTL);
    extends Modelica.Icons.Example;
    OMChemSim.UnitOperations.Heater B1(C = C, Nc = Nc, Eff = 1, Pdel = 101325, Spec = Given.VapourFraction, xvapout_spec = 0.4, redeclare model State = StateNRTL);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end VapourFractionNRTL;

  model WrongState "Expected to stop: NRTL in the streams, Raoult's law in the heater"
    extends Feed(redeclare model MS = MSNRTL);
    OMChemSim.UnitOperations.Heater B1(C = C, Nc = Nc, Eff = 1, Pdel = 101325, Spec = Given.VapourFraction, xvapout_spec = 0.4);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end WrongState;

  model NoTemperature "Expected to stop: the outlet temperature was not entered"
    extends Feed;
    OMChemSim.UnitOperations.Heater B1(C = C, Nc = Nc, Eff = 1, Pdel = 101325, Spec = Given.OutletTemperature);
    MS S2(Nc = Nc, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
  end NoTemperature;

  model Water "Water heated to its boiling point, and to saturated steam at 1 atm"
    extends Modelica.Icons.Example;
    parameter OMChemSim.Files.ChemsepDatabase.Water wat;
    parameter Integer Nc = 1;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] = {wat};
    OMChemSim.Examples.Heater.MS S1(Nc = Nc, C = C, IsFeed = true, T_feed = 300, P_feed = 101325, F_feed = 100, z_feed = {1}), SB(Nc = Nc, C = C), SD(Nc = Nc, C = C);
    OMChemSim.UnitOperations.Heater B(C = C, Nc = Nc, Eff = 1, Pdel = 0, Spec = Given.VapourFraction, xvapout_spec = 0), D(C = C, Nc = Nc, Eff = 1, Pdel = 0, Spec = Given.VapourFraction, xvapout_spec = 1);
    Real Hvap(unit = "kJ/kmol") = (D.Q - B.Q) / 100 "Heat of vaporization";
  equation
    connect(S1.Out, B.In);
    connect(S1.Out, D.In);
    connect(B.Out, SB.In);
    connect(D.Out, SD.In);
    assert(abs(B.Tout - 373.15) < 0.3 and abs(D.Tout - B.Tout) < 1e-3, "Water boils at " + String(B.Tout) + " K");
    assert(abs(Hvap / 40660 - 1) < 0.02, "Heat of vaporization " + String(Hvap) + " kJ/kmol, steam tables 40660");
  end Water;
end HeaterChecks;
