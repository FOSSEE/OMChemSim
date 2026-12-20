within Simulator.Files.ThermodynamicFunctions;

  function Dens
    //This function is developed by swaroop katta
    //this function calculates density of pure componets as a function of temperature using chemsep database.
    extends Modelica.Icons.Function;
    input Real LiqDen[6], Tc, T, P;
    output Real rho(unit = "mol/m3") "Molar density";
  protected
    Real Tr;

  algorithm
    Tr := T / Tc;
    if T < Tc then
      rho := Simulator.Files.ThermodynamicFunctions.Correlation(LiqDen, T, Tc) * 1000;
    else
      rho := P / (Modelica.Constants.R * T);
    end if;
  end Dens;
