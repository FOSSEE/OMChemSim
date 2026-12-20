within Simulator.Files.ThermodynamicFunctions;

function Correlation "ChemSep/DIPPR temperature correlation, selected by the equation number stored with the coefficients"
  extends Modelica.Icons.Function;
  input Real coef[6] "{equation number, A, B, C, D, E} from the ChemSep database";
  input Real T(unit = "K") "Temperature";
  input Real Tc(unit = "K") = 0 "Critical temperature (needed by equation 106)";
  output Real Y "Property in the database units";
protected
  Integer eq = integer(coef[1] + 0.5);
  Real A = coef[2], B = coef[3], C = coef[4], D = coef[5], E = coef[6];
  Real Tr, t;
algorithm
  if eq == 1 then
    Y := A;
  elseif eq == 2 then
    Y := A + B * T;
  elseif eq == 3 then
    Y := A + B * T + C * T ^ 2;
  elseif eq == 4 then
    Y := A + B * T + C * T ^ 2 + D * T ^ 3;
  elseif eq == 10 then
    Y := exp(A - B / (C + T));
  elseif eq == 16 then
    Y := A + exp(B / T + C + D * T + E * T ^ 2);
  elseif eq == 100 then
    Y := A + B * T + C * T ^ 2 + D * T ^ 3 + E * T ^ 4;
  elseif eq == 101 then
    Y := exp(A + B / T + C * log(T) + D .* T .^ E);
  elseif eq == 102 then
    Y := A * T ^ B / (1 + C / T + D / T ^ 2);
  elseif eq == 103 then
    Y := A + B * exp(-C / T ^ D);
  elseif eq == 104 then
    Y := A + B / T + C / T ^ 3 + D / T ^ 8 + E / T ^ 9;
  elseif eq == 105 then
    Y := A / B ^ (1 + (1 - T / C) ^ D);
  elseif eq == 106 then
    assert(Tc > 0, "Correlation: equation 106 needs the critical temperature.");
    Tr := T / Tc;
    Y := A * (1 - Tr) ^ (B + C * Tr + D * Tr ^ 2 + E * Tr ^ 3);
  elseif eq == 107 then
    Y := A + B * (C / T / sinh(C / T)) ^ 2 + D * (E / T / cosh(E / T)) ^ 2;
  elseif eq == 114 then
    assert(Tc > 0, "Correlation: equation 114 needs the critical temperature.");
    t := 1 - T / Tc;
    Y := A ^ 2 / t + B - 2 * A * C * t - A * D * t ^ 2 - C ^ 2 * t ^ 3 / 3 - C * D * t ^ 4 / 2 - D ^ 2 * t ^ 5 / 5;
  elseif eq == 115 then
    Y := exp(A + B / T + C * log(T) + D * T ^ 2 + E / T ^ 2);
  elseif eq == 116 then
    assert(Tc > 0, "Correlation: equation 116 needs the critical temperature.");
    t := 1 - T / Tc;
    Y := A + B * t ^ 0.35 + C * t ^ (2 / 3) + D * t + E * t ^ (4 / 3);
  elseif eq == 0 then
    assert(false, "Correlation: the database has no correlation for this property (equation number 0).");
    Y := 0;
  else
    assert(false, "Correlation: equation number " + String(eq) + " is not implemented.");
    Y := 0;
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Evaluates a ChemSep temperature correlation. coef[1] is the equation number and coef[2:6] are A to E. Implemented forms (T in K, T<sub>r</sub> = T/T<sub>c</sub>):</p><table border=\"1\" cellpadding=\"2\"><tr><td>1</td><td>A</td></tr><tr><td>2</td><td>A + B T</td></tr><tr><td>3</td><td>A + B T + C T<sup>2</sup></td></tr><tr><td>4</td><td>A + B T + C T<sup>2</sup> + D T<sup>3</sup></td></tr><tr><td>10</td><td>exp(A - B/(C + T))</td></tr><tr><td>16</td><td>A + exp(B/T + C + D T + E T<sup>2</sup>)</td></tr><tr><td>100</td><td>A + B T + C T<sup>2</sup> + D T<sup>3</sup> + E T<sup>4</sup></td></tr><tr><td>101</td><td>exp(A + B/T + C ln T + D T<sup>E</sup>)</td></tr><tr><td>102</td><td>A T<sup>B</sup>/(1 + C/T + D/T<sup>2</sup>)</td></tr><tr><td>103</td><td>A + B exp(-C/T<sup>D</sup>)</td></tr><tr><td>104</td><td>A + B/T + C/T<sup>3</sup> + D/T<sup>8</sup> + E/T<sup>9</sup></td></tr><tr><td>105</td><td>A/B<sup>1 + (1 - T/C)<sup>D</sup></sup></td></tr><tr><td>106</td><td>A (1 - T<sub>r</sub>)<sup>B + C T<sub>r</sub> + D T<sub>r</sub><sup>2</sup> + E T<sub>r</sub><sup>3</sup></sup></td></tr><tr><td>114</td><td>A<sup>2</sup>/t + B - 2ACt - ADt<sup>2</sup> - C<sup>2</sup>t<sup>3</sup>/3 - CDt<sup>4</sup>/2 - D<sup>2</sup>t<sup>5</sup>/5, t = 1 - T<sub>r</sub></td></tr><tr><td>115</td><td>exp(A + B/T + C ln T + D T<sup>2</sup> + E/T<sup>2</sup>)</td></tr><tr><td>116</td><td>A + B t<sup>0.35</sup> + C t<sup>2/3</sup> + D t + E t<sup>4/3</sup>, t = 1 - T<sub>r</sub></td></tr><tr><td>107</td><td>A + B [(C/T)/sinh(C/T)]<sup>2</sup> + D [(E/T)/cosh(E/T)]<sup>2</sup></td></tr></table><p>Equation number 0 (no data) and any other number stop the simulation with a message.</p></body></html>"));
end Correlation;
