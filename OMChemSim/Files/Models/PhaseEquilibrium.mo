within OMChemSim.Files.Models;

partial model PhaseEquilibrium "Variables shared with the thermodynamic package, and the bubble and dew pressures of a mixture"
  //A thermodynamic package (OMChemSim.Files.ThermodynamicPackages) is extended alongside this model and
  //supplies the equations for the package variables below from T, P and x_pc.
  //Extend the stream or unit operation BEFORE the thermodynamic package: the package declares T, P,
  //x_pc and its own variables again without start values, and the first declaration is the one kept,
  //so with the package first all the start values (the initial guesses) are lost.
  //Start values depend on the model, so they are given in its extends clause, e.g.
  //  extends OMChemSim.Files.Models.PhaseEquilibrium(T(start = Tg), P(start = Pg), Pbubl(start = Pmin), Pdew(start = Pmax));
  parameter Integer Nc(start = 2) "Number of components";
  parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  //Thermodynamic package variables
  Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3];
  Real gma_c[Nc], gmabubl_c[Nc](each start = 1), gmadew_c[Nc](each start = 1);
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  Boolean retrograde "true: the upper limit Pbubl of the two-phase region is a dew point, so the single phase at or above it is vapour (false for packages without a critical point)";
  //State at which the package is evaluated
  Real P(unit = "Pa", min = 0) "Pressure";
  Real T(unit = "K") "Temperature";
  Real x_pc[3, Nc](each unit = "1", each min = 0, each max = 1) "Component mole fractions: 1 mixture, 2 liquid, 3 vapour";
  Real Pbubl(unit = "Pa", min = 0) "Bubble point pressure of the mixture x_pc[1, :] at T";
  Real Pdew(unit = "Pa", min = 0) "Dew point pressure of the mixture x_pc[1, :] at T";
equation
//Bubble point: sum(gamma z Psat / phi) = P
  Pbubl = sum(gmabubl_c[:] .* x_pc[1, :] .* Pvap_c[:] ./ philiqbubl_c[:]);
//Dew point: sum(z phi / (gamma Psat)) = 1 / P
  Pdew = 1 / sum(x_pc[1, :] ./ (gmadew_c[:] .* Pvap_c[:]) .* phivapdew_c[:]);
  annotation(
    Documentation(info = "<html><head></head><body><p>Common part of every model that is combined with a thermodynamic package: the variables the package computes (K-values, activity and fugacity coefficients, vapour pressures, residual properties), the temperature, pressure and phase compositions it is evaluated at, and the bubble and dew pressures of the mixture <code>x_pc[1, :]</code>.</p><p>Used by the material stream, the flash models and the column stages, so the bubble and dew point equations are written once. Each model gives its own start values in its extends clause.</p></body></html>"));
end PhaseEquilibrium;
