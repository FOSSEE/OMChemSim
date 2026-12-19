within Simulator.Files.ThermodynamicFunctions;

  function SId "Function to compute Ideal Entropy"
    extends Modelica.Icons.Function;
    import Modelica.Constants.*;
    input Real VapCp[6] "Ideal gas heat capacity coefficients (Chemsep equation 16)";
    input Real HOV[6] "Heat of vaporization coefficients";
    input Real Tb "Normal boiling point (not used)";
    input Real Tc(unit = "K") "Critical temperature";
    input Real T(unit = "K") "Temperature";
    input Real P(unit = "Pa") "Pressure";
    input Real xliq "Mole fraction of the component in the liquid";
    input Real xvap "Mole fraction of the component in the vapour";
    input Real VP[6] "Vapour pressure coefficients";
    output Real Sliq(unit = "kJ/[kmol.K]") "Partial molar entropy in the liquid (0 when xliq <= 0)";
    output Real Svap(unit = "kJ/[kmol.K]") "Partial molar entropy in the vapour (0 when xvap <= 0)";
  protected
    constant Real Tref = 298.15, Pref = 101325;
    constant Real tg[8] = {-0.9602898564975363, -0.7966664774136267, -0.5255324099163290, -0.1834346424956498, 0.1834346424956498, 0.5255324099163290, 0.7966664774136267, 0.9602898564975363} "Gauss-Legendre nodes";
    constant Real wg[8] = {0.1012285362903763, 0.2223810344533745, 0.3137066458778873, 0.3626837833783620, 0.3626837833783620, 0.3137066458778873, 0.2223810344533745, 0.1012285362903763} "Gauss-Legendre weights";
    Real S "Ideal gas entropy change from Tref to T at Pref";
    Real t;
  algorithm
//S = integral of Cp/T from Tref to T (8-point Gauss-Legendre); negative below Tref
    S := 0;
    for k in 1:8 loop
      t := (T + Tref) / 2 + (T - Tref) / 2 * tg[k];
      S := S + wg[k] * Simulator.Files.ThermodynamicFunctions.VapCpId(VapCp, t) / t;
    end for;
    S := S * (T - Tref) / 2;
//Vapour: ideal gas at P, ideal mixing
    Svap := if xvap > 0 then S - R * log(P / Pref) - R * log(xvap) else 0;
//Liquid: ideal gas at the vapour pressure, condensed at T (consistent with HLiqId = HVapId - HV),
//ideal mixing; independent of P. Then mu_vap = mu_liq whenever y*P = x*Psat (Raoult's law).
    Sliq := if xliq > 0 then S - R * log(Simulator.Files.ThermodynamicFunctions.Psat(VP, T) / Pref) - HV(HOV, Tc, T) / T - R * log(xliq) else 0;
    annotation(
      Documentation(info = "<html><head></head><body>Partial molar entropies of a component in ideal liquid and ideal vapour mixtures, relative to the ideal gas at 298.15 K and 101325 Pa.<p>S<sub>vap</sub> = &int;<sub>298.15</sub><sup>T</sup> C<sub>p</sub><sup>ig</sup>/T dT - R ln(P/P<sub>ref</sub>) - R ln y</p><p>S<sub>liq</sub> = &int;<sub>298.15</sub><sup>T</sup> C<sub>p</sub><sup>ig</sup>/T dT - R ln(P<sup>sat</sup>/P<sub>ref</sub>) - &Delta;H<sub>vap</sub>/T - R ln x</p><p>The liquid follows the same path as the liquid enthalpy (ideal gas condensed at its vapour pressure), so the two phases have equal chemical potentials when y P = x P<sup>sat</sup>.</p></body></html>"));
  end SId;
