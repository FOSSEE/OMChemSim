within Simulator.Files.ThermodynamicFunctions;

  function VapCpId "Function to compute Vapor Specific Heat at given temperature"
    extends Modelica.Icons.Function;
    input Real VapCp[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Cpvap(unit = "kJ/(kmol.K)") "specific heat";
  algorithm
    Cpvap := Simulator.Files.ThermodynamicFunctions.Correlation(VapCp, T) / 1000;
    annotation(
      Documentation(info = "<html><head></head><body><p>Heat capacity of the ideal gas.</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end VapCpId;
