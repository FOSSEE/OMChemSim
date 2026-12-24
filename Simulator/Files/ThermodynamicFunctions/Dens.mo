within Simulator.Files.ThermodynamicFunctions;

  function Dens "Molar density of a pure component: liquid below its critical temperature, ideal gas above it"
    //This function is developed by swaroop katta
    //this function calculates density of pure componets as a function of temperature using chemsep database.
    extends Modelica.Icons.Function;
    input Real LiqDen[6], Tc, T, P;
    output Real rho(unit = "mol/m3") "Molar density";
  algorithm
    if T < Tc then
      rho := Simulator.Files.ThermodynamicFunctions.LiquidDensity(LiqDen, Tc, T);
    else
      rho := P / (Modelica.Constants.R * T);
    end if;
    annotation(
      Documentation(info = "<html><head></head><body><p>Below the critical temperature this is the density of the liquid, also for a vapour; at the critical temperature it jumps to the ideal gas density. For the density of a liquid that may contain dissolved gas use <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.LiquidDensity\">LiquidDensity</a>.</p></body></html>"));
  end Dens;
