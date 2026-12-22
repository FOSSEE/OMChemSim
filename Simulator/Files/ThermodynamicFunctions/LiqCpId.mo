within Simulator.Files.ThermodynamicFunctions;

  function LiqCpId "Function to compute Liquid Specific Heat at given temperature"
    extends Modelica.Icons.Function;
    input Real LiqCp[6] "from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Cpliq(unit = "kJ/(kmol.K)") "Specific heat of liquid";
  algorithm
        // The liquid heat capacity is only reported by the streams: a component without usable data
// (none, an unimplemented form, or a form that needs the critical temperature) gets 0
    Cpliq := if Simulator.Files.ThermodynamicFunctions.CorrelationAvailable(LiqCp, false) then Simulator.Files.ThermodynamicFunctions.Correlation(LiqCp, T) / 1000 else 0;
  end LiqCpId;
