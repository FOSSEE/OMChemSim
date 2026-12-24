within Simulator.Files.ThermodynamicFunctions;
function VapourFraction "Vapour fraction of a mixture at given K-values, with the phase regions of Files.Models.FlashCore"
  extends Modelica.Icons.Function;
  input Integer Nc "Number of components";
  input Real z[Nc] "Mixture mole fractions";
  input Real K[Nc] "K-values";
  input Real P(unit = "Pa") "Pressure";
  input Real Pbubl(unit = "Pa") "Bubble point pressure of the mixture (an upper dew point if retrograde)";
  input Real Pdew(unit = "Pa") "Dew point pressure of the mixture";
  input Boolean retrograde "true: the single phase at or above Pbubl is vapour";
  output Real xvap(unit = "1") "Vapour fraction";
algorithm
//Same regions and tolerances as FlashCore: saturated mixtures (P within 1e-7 of Pbubl or Pdew) are single-phase
  if P >= Pbubl * (1 - 1e-7) and not retrograde then
    xvap := 0;
  elseif P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) then
    xvap := RachfordRice(Nc, z, K);
  else
    xvap := 1;
  end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>Vapour fraction of a mixture of mole fractions <code>z</code>, given the K-values and the bubble and dew point pressures from a thermodynamic package: 0 at or above the bubble point, 1 at or below the dew point or at or above a retrograde upper dew point, and the root of <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.RachfordRice\">RachfordRice</a> in between. The regions and tolerances are those of <a href=\"modelica://Simulator.Files.Models.FlashCore\">FlashCore</a>.</p><p>The phase compositions then follow explicitly: liquid <code>z/(1 + xvap (K - 1))</code> and vapour <code>K</code> times that. A model that solves its temperature together with the phase split, such as the adiabatic <a href=\"modelica://Simulator.UnitOperations.CSTR\">CSTR</a>, then needs only a few iteration variables (its temperature and conversion, and the liquid composition where the activity coefficients depend on it) instead of every phase composition.</p></body></html>"));
end VapourFraction;
