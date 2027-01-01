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
    annotation(
      Documentation(info = "<html><head></head><body><p>Heat of vaporization at T. From the critical temperature on it is 0.</p><p>The coefficients come from the ChemSep database: {equation number, A, B, C, D, E}, see <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.Correlation\">Correlation</a>.</p></body></html>"));
  end HV;
