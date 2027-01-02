within OMChemSim.BinaryPhaseEnvelope;
package Wilson "Binary phase envelopes (Txy, Pxy) with the Wilson activity coefficient model"
  extends Modelica.Icons.ExamplesPackage;
  model BubblePoint "Bubble point of a binary liquid: modified Raoult's law with Wilson activity coefficients"
    import OMChemSim.Files.ThermodynamicFunctions.*;
    final parameter Integer Nc = 2;
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc];
    parameter Real A[Nc, Nc] "Interaction parameters (cal/mol)";
    parameter Real V[Nc](each unit = "m3/mol") "Liquid molar volumes";
    parameter Real x1 "Mole fraction of component 1 in the liquid";
    Real T(unit = "K") "Temperature";
    Real P(unit = "Pa") "Pressure";
    Real x[Nc] "Liquid mole fractions";
    Real y[Nc] "Vapour mole fractions";
    Real gma[Nc] "Activity coefficients";
  equation
    x = {x1, 1 - x1};
    gma = gammaWilson(Nc, A, V, x, x, T);
    y = gma .* x .* {Psat(C[i].VP, T) for i in 1:Nc} / P;
    sum(y) = 1;
  end BubblePoint;

  model Txy "Bubble and dew temperatures of ethanol/water at 1 atm"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    parameter Real P(unit = "Pa") = 101325 "System pressure";
    parameter Integer N = 21 "Number of points";
    parameter Real A[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPWilson(Nc, C.CAS) "Interaction parameters (cal/mol)";
    parameter Real V[Nc](each unit = "m3/mol") = {OMChemSim.Files.ThermodynamicFunctions.WilsonVolume(C[i].LiqDen, C[i].Tc, C[i].Pc, C[i].Tb, C[i].AF, C[i].Racketparam) for i in 1:Nc} "Liquid molar volumes";
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of component 1";
    BubblePoint points[N](each C = C, each A = A, each V = V, x1 = x1, each P = P, T(start = {OMChemSim.BinaryPhaseEnvelope.Cubic.RaoultBubbleT(C, {x1[i], 1 - x1[i]}, P) for i in 1:N}));
    Real x[N, Nc] "Liquid mole fractions (bubble curve)";
    Real y[N, Nc] "Vapour mole fractions (dew curve)";
    Real T[N](each unit = "K") "Temperature";
    Real y1[N](each unit = "1") "Vapour mole fraction of component 1 (dew curve: y1, Tdew)";
    Real Tbubl[N](each unit = "K") "Bubble temperature of the liquid x1 (bubble curve: x1, Tbubl)";
    Real Tdew[N](each unit = "K") "Dew temperature of the vapour y1, equal to the bubble temperature of x1";
  equation
    for i in 1:N loop
      x[i, :] = points[i].x;
      y[i, :] = points[i].y;
      T[i] = points[i].T;
      y1[i] = points[i].y[1];
      Tbubl[i] = points[i].T;
      Tdew[i] = points[i].T;
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew temperatures of ethanol and water at constant pressure, 101325 Pa by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Tbubl</code> over <code>x1</code> and <code>Tdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>P</code> or <code>C</code>.</p></body></html>"));
  end Txy;

  model Pxy "Bubble and dew pressures of ethanol/water at 350 K"
    extends Modelica.Icons.Example;
    import data = OMChemSim.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    parameter Real T(unit = "K") = 350 "System temperature";
    parameter Integer N = 21 "Number of points";
    parameter Real A[Nc, Nc] = OMChemSim.Files.ThermodynamicFunctions.BIPWilson(Nc, C.CAS) "Interaction parameters (cal/mol)";
    parameter Real V[Nc](each unit = "m3/mol") = {OMChemSim.Files.ThermodynamicFunctions.WilsonVolume(C[i].LiqDen, C[i].Tc, C[i].Pc, C[i].Tb, C[i].AF, C[i].Racketparam) for i in 1:Nc} "Liquid molar volumes";
    parameter Real x1[N] = {(i - 1) / (N - 1) for i in 1:N} "Liquid mole fraction of component 1";
    BubblePoint points[N](each C = C, each A = A, each V = V, x1 = x1, each T = T, P(start = {x1[i] * OMChemSim.Files.ThermodynamicFunctions.Psat(C[1].VP, T) + (1 - x1[i]) * OMChemSim.Files.ThermodynamicFunctions.Psat(C[2].VP, T) for i in 1:N}));
    Real x[N, Nc] "Liquid mole fractions (bubble curve)";
    Real y[N, Nc] "Vapour mole fractions (dew curve)";
    Real P[N](each unit = "Pa") "Pressure";
    Real y1[N](each unit = "1") "Vapour mole fraction of component 1 (dew curve: y1, Pdew)";
    Real Pbubl[N](each unit = "Pa") "Bubble pressure of the liquid x1 (bubble curve: x1, Pbubl)";
    Real Pdew[N](each unit = "Pa") "Dew pressure of the vapour y1, equal to the bubble pressure of x1";
  equation
    for i in 1:N loop
      x[i, :] = points[i].x;
      y[i, :] = points[i].y;
      P[i] = points[i].P;
      y1[i] = points[i].y[1];
      Pbubl[i] = points[i].P;
      Pdew[i] = points[i].P;
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew pressures of ethanol and water at constant temperature, 350 K by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Pbubl</code> over <code>x1</code> and <code>Pdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>T</code> or <code>C</code>.</p></body></html>"));
  end Pxy;
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of ethanol/water with the Wilson equation (parameters from BIPWilson, volumes at 298.15 K), on the same system and conditions as the <a href=\"modelica://OMChemSim.BinaryPhaseEnvelope.NRTL\">NRTL</a> envelopes so the two can be compared. Each point is a bubble point of the liquid x: y<sub>i</sub> = &gamma;<sub>i</sub>x<sub>i</sub>P<sub>i</sub><sup>sat</sup>/P, &Sigma;y = 1.</p></body></html>"));
end Wilson;
