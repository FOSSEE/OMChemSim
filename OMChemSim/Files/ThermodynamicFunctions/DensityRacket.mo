within OMChemSim.Files.ThermodynamicFunctions;

  function DensityRacket "Liquid density of the components from the Rackett equation"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input Real T;
  input Real P;
  input Real Pc_c[Nc];
  input Real Tc_c[Nc];
  input Real RP_c[Nc];
  input Real AF_c[Nc];
  input Real MW_c[Nc];
  input Real Psat[Nc];
  output Real rho_c[Nc];
protected
  parameter Real R = 83.14;
  Real Tr_c[Nc], Pcbar_c[Nc], temp[Nc], Tcor_c[Nc], a, b, c_c[Nc], d, e_c[Nc], Beta_c[Nc], f, g, h, j, k, RPnew_c[Nc];
algorithm
  for i in 1:Nc loop
    Pcbar_c[i] := Pc_c[i] / 100000;
    Tr_c[i] := T / Tc_c[i];
//  Rackett is undefined above Tc: hold Tr at 0.99 (continuous, unlike the former jump to 0.5)
    Tr_c[i] := min(Tr_c[i], 0.99);
    if RP_c[i] == 0 then
      RPnew_c[i] := 0.29056 - 0.08775 * AF_c[i];
    else
      RPnew_c[i] := RP_c[i];
    end if;
    temp[i] := R * (Tc_c[i] / Pcbar_c[i]) * RPnew_c[i] ^ (1 + (1 - Tr_c[i]) ^ (2 / 7));
    if T < Tc_c[i] then
      a := -9.070217;
      b := 62.45326;
      d := -135.1102;
      f := 4.79594;
      g := 0.250047;
      h := 1.14188;
      j := 0.0861488;
      k := 0.0344483;
      e_c[i] := exp(f + g * AF_c[i] + h * AF_c[i] * AF_c[i]);
      c_c[i] := j + k * AF_c[i];
      Beta_c[i] := Pc_c[i] * ((-1) + a * (1 - Tr_c[i]) ^ (1 / 3) + b * (1 - Tr_c[i]) ^ (2 / 3) + d * (1 - Tr_c[i]) + e_c[i] * (1 - Tr_c[i]) ^ (4 / 3));
//  the compressed-liquid correction holds for a liquid near saturation; far below the vapour pressure
//  (no liquid can exist there) its argument can turn negative: then use the saturated density
      if (Beta_c[i] + P) / (Beta_c[i] + Psat[i]) > 0 then
        Tcor_c[i] := temp[i] * (1 - c_c[i] * log((Beta_c[i] + P) / (Beta_c[i] + Psat[i])));
      else
        Tcor_c[i] := temp[i];
      end if;
      rho_c[i] := 0.001 * MW_c[i] / (Tcor_c[i] * 0.000001);
    else
      rho_c[i] := 0.001 * MW_c[i] / (temp[i] * 0.000001);
    end if;
  end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>Liquid density of each component in kg/m3 from the Rackett equation, with a correction for the pressure:</p><p>V<sup>sat</sup> = (R T<sub>c</sub> / P<sub>c</sub>) Z<sub>RA</sub><sup>1 + (1 - T<sub>r</sub>)<sup>2/7</sup></sup></p><p>V = V<sup>sat</sup> (1 - C ln((B + P) / (B + P<sup>sat</sup>)))</p><p>If a component has no Rackett parameter (RP_c = 0), Z<sub>RA</sub> = 0.29056 - 0.08775 &omega; is used. Above 0.99 of the critical temperature the saturated volume is held constant.</p><p>Pressures are in Pa, temperatures in K and molar masses in kg/kmol.</p></body></html>"));
end DensityRacket;
