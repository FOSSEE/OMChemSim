within OMChemSim.Files.ThermodynamicPackages;

  model RaoultsLaw "Raoult's law: ideal liquid mixture and ideal gas"
    import OMChemSim.Files.ThermodynamicFunctions.*;
    parameter Integer Nc(start = 2) "Number of components";
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    Boolean retrograde "Pbubl is an upper dew point: never with this package";
    Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3];
    Real gma_c[Nc], gmabubl_c[Nc], gmadew_c[Nc];
    Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
    Real P(unit = "Pa", min = 0) "Pressure";
    Real T(unit = "K") "Temperature";
  equation
    retrograde = false;
    for i in 1:Nc loop
      gma_c[i] = 1;
      gmabubl_c[i] = 1;
      gmadew_c[i] = 1;
      philiqbubl_c[i] = 1;
      phivapdew_c[i] = 1;
    end for;
    for i in 1:Nc loop
      Pvap_c[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, T);
    end for;
    for j in 1:Nc loop
      K_c[j] = Pvap_c[j] / P;
    end for;
    Cpres_p[:] = zeros(3);
    Hres_p[:] = zeros(3);
    Sres_p[:] = zeros(3);
    annotation(
      Documentation(info = "<html><head></head><body><p>Ideal liquid mixture and ideal gas:</p><p>K<sub>i</sub> = y<sub>i</sub> / x<sub>i</sub> = P<sub>i</sub><sup>sat</sup>(T) / P</p><p>All activity and fugacity coefficients are 1, and the residual heat capacity, enthalpy and entropy are 0. The vapour pressure comes from the ChemSep correlation (<a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.Psat\">Psat</a>).</p><p>Use it at low pressure for similar components, such as benzene and toluene. It cannot show an azeotrope. For polar or very different components use <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.NRTL\">NRTL</a>, <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.Wilson\">Wilson</a> or <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.UNIQUAC\">UNIQUAC</a>, and at high pressure an equation of state such as <a href=\"modelica://OMChemSim.Files.ThermodynamicPackages.PengRobinson\">PengRobinson</a>.</p><p>Extend it together with a stream or a unit operation:</p><pre>model MS
  extends OMChemSim.Streams.MaterialStream;
  extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
end MS;</pre></body></html>"));
  end RaoultsLaw;