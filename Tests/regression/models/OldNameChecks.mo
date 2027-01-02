package OldNameChecks "Models that use Simulator, the name of the library up to version 2.1 (Simulator.mo). Do not rename Simulator here"
  model MS
    extends Simulator.Streams.MaterialStream;
    extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
  end MS;

  model HeaterOldName "Streams, a unit, a property package, compounds and an enumeration through the old name"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methanol meth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {meth, wat};
    MS S1(Nc = Nc, C = C), S2(Nc = Nc, C = C);
    Simulator.UnitOperations.Heater B1(Nc = Nc, C = C, Eff = 1, Pdel = 0, Spec = Simulator.Types.ThermalSpec.OutletTemperature, Tout_spec = 360);
    Simulator.Streams.EnergyStream E1;
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out, S2.In);
    connect(E1.Out, B1.En);
    S1.P = 101325;
    S1.T = 320;
    S1.F_p[1] = 100;
    S1.x_pc[1, :] = {0.4, 0.6};
  end HeaterOldName;

  model ExampleOldName "An example of the library through the old name"
    extends Simulator.Examples.Flash.FlashSimulation;
  end ExampleOldName;
end OldNameChecks;
