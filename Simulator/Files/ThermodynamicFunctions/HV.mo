within Simulator.Files.ThermodynamicFunctions;

  function HV "Function to compute the Heat of Vaporiation"
    extends Modelica.Icons.Function;
    input Real HOV[6] "from chemsep database";
    input Real Tc(unit = "K") "Critical Temperature";
    input Real T(unit = "K") "Temperature";
    output Real Hvap(unit = "kJ/kmol") "Heat of Vaporization";
  protected
    Real Tr = T / Tc;
  algorithm
    if T < Tc then
      Hvap := Simulator.Files.ThermodynamicFunctions.Correlation(HOV, T, Tc) / 1000;
    else
      Hvap := 0;
    end if;
  end HV;
