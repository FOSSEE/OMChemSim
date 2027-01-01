within Simulator.Files.ThermodynamicFunctions;

  function HVapId "Function to compute the Enthalpy of Ideal Vapor"
    extends Modelica.Icons.Function;
    input Real SH(unit = "J/kmol") "from chemsep database std. Heat of formation";
    input Real VapCp[6] "from chemsep database";
    input Real HOV[6] "from chemsep database";
    input Real Tc "critical temp, from chemsep database";
    input Real T(unit = "K") "Temperature";
    output Real Hvap(unit = "kJ/kmol") "Molar Enthalpy";
  protected
    Integer n = 100;
    Real Cp[n - 1];
  algorithm
    for i in 1:n - 1 loop
      Cp[i] := VapCpId(VapCp, 298.15 + i * (T - 298.15) / n);
    end for;
    Hvap := (T - 298.15) * (VapCpId(VapCp, T) / 2 + sum(Cp[:]) + VapCpId(VapCp, 298.15) / 2) / n;
    annotation(
      Documentation(info = "<html><head></head><body><p>Enthalpy of an ideal gas relative to the ideal gas at 298.15 K: the integral of C<sub>p</sub>dT from 298.15 K to T, calculated with 100 intervals of the trapezoidal rule. The heat of formation SH is not included; SH, HOV and Tc are not used.</p></body></html>"));
  end HVapId;
