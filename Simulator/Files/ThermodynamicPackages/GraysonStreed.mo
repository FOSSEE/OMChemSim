within Simulator.Files.ThermodynamicPackages;

model GraysonStreed "Grayson-Streed (Chao-Seader) property package"
  //====================================================================
  //  K_i = nu_i * gamma_i / phi_i
  //    nu_i    : pure-liquid fugacity coefficient, Grayson-Streed correlation
  //              (special coefficients for hydrogen and methane)
  //    gamma_i : liquid activity coefficient, regular-solution theory
  //    phi_i   : vapour fugacity coefficient, Redlich-Kwong equation of state
  //  The bubble- and dew-point quantities are computed with the same model, so
  //  the phase-region test of the stream agrees with its flash K-values.
  //  Enthalpy, entropy and heat capacity are ideal (residual terms are zero).
  //====================================================================
  import Simulator.Files.ThermodynamicFunctions.*;
  parameter Integer Nc "Number of components";
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc];
  parameter Real W_c[Nc] = C.ChaoSeadAF "Acentric factor for the Chao-Seader correlation (ChemSep)";
  parameter Real SP_c[Nc] = C.ChaoSeadSP "Solubility parameter in (J/m3)^0.5 (ChemSep)";
  parameter Real V_c[Nc](each unit = "cm3/mol") = C.ChaoSeadLV * 1000 "Liquid molar volume (ChemSep, converted from m3/kmol)";
  parameter Real T_c[Nc] = C.Tc;
  parameter Real Pc_c[Nc] = C.Pc;
  parameter Integer Kind_c[Nc] = {if Modelica.Utilities.Strings.isEqual(C[i].CAS, "1333-74-0") then 1 elseif Modelica.Utilities.Strings.isEqual(C[i].CAS, "74-82-8") then 2 else 0 for i in 1:Nc} "Correlation set: 0 general, 1 hydrogen, 2 methane";
  //====================================================================
  //Variables shared with the material stream
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1);
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure";
  Real Pdew(unit = "Pa", min = 0) "dew point pressure";
  Boolean retrograde "Pbubl is an upper dew point: never with this package";
  Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3];
  Real gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  //Internal variables
  Real nu_c[Nc](each start = 1) "Pure-liquid fugacity coefficients at P";
  Real phivap_c[Nc](each start = 1) "Vapour fugacity coefficients at P";
  Real nububl_c[Nc](each start = 1) "Pure-liquid fugacity coefficients at Pbubl";
  Real fliqbubl_c[Nc](each unit = "Pa") "Pure-liquid fugacities at Pbubl";
  Real gmaliqbubl_c[Nc](each start = 1) "Activity coefficients of the feed as a liquid";
  Real yvapbubl_c[Nc](each start = 1 / Nc, each min = 0) "Incipient vapour at the bubble point";
  Real nudew_c[Nc](each start = 1) "Pure-liquid fugacity coefficients at Pdew";
  Real fliqdew_c[Nc](each unit = "Pa") "Pure-liquid fugacities at Pdew";
  Real gmaliqdew_c[Nc](each start = 1, each min = 0) "Activity coefficients of the incipient liquid at the dew point";
  Real xliqdew_c[Nc](each start = 1 / Nc, each min = 0) "Incipient liquid at the dew point";

  function liquidFugacity "Grayson-Streed pure-liquid fugacity coefficient"
    extends Modelica.Icons.Function;
    input Real T, P, Tc, Pc, w;
    input Integer kind "0 general, 1 hydrogen, 2 methane";
    output Real nu "Fugacity coefficient";
    output Real f(unit = "Pa") "Pure-liquid fugacity nu*P, computed without the 1/P singularity";
  protected
    Real Tr = T / Tc, Pr = max(P, 1e-6) / Pc;
    Real A[10], log10nu0, log10nu1;
  algorithm
    if kind == 1 then
      A := {1.50709, 2.74283, -0.0211, 0.00011, 0, 0.008585, 0, 0, 0, 0};
    elseif kind == 2 then
      A := {1.36822, -1.54831, 0, 0.02889, -0.01076, 0.10486, -0.02529, 0, 0, 0};
    else
      A := {2.05135, -2.10889, 0, -0.19396, 0.02282, 0.08852, 0, -0.00872, -0.00353, 0.00203};
    end if;
    log10nu0 := A[1] + A[2] / Tr + A[3] * Tr + A[4] * Tr ^ 2 + A[5] * Tr ^ 3 + (A[6] + A[7] * Tr + A[8] * Tr ^ 2) * Pr + (A[9] + A[10] * Tr) * Pr ^ 2 - log10(Pr);
    log10nu1 := -4.23893 + 8.65808 * Tr - 1.2206 / Tr - 3.15224 * Tr ^ 3 - 0.025 * (Pr - 0.6);
    nu := 10 ^ (log10nu0 + w * log10nu1);
    // f = nu * P: the -log10(Pr) term cancels, so f stays finite as P -> 0
    f := Pc * 10 ^ (log10nu0 + log10(Pr) + w * log10nu1);
  end liquidFugacity;

  function activity "Regular-solution activity coefficients"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real V[Nc] "cm3/mol", SP[Nc] "(J/m3)^0.5", x[Nc], xfallback[Nc], T;
    output Real gma[Nc];
  protected
    Real xn[Nc], SPmix;
  algorithm
    // An absent phase has x = 0: use the fallback composition so that the
    // (unused) coefficients stay well defined.
    xn := if sum(x) > 1e-12 then x / sum(x) else xfallback / sum(xfallback);
    SPmix := sum(xn .* V .* SP) / sum(xn .* V);
    for i in 1:Nc loop
      gma[i] := exp(V[i] * (SP[i] - SPmix) ^ 2 / (8.31447e6 * T));
    end for;
  end activity;

  function vapourFugacity "Redlich-Kwong vapour fugacity coefficients"
    extends Modelica.Icons.Function;
    input Integer Nc;
    input Real Tc[Nc], Pc[Nc], y[Nc], yfallback[Nc], T, P;
    output Real phi[Nc];
  protected
    constant Real R = 8.314;
    Real yn[Nc], a[Nc], b[Nc], am, bm, A, B, Z, Zroots[3, 2];
  algorithm
    yn := if sum(y) > 1e-12 then y / sum(y) else yfallback / sum(yfallback);
    for i in 1:Nc loop
      a[i] := 0.42748 * R ^ 2 * Tc[i] ^ 2.5 / (Pc[i] * T ^ 0.5);
      b[i] := 0.08664 * R * Tc[i] / Pc[i];
    end for;
    am := sum(yn .* sqrt(a)) ^ 2;
    bm := sum(yn .* b);
    A := am * max(P, 1e-6) / (R * T) ^ 2;
    B := bm * max(P, 1e-6) / (R * T);
    // Vapour: largest real root of Z^3 - Z^2 + (A - B - B^2) Z - A B = 0
    Zroots := Modelica.Math.Polynomials.roots({1, -1, A - B - B ^ 2, -A * B});
    Z := -1;
    for k in 1:3 loop
      if abs(Zroots[k, 2]) <= 1e-9 * max(1, abs(Zroots[k, 1])) and Zroots[k, 1] > Z then
        Z := Zroots[k, 1];
      end if;
    end for;
    if Z <= B then
      Z := 1 + B; // no physical root (only during solver iterations): ideal-gas-like value
    end if;
    for i in 1:Nc loop
      phi[i] := exp(b[i] / bm * (Z - 1) - log(Z - B) + A / B * (b[i] / bm - 2 * sqrt(a[i] / am)) * log(1 + B / Z));
    end for;
  end vapourFugacity;

equation
//Compositions are passed to functions element by element, {x_pc[1, i] for i in 1:Nc}, not as x_pc[1, :].
//In an array of components (the trays of a column) OpenModelica 1.27 reads such a slice from the wrong
//memory when the elements are not stored next to each other, and the result is silently wrong.
  retrograde = false;
  for i in 1:Nc loop
    Pvap_c[i] = Simulator.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
  end for;
//Flash at T and P
  gma_c = activity(Nc, V_c, SP_c, {x_pc[2, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  phivap_c = vapourFugacity(Nc, T_c, Pc_c, {x_pc[3, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T, P);
  for i in 1:Nc loop
    nu_c[i] = liquidFugacity(T, P, T_c[i], Pc_c[i], W_c[i], Kind_c[i]);
    K_c[i] = nu_c[i] * gma_c[i] / phivap_c[i];
  end for;
//Bubble point: the feed is the liquid; sum(K z) = 1 at Pbubl.
//The stream computes Pbubl = sum(gmabubl_c z Psat / philiqbubl_c).
  gmaliqbubl_c = activity(Nc, V_c, SP_c, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T);
  philiqbubl_c = vapourFugacity(Nc, T_c, Pc_c, yvapbubl_c, {x_pc[1, i] for i in 1:Nc}, T, Pbubl);
  for i in 1:Nc loop
    (nububl_c[i], fliqbubl_c[i]) = liquidFugacity(T, Pbubl, T_c[i], Pc_c[i], W_c[i], Kind_c[i]);
    yvapbubl_c[i] = nububl_c[i] * gmaliqbubl_c[i] / philiqbubl_c[i] * x_pc[1, i];
    gmabubl_c[i] = fliqbubl_c[i] * gmaliqbubl_c[i] / Pvap_c[i];
  end for;
//Dew point: the feed is the vapour; sum(z / K) = 1 at Pdew.
//The stream computes Pdew = 1 / sum(z phivapdew_c / (gmadew_c Psat)).
  phivapdew_c = vapourFugacity(Nc, T_c, Pc_c, {x_pc[1, i] for i in 1:Nc}, {x_pc[1, i] for i in 1:Nc}, T, Pdew);
  gmaliqdew_c = activity(Nc, V_c, SP_c, xliqdew_c, {x_pc[1, i] for i in 1:Nc}, T);
  for i in 1:Nc loop
    (nudew_c[i], fliqdew_c[i]) = liquidFugacity(T, Pdew, T_c[i], Pc_c[i], W_c[i], Kind_c[i]);
    xliqdew_c[i] = x_pc[1, i] * phivapdew_c[i] / (nudew_c[i] * gmaliqdew_c[i]);
    gmadew_c[i] = fliqdew_c[i] * gmaliqdew_c[i] / Pvap_c[i];
  end for;
  Cpres_p[:] = zeros(3);
  Hres_p[:] = zeros(3);
  Sres_p[:] = zeros(3);
  annotation(
    Documentation(info = "<html><head></head><body>
<p>Grayson-Streed (Chao-Seader) property package: K<sub>i</sub> = &nu;<sub>i</sub>&middot;&gamma;<sub>i</sub>/&phi;<sub>i</sub>.</p>
<ul>
<li>&nu;<sub>i</sub>: pure-liquid fugacity coefficient from the Grayson-Streed correlation, with its own coefficients for hydrogen (CAS 1333-74-0) and methane (CAS 74-82-8).</li>
<li>&gamma;<sub>i</sub>: regular-solution activity coefficient, ln&gamma;<sub>i</sub> = V<sub>i</sub>(&delta;<sub>i</sub> &minus; &delta;&#772;)<sup>2</sup>/(RT), &delta;&#772; the volume-fraction average.</li>
<li>&phi;<sub>i</sub>: vapour fugacity coefficient from the Redlich-Kwong equation of state.</li>
</ul>
<p>The acentric factor, solubility parameter and liquid volume default to the ChemSep Chao-Seader data (ChaoSeadAF, ChaoSeadSP in (J/m<sup>3</sup>)<sup>0.5</sup>, ChaoSeadLV); W_c, SP_c and V_c (cm<sup>3</sup>/mol) can be overridden.</p>
<p>Bubble- and dew-point pressures are solved with the same model, so the phase-region test agrees with the flash. Enthalpy, entropy and heat capacity are ideal (no residual terms).</p>
</body></html>"));
end GraysonStreed;
