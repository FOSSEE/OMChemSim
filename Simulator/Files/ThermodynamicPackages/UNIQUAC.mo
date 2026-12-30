within Simulator.Files.ThermodynamicPackages;

model UNIQUAC "UNIQUAC activity coefficient property package"
  //  Modified Raoult's law, K_i = gamma_i Psat_i / P, with gamma from the UNIQUAC equation
  //  and an ideal vapour. One liquid phase only.
  import Simulator.Files.ThermodynamicFunctions.*;
  parameter Integer Nc "Number of components";
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
  parameter Real a[Nc, Nc] = Simulator.Files.ThermodynamicFunctions.BIPUNIQUAC(Nc, C.CAS) "Interaction parameters a_ij (cal/mol)";
  parameter Real R[Nc] = C.UniquacR "Volume parameters";
  parameter Real Q[Nc] = C.UniquacQ "Surface area parameters";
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
  Real xliqdew_c[Nc] "Liquid in equilibrium with the vapour x_pc[1, :] at its dew point";
equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  retrograde = false;
  for i in 1:Nc loop
    Pvap_c[i] = Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
  end for;
//Without liquid (x_pc[2, :] = 0) the function uses the feed composition: gma_c stays defined
  gma_c = gammaUNIQUAC(Nc, a, R, Q, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  gmabubl_c = gammaUNIQUAC(Nc, a, R, Q, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
//Dew point by a search inside a function, which needs no start values from the stream
  (gmadew_c, xliqdew_c) = GammaPhi.dewPoint(GammaPhi.Model.UNIQUAC, Nc, a, zeros(Nc, Nc), R, Q, {x_pc[1, i] for i in 1:Nc}, Pvap_c, T);
  philiqbubl_c = ones(Nc);
  phivapdew_c = ones(Nc);
//Flash at T and P inside a function: K_c depends on the feed composition, T and P only
  K_c = GammaPhi.flash(GammaPhi.Model.UNIQUAC, Nc, a, zeros(Nc, Nc), R, Q, {x_pc[1, i] for i in 1:Nc}, Pvap_c, T, P, Pbubl, gmabubl_c, Pdew, gmadew_c);
  Cpres_p = zeros(3);
  Hres_p = zeros(3);
  Sres_p = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body><p>UNIQUAC activity coefficient model with an ideal vapour (modified Raoult's law):</p><p>K<sub>i</sub> = &gamma;<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P</p><p>The activity coefficients are calculated by <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.gammaUNIQUAC\">gammaUNIQUAC</a>, the dew point and the flash in <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.GammaPhi\">GammaPhi</a>. The interaction parameters come from <a href=\"modelica://Simulator.Files.ThermodynamicFunctions.BIPUNIQUAC\">BIPUNIQUAC</a>, the parameters R and Q from the component data. Pairs that are not listed are treated as ideal in the residual part (a<sub>ij</sub> = 0). A split into two liquid phases is not calculated. Enthalpy, entropy and heat capacity are ideal (no residual terms).</p></body></html>"));
end UNIQUAC;
