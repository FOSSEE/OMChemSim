within OMChemSim.Files.ThermodynamicPackages;

model UNIQUAC "UNIQUAC activity coefficient property package"
  //  Modified Raoult's law, K_i = gamma_i Psat_i / P, with gamma from the UNIQUAC equation
  //  and an ideal vapour. One liquid phase only.
  import OMChemSim.Files.ThermodynamicFunctions.*;
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Real a[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPUNIQUAC(Nc, C.CAS) "Interaction parameters a_ij (cal/mol)";
  parameter Real R[Nc] = C.UniquacR "Deprecated, removed in version 3.0: use R_c" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
  parameter Real R_c[Nc] = R "Volume parameters";
  //(not Q: this is the heat duty in the columns, the compressor, the expander and the reactors)
  parameter Real Q_c[Nc] = C.UniquacQ "Surface area parameters";
  parameter Boolean Poynting = false "true: multiply the vapour pressures by the Poynting factors exp(V (P - Psat) / RT)" annotation(
    Evaluate = true,
    choices(checkBox = true));
  final parameter String NoParameters = MissingPairs(Nc, C.name, a) "Pairs without interaction parameters";
  //====================================================================
  //Variables shared with the material stream
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1);
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure";
  Real Pdew(unit = "Pa", min = 0) "Dew point pressure";
  Boolean retrograde "Pbubl is an upper dew point: never with this package";
  Real K_c[Nc], gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  Real Cpres_p[3] "Residual heat capacity", Hres_p[3] "Residual enthalpy", Sres_p[3] "Residual entropy";
  //====================================================================
  Real cpoy_c[Nc](each unit = "1/Pa") "V / RT for the Poynting correction";
  Real Ppoy_c[Nc](each unit = "Pa") "Vapour pressures times the Poynting factors at P";
  Real xliqdew_c[Nc] "Liquid in equilibrium with the vapour x_pc[1, :] at its dew point";
initial equation
//Only a warning: pairs without parameters are common, and their effect can be small
//In an array (the trays of a column) only the first element gives it
  assert(not OMChemSim.Files.OtherFunctions.FirstOfArray(getInstanceName()) or NoParameters == "", "UNIQUAC: no interaction parameters for " + NoParameters + ". For these pairs a = 0 is used, so only the size and shape of the molecules count. Enter values in a if you have them.", AssertionLevel.warning);
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  retrograde = false;
  for i in 1:Nc loop
    Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
  end for;
//Without liquid (x_pc[2, :] = 0) the function uses the feed composition: gma_c stays defined
  gma_c = gammaUNIQUAC(Nc, a, R_c, Q_c, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  gmabubl_c = gammaUNIQUAC(Nc, a, R_c, Q_c, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
//Dew point by a search inside a function, which needs no start values from the stream
  (gmadew_c, xliqdew_c) = GammaPhi.dewPoint(GammaPhi.Model.UNIQUAC, Nc, a, zeros(Nc, Nc), R_c, Q_c, {x_pc[1, i] for i in 1:Nc}, Pvap_c, T, cpoy_c);
//Poynting correction: Pbubl and Pdew are calculated from Psat / philiqbubl_c and Psat / phivapdew_c
  if Poynting then
    cpoy_c = {PoyntingExponent(C[i].LiqDen, C[i].Tc, T) for i in 1:Nc};
    Ppoy_c = Pvap_c .* PoyntingCF(Nc, cpoy_c, Pvap_c, P);
    philiqbubl_c = 1 ./ PoyntingCF(Nc, cpoy_c, Pvap_c, GammaPhi.bubblePressure(Nc, {x_pc[1, i] for i in 1:Nc}, gmabubl_c, Pvap_c, cpoy_c));
    phivapdew_c = 1 ./ PoyntingCF(Nc, cpoy_c, Pvap_c, GammaPhi.dewPressure(Nc, {x_pc[1, i] for i in 1:Nc}, gmadew_c, Pvap_c, cpoy_c));
  else
    cpoy_c = zeros(Nc);
    Ppoy_c = Pvap_c;
    philiqbubl_c = ones(Nc);
    phivapdew_c = ones(Nc);
  end if;
//Flash at T and P inside a function: K_c depends on the feed composition, T and P only
  K_c = GammaPhi.flash(GammaPhi.Model.UNIQUAC, Nc, a, zeros(Nc, Nc), R_c, Q_c, {x_pc[1, i] for i in 1:Nc}, Ppoy_c, T, P, Pbubl, gmabubl_c, Pdew, gmadew_c);
  Cpres_p = zeros(3);
  Hres_p = zeros(3);
  Sres_p = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body><p>UNIQUAC activity coefficient model with an ideal vapour (modified Raoult's law):</p><p>K<sub>i</sub> = &gamma;<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P</p><p>The activity coefficients are calculated by <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.gammaUNIQUAC\">gammaUNIQUAC</a>, the dew point and the flash in <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.GammaPhi\">GammaPhi</a>. The interaction parameters come from <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.BIPUNIQUAC\">BIPUNIQUAC</a>, the parameters R_c and Q_c from the component data. Pairs that are not listed give a warning and are treated as ideal in the residual part (a<sub>ij</sub> = 0). A split into two liquid phases is not calculated. Enthalpy, entropy and heat capacity are ideal (no residual terms).</p><p>With <b>Poynting</b> = true, each vapour pressure is multiplied by the Poynting factor exp(V<sub>i</sub>(P - P<sub>i</sub><sup>sat</sup>)/RT). Set it in every model that extends the package, for example <font face=\"Courier New\">extends OMChemSim.Files.ThermodynamicPackages.UNIQUAC(Poynting = true)</font>. It is off by default: its effect is small at low pressure, and the vapour is taken as ideal, which is normally the larger error. DWSIM applies it by default, with |P - P<sub>i</sub><sup>sat</sup>| (see <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.PoyntingCF\">PoyntingCF</a>).</p></body></html>"));
end UNIQUAC;
