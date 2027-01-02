package OwnPackageChecks "Property packages written by a user"
  import data = OMChemSim.Files.ChemsepDatabase;

  partial model OwnPackage "Raoult's law, with Nc declared without a start value"
    import OMChemSim.Files.ThermodynamicFunctions.*;
    parameter Integer Nc "Number of components";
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
  end OwnPackage;

  model MS
    extends OMChemSim.Streams.MaterialStream;
    extends OwnPackage;
  end MS;

  model MSPackageFirst
    extends OwnPackage;
    extends OMChemSim.Streams.MaterialStream;
  end MSPackageFirst;

  model MSRaoult
    extends OMChemSim.Streams.MaterialStream;
    extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
  end MSRaoult;

  model Flash
    extends OMChemSim.UnitOperations.Flash;
    extends OwnPackage;
  end Flash;

  model StreamAndFlash "The same results as with the package of the library"
    extends Modelica.Icons.Example;
    parameter data.Water c1;
    parameter data.Methanol c2;
    parameter data.Ethanol c3;
    parameter data.GeneralProperties C[3] = {c1, c2, c3};
    MS S1(Nc = 3, C = C, IsFeed = true, T_feed = 357, P_feed = 101325, F_feed = 10, z_feed = {0.5, 0.3, 0.2});
    MSPackageFirst S2(Nc = 3, C = C, IsFeed = true, T_feed = 357, P_feed = 101325, F_feed = 10, z_feed = {0.5, 0.3, 0.2});
    MSRaoult S3(Nc = 3, C = C, IsFeed = true, T_feed = 357, P_feed = 101325, F_feed = 10, z_feed = {0.5, 0.3, 0.2});
    Flash B1(Nc = 3, C = C);
    MS Liquid(Nc = 3, C = C), Vapour(Nc = 3, C = C);
  equation
    connect(S1.Out, B1.In);
    connect(B1.Out2, Liquid.In);
    connect(B1.Out1, Vapour.In);
    assert(S3.xvap > 0.01 and S3.xvap < 0.99, "The feed must have two phases");
    assert(abs(S1.xvap - S3.xvap) < 1e-6 and abs(S2.xvap - S3.xvap) < 1e-6, "Vapour fraction " + String(S1.xvap) + " and " + String(S2.xvap) + ", expected " + String(S3.xvap));
    assert(abs(max(Liquid.F_p[1], Vapour.F_p[1]) - 10 * max(S3.xvap, 1 - S3.xvap)) < 1e-4, "Flows of the flash");
  end StreamAndFlash;
end OwnPackageChecks;
