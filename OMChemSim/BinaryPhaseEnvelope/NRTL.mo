within OMChemSim.BinaryPhaseEnvelope;

package NRTL "Binary phase envelopes (Txy, Pxy) with the NRTL activity coefficient model"
  extends Modelica.Icons.ExamplesPackage;
  model NRTLmodel "K-values with the NRTL activity coefficients"
    import OMChemSim.Files.ThermodynamicFunctions.*;
    parameter Integer Nc "Number of components";
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    gammaNRTLmodel Gamma(Nc = Nc, C = C, molFrac = x[:], T = T);
    Real gamma[Nc];
    Real x[Nc];
    Real T(start = 300);
    Real P;
    Real K[Nc];
    Real density[Nc], BIPS[Nc, Nc, 2];
  equation
    gamma = Gamma.gamma;
    BIPS = Gamma.BIPS;
    for i in 1:Nc loop
      density[i] = Dens(C[i].LiqDen, C[i].Tc, T, P);
    end for;
    for i in 1:Nc loop
      K[i] = gamma[i] * Psat(C[i].VP, T) / P;
    end for;
    annotation(
      Documentation(info = "<html><head></head><body><p>K-values K<sub>i</sub> = &gamma;<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P of a liquid x with NRTL activity coefficients.</p></body></html>"));
  end NRTLmodel;

  model gammaNRTLmodel "NRTL activity coefficients"
    parameter Integer Nc "Number of components";
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    Real molFrac[Nc], T(start = 300);
    Real gamma[Nc];
    Real tau[Nc, Nc], G[Nc, Nc], alpha[Nc, Nc], A[Nc, Nc], BIPS[Nc, Nc, 2];
    Real sum1[Nc], sum2[Nc];
    constant Real R = 1.98721;
  equation
    A = BIPS[:, :, 1];
    alpha = BIPS[:, :, 2];
    tau = A ./ (R * T);
    for i in 1:Nc loop
      for j in 1:Nc loop
        G[i, j] = exp(-alpha[i, j] * tau[i, j]);
      end for;
    end for;
    for i in 1:Nc loop
      sum1[i] = sum(molFrac[:] .* G[:, i]);
      sum2[i] = sum(molFrac[:] .* tau[:, i] .* G[:, i]);
    end for;
    for i in 1:Nc loop
      log(gamma[i]) = sum(molFrac[:] .* tau[:, i] .* G[:, i]) / sum(molFrac[:] .* G[:, i]) + sum(molFrac[:] .* G[i, :] ./ sum1[:] .* (tau[i, :] .- sum2[:] ./ sum1[:]));
    end for;
    annotation(
      Documentation(info = "<html><head></head><body><p>NRTL activity coefficients of a liquid: ln &gamma;<sub>i</sub> = &Sigma;<sub>j</sub> x<sub>j</sub> &tau;<sub>ji</sub> G<sub>ji</sub> / &Sigma;<sub>k</sub> x<sub>k</sub> G<sub>ki</sub> + &Sigma;<sub>j</sub> x<sub>j</sub> G<sub>ij</sub> / &Sigma;<sub>k</sub> x<sub>k</sub> G<sub>kj</sub> (&tau;<sub>ij</sub> - &Sigma;<sub>m</sub> x<sub>m</sub> &tau;<sub>mj</sub> G<sub>mj</sub> / &Sigma;<sub>k</sub> x<sub>k</sub> G<sub>kj</sub>), with &tau; = A / (R T) and G = exp(-&alpha; &tau;). BIPS[:, :, 1] is A in cal/mol, and BIPS[:, :, 2] is &alpha;.</p></body></html>"));
  end gammaNRTLmodel;

  model base "Bubble point of a liquid with the NRTL model"
    parameter Integer Nc;
    parameter Real BIP[Nc, Nc, 2];
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
    extends NRTLmodel(BIPS = BIP);
    Real P, T(start = 300), gamma[Nc], K[Nc], x[Nc](each start = 0.5), y[Nc];
  equation
    y[:] = K[:] .* x[:];
    sum(x[:]) = 1;
    sum(y[:]) = 1;
    annotation(
      Documentation(info = "<html><head></head><body><p>One point of an envelope: the bubble point of the liquid x, y<sub>i</sub> = K<sub>i</sub> x<sub>i</sub> and &Sigma;y = 1. Give P or T and one mole fraction.</p></body></html>"));
  end base;

  model Txy "Bubble and dew temperatures at constant pressure"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter Real BIP[Nc, Nc, 2] = OMChemSim.Files.ThermodynamicFunctions.BIPNRTL(Nc, C.CAS);
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    parameter Real P(unit = "Pa") = 101325 "System pressure";
    Real x1[41](each unit = "1") "Liquid mole fraction of component 1";
    base points[41](each P = P, each Nc = Nc, each C = C, each BIP = BIP, T(start = {OMChemSim.BinaryPhaseEnvelope.Cubic.RaoultBubbleT(C, {(i - 1) / 40, 1 - (i - 1) / 40}, P) for i in 1:41}));
    Real x[41, Nc], y[41, Nc], T[41];
    Real y1[41](each unit = "1") "Vapour mole fraction of component 1 (dew curve: y1, Tdew)";
    Real Tbubl[41](each unit = "K") "Bubble temperature of the liquid x1 (bubble curve: x1, Tbubl)";
    Real Tdew[41](each unit = "K") "Dew temperature of the vapour y1, equal to the bubble temperature of x1";
  equation
    points[:].x = x;
    points[:].y = y;
    points[:].T = T;
    for i in 1:41 loop
      x[i, 1] = (i - 1) * 0.025;
      x1[i] = x[i, 1];
      y1[i] = points[i].y[1];
      Tbubl[i] = points[i].T;
      Tdew[i] = points[i].T;
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew temperatures of ethanol and water at constant pressure, 101325 Pa by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Tbubl</code> over <code>x1</code> and <code>Tdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>P</code> or <code>C</code>.</p></body></html>"));
  end Txy;

  model Pxy "Bubble and dew pressures at constant temperature"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter Real BIP[Nc, Nc, 2] = OMChemSim.Files.ThermodynamicFunctions.BIPNRTL(Nc, C.CAS);
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    parameter Real T(unit = "K") = 350 "System temperature";
    Real x1[41](each unit = "1") "Liquid mole fraction of component 1";
    base points[41](each T = T, each Nc = Nc, each C = C, each BIP = BIP, P(start = {(i - 1) / 40 * OMChemSim.Files.ThermodynamicFunctions.Psat(C[1].VP, T) + (1 - (i - 1) / 40) * OMChemSim.Files.ThermodynamicFunctions.Psat(C[2].VP, T) for i in 1:41}));
    Real x[41, Nc], y[41, Nc], P[41];
    Real y1[41](each unit = "1") "Vapour mole fraction of component 1 (dew curve: y1, Pdew)";
    Real Pbubl[41](each unit = "Pa") "Bubble pressure of the liquid x1 (bubble curve: x1, Pbubl)";
    Real Pdew[41](each unit = "Pa") "Dew pressure of the vapour y1, equal to the bubble pressure of x1";
  equation
    points[:].x = x;
    points[:].y = y;
    points[:].P = P;
    for i in 1:41 loop
      x[i, 1] = (i - 1) * 0.025;
      x1[i] = x[i, 1];
      y1[i] = points[i].y[1];
      Pbubl[i] = points[i].P;
      Pdew[i] = points[i].P;
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew pressures of ethanol and water at constant temperature, 350 K by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Pbubl</code> over <code>x1</code> and <code>Pdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>T</code> or <code>C</code>.</p></body></html>"));
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of ethanol/water with the NRTL activity coefficient model and an ideal vapour. Each point is a bubble point of the liquid x: y<sub>i</sub> = &gamma;<sub>i</sub> x<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P, &Sigma;y = 1. The interaction parameters come from <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.BIPNRTL\">BIPNRTL</a>.</p></body></html>"));
end NRTL;