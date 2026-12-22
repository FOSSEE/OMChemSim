within Simulator.Files.ThermodynamicFunctions;

  function VapCpId "Function to compute Vapor Specific Heat at given temperature"
    extends Modelica.Icons.Function;
    input Real VapCp[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Cpvap(unit = "kJ/(kmol.K)") "specific heat";
  algorithm
    Cpvap := Simulator.Files.ThermodynamicFunctions.Correlation(VapCp, T) / 1000;
  end VapCpId;
