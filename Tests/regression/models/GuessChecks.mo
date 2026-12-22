package GuessChecks "Checks for the user-supplied initial guesses (Pg, zguess, Tguess)"
  model HighPressurePH "Peng-Robinson stream at 50 bar specified by pressure and enthalpy (temperature unknown). With the default guesses (1 atm, equimolar, temperature from them) it does not initialise; with Pg, zguess and Tguess it must, at the temperature the enthalpy was taken from (250 K)"
    extends Modelica.Icons.Example;
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Methane meth;
    parameter data.Ethane eth;
    parameter data.Propane prop;
    parameter data.Nbutane but;
    extends Simulator.Streams.MaterialStream(Nc = 4, C = {meth, eth, prop, but}, Pg = 5e6, zguess = {0.7, 0.15, 0.1, 0.05}, Tguess = 250);
    extends Simulator.Files.ThermodynamicPackages.PengRobinson(Nc = 4, C = {meth, eth, prop, but});
  equation
    P = 5e6;
//Molar enthalpy of this mixture at 50 bar and 250 K (from a P-T specified run)
    H_p[1] = -7215.18;
    x_pc[1, :] = {0.7, 0.15, 0.1, 0.05};
    F_p[1] = 100;
    assert(abs(T - 250) < 0.01, "Temperature " + String(T) + " K, expected 250 K");
  end HighPressurePH;
end GuessChecks;
