within OMChemSim.BinaryPhaseEnvelope;

package UNIQUAC "Binary phase envelopes (Txy, Pxy) with the UNIQUAC activity coefficient model"
  extends Modelica.Icons.ExamplesPackage;
  //==============================================================================================================

  function Gamma "UNIQUAC activity coefficients of two components at all points of an envelope"
  extends Modelica.Icons.Function;
  input Integer Choice "Enter if choice of VLE curve is Pxy or Txy";
    //Note : Choice = 1 = P-x-y-Envelope
    //       Choice = 2 = T-x-y-Envelope
    input Integer N "Number of data points", NOC "Total number of components";
    input Real z1[N + 1], z2[N + 1];
    input Real R[NOC], Q[NOC];
    input Real tow[NOC, NOC];
    input Real towk[N + 1, NOC, NOC];
    //Activity coefficients
    output Real gammaBubl1[N + 1], gammaBubl2[N + 1];
  protected
    //Intermediate parameters used to calculate the Combinatorial and Residual contribution"
    parameter Real Z = 10 "Compresseblity Factor";
    parameter Real R_gas = 1.98721 "Gas Constant";
    Real r_bubl[N + 1], q_bubl[N + 1];
    Real teta1_bubl[N + 1], teta2_bubl[N + 1];
    Real S1_bubl[N + 1], S2_bubl[N + 1];
    Real sum1_bubl[N + 1], sum2_bubl[N + 1];
    //Residual contribution term of Activity coefficient
    Real gammar1_bubl[N + 1], gammar2_bubl[N + 1];
    //Cobinatorial contribution term of Activity coefficient
    Real gammac1_bubl[N + 1], gammac2_bubl[N + 1];
    //Empherical Parameter at different temperatures
    Real toww[N, NOC, NOC];
    //=========================================================================================
  algorithm
    for i in 1:N + 1 loop
      r_bubl[i] := z1[i] * R[1] + z2[i] * R[2];
      q_bubl[i] := z1[i] * Q[1] + z2[i] * Q[2];
    end for;
    if Choice == 1 then
      for i in 1:N + 1 loop
        teta1_bubl[i] := z1[i] * Q[1] * (1 / q_bubl[i]);
        teta2_bubl[i] := z2[i] * Q[2] * (1 / q_bubl[i]);
        S1_bubl[i] := teta1_bubl[i] * tow[1, 1] + teta2_bubl[i] * tow[2, 1];
        S2_bubl[i] := teta1_bubl[i] * tow[1, 2] + teta2_bubl[i] * tow[2, 2];
        sum1_bubl[i] := teta1_bubl[i] * (tow[1, 1] / S1_bubl[i]) + teta2_bubl[i] * (tow[1, 2] / S2_bubl[i]);
        sum2_bubl[i] := teta1_bubl[i] * (tow[2, 1] / S1_bubl[i]) + teta2_bubl[i] * (tow[2, 2] / S2_bubl[i]);
        gammar1_bubl[i] := exp(Q[1] * (1 - log(S1_bubl[i]) - sum1_bubl[i]));
        gammar2_bubl[i] := exp(Q[2] * (1 - log(S2_bubl[i]) - sum2_bubl[i]));
        gammac1_bubl[i] := exp(1 - R[1] / r_bubl[i] + log(R[1] / r_bubl[i]) + (-Z / 2 * Q[1] * (1 - R[1] / r_bubl[i] / (Q[1] / q_bubl[i]) + log(R[1] / r_bubl[i] / (Q[1] / q_bubl[i])))));
        gammac2_bubl[i] := exp(1 - R[2] / r_bubl[i] + log(R[2] / r_bubl[i]) + (-Z / 2 * Q[2] * (1 - R[2] / r_bubl[i] / (Q[2] / q_bubl[i]) + log(R[2] / r_bubl[i] / (Q[2] / q_bubl[i])))));
        gammaBubl1[i] := exp(log(gammac1_bubl[i]) + log(gammar1_bubl[i]));
        gammaBubl2[i] := exp(log(gammac2_bubl[i]) + log(gammar2_bubl[i]));
      end for;
    else
      for i in 1:N + 1 loop
        teta1_bubl[i] := z1[i] * Q[1] * (1 / q_bubl[i]);
        teta2_bubl[i] := z2[i] * Q[2] * (1 / q_bubl[i]);
        S1_bubl[i] := teta1_bubl[i] * towk[i, 1, 1] + teta2_bubl[i] * towk[i, 2, 1];
        S2_bubl[i] := teta1_bubl[i] * towk[i, 1, 2] + teta2_bubl[i] * towk[i, 2, 2];
        sum1_bubl[i] := teta1_bubl[i] * (towk[i, 1, 1] / S1_bubl[i]) + teta2_bubl[i] * (towk[i, 1, 2] / S2_bubl[i]);
        sum2_bubl[i] := teta1_bubl[i] * (towk[i, 2, 1] / S1_bubl[i]) + teta2_bubl[i] * (towk[i, 2, 2] / S2_bubl[i]);
        gammar1_bubl[i] := exp(Q[1] * (1 - log(S1_bubl[i]) - sum1_bubl[i]));
        gammar2_bubl[i] := exp(Q[2] * (1 - log(S2_bubl[i]) - sum2_bubl[i]));
        gammac1_bubl[i] := exp(1 - R[1] / r_bubl[i] + log(R[1] / r_bubl[i]) + (-Z / 2 * Q[1] * (1 - R[1] / r_bubl[i] / (Q[1] / q_bubl[i]) + log(R[1] / r_bubl[i] / (Q[1] / q_bubl[i])))));
        gammac2_bubl[i] := exp(1 - R[2] / r_bubl[i] + log(R[2] / r_bubl[i]) + (-Z / 2 * Q[2] * (1 - R[2] / r_bubl[i] / (Q[2] / q_bubl[i]) + log(R[2] / r_bubl[i] / (Q[2] / q_bubl[i])))));
        gammaBubl1[i] := exp(log(gammac1_bubl[i]) + log(gammar1_bubl[i]));
        gammaBubl2[i] := exp(log(gammac2_bubl[i]) + log(gammar2_bubl[i]));
      end for;
    end if;
//Calculation of Activity coefficients at different pressures( P-x-y calculation routine)
//Calculation of residual contribution term of activity coefficient
//Calculation of combinatorial term of activity coefficient
//Calculation of activity coefficients at different temperatures (T-x-y calculation routine)
//Calculation of residual contribution term of activity coefficient
//Calculation of combinatorial term of activity coefficient
    annotation(
      Documentation(info = "<html><head></head><body><p>UNIQUAC activity coefficients of both components at all N + 1 points, as the product of the combinatorial part (size and shape, from R and Q) and the residual part (interactions, from tow).</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th>Choice</th><th>Interaction terms used</th></tr><tr><td>1</td><td>Pxy: tow[i, j], the same at all points</td></tr><tr><td>2</td><td>Txy: towk[point, i, j], because the temperature changes from point to point</td></tr></table></body></html>"));
  end Gamma;

  //================================================================================================
  //Binary Phase Envelope
  //Envelope Type : P-x-y
  //Thermodynamic-Model : UNIQUAC
  //Nature of System    : Azeotropic System
  //========================================================================================

  model Pxy "Bubble and dew pressures at constant temperature"
    extends Modelica.Icons.Example;
    //Libraries
    import OMChemSim.*;
    //Extension of Chemsep Database
    import data = OMChemSim.Files.ChemsepDatabase;
    //Parameter Section
    //Selection of compounds
    parameter data.Water wat;
    parameter data.Ethanol eth;
    //Instantiation of selected compounds
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties comp[NOC] = {wat, eth};
    parameter Integer NOC = 2 "Number of components";
    parameter Integer Choice = 1 "System choice of Txy or Pxy";
    parameter Real T(unit = "K") = 315 "System Temperature";
    //Empherical parameter (towk) at different temperatures
    //Note : The below value will be active only in the T-x-y phase envelope routine
    Real towk[N + 1, NOC, NOC];
    parameter Integer N = 40 "Number of points of data generation";
    Real delta "Increment step";
    parameter Real a[NOC, NOC] = OMChemSim.Files.ThermodynamicFunctions.BIPUNIQUAC(NOC, comp.CAS) "Interaction Parameters";
    //UNIQUAC parameters instantiated from Chemsep Database
    parameter Real R[NOC] = comp.UniquacR;
    parameter Real Q[NOC] = comp.UniquacQ;
    //Variable Section
    //Empherical Parameter (tow) at the system temperature
    Real tow[NOC, NOC];
    //Mole Fractions (x-axis) of the P-x-y plot
    Real z1[N + 1], z2[N + 1];
    //Activity coefficients at different Pressures
    Real gammaBubl1[N + 1], gammaBubl2[N + 1];
    //Bubble Pressure
    Real P[N + 1](each unit = "Pa", each start = 776454);
    Real x1[N + 1](each unit = "1") "Liquid mole fraction of component 1";
    Real Pbubl[N + 1](each unit = "Pa") "Bubble pressure of the liquid x1 (bubble curve: x1, Pbubl)";
    Real Pdew[N + 1](each unit = "Pa") "Dew pressure of the vapour y1, equal to the bubble pressure of x1";
    //Distribution coefficient
    Real K1[N + 1];
    //Vapour Phase Mole Fraction
    Real y1[N + 1](each start = 0.5), y2[N + 1](each start = 0.5);
    //Vapour Pressure at the chosen temperature
    Real Psat[NOC](each unit = "Pa") "Vapour Pressure";
    //=========================================================================================
    //Equation Section
  equation
//Calculation of Vapour Pressure at the input temperature
//Thermodynamic Function Psat is instantiated from OMChemSim Package
    for i in 1:NOC loop
      Psat[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(comp[i].VP, T);
    end for;
//Calculation of increment step for the total number of points
    delta = 1 / N;
//Empherical parameter (towk) is assigned to 1 for P-x-y mode of operation
    for k in 1:N + 1 loop
      for i in 1:NOC loop
        for j in 1:NOC loop
          towk[k, i, j] = 1;
        end for;
      end for;
    end for;
//Calculation of Empherical parameter (tow) at the system temperature
    tow = OMChemSim.Files.ThermodynamicFunctions.TowUNIQUAC(NOC, a, T);
//Generation of mole fraction from 0 to 1 in steps of "delta"
    z1[1] = 0;
    for i in 2:N + 1 loop
      z1[i] = z1[i - 1] + delta;
    end for;
    for i in 1:N + 1 loop
      z2[i] = 1 - z1[i];
    end for;
//Calculation of Activity coefficients at different conditions using the function "Gamma_UNIQUAC"
    (gammaBubl1, gammaBubl2) = BinaryPhaseEnvelope.UNIQUAC.Gamma(Choice, N, NOC, z1, z2, R, Q, tow, towk);
//Bubble point calculation
    for i in 1:N + 1 loop
      P[i] = gammaBubl1[i] * z1[i] * OMChemSim.Files.ThermodynamicFunctions.Psat(comp[1].VP, T) + gammaBubl2[i] * z2[i] * OMChemSim.Files.ThermodynamicFunctions.Psat(comp[2].VP, T);
    end for;
//Phase Equlibria
    for i in 1:N + 1 loop
      K1[i] = gammaBubl1[i] * (Psat[1] / P[i]);
      y1[i] = K1[i] * z1[i];
      y2[i] = 1 - y1[i];
      x1[i] = z1[i];
      Pbubl[i] = P[i];
      Pdew[i] = P[i];
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew pressures of water and ethanol at constant temperature, 315 K by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Pbubl</code> over <code>x1</code> and <code>Pdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>T</code> or <code>comp</code>.</p></body></html>"));
  end Pxy;

  //=====================================================================================================

  model Txy "Bubble and dew temperatures at constant pressure"
    extends Modelica.Icons.Example;
    //Libraries
    import OMChemSim.*;
    //Extension of Chemsep database
    import data = OMChemSim.Files.ChemsepDatabase;
    //Parameter Section
    //Selection of compounds
    parameter data.Water wat;
    parameter data.Ethanol eth;
    //Instantiation of selected compounds
    parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties comp[NOC] = {wat, eth};
    parameter Integer Choice = 2 "System choice of Txy or Pxy";
    parameter Integer NOC = 2 "Number of components";
    parameter Real P(unit = "Pa") = 101325 "System Pressure";
    parameter Integer N = 40 "Number of points of data generation";
    //UNIQUAC Parameters
    parameter Real R[NOC] = comp.UniquacR;
    parameter Real Q[NOC] = comp.UniquacQ;
    parameter Real a[NOC, NOC] = OMChemSim.Files.ThermodynamicFunctions.BIPUNIQUAC(NOC, comp.CAS) "Interaction temperatures";
    //Variable Section
    Real delta "Increment step";
    //Empherical parameter (towk) at different temperatures
    //Note : The below value will be active only in the T-x-y phase envelope routine
    Real towk[N + 1, NOC, NOC];
    //Empherical Parameter (tow) at the system temperature
    //Note : The below value will be active only in the P-x-y phase envelope routine
    Real tow[NOC, NOC];
    //Mole Fractions (x-axis) of the T-x-y plot
    Real z1[N + 1], z2[N + 1];
    //Bubble Temperature
    Real T[N + 1](each unit = "K", each start = 300);
    Real x1[N + 1](each unit = "1") "Liquid mole fraction of component 1";
    Real Tbubl[N + 1](each unit = "K") "Bubble temperature of the liquid x1 (bubble curve: x1, Tbubl)";
    Real Tdew[N + 1](each unit = "K") "Dew temperature of the vapour y1, equal to the bubble temperature of x1";
    //Distribution coefficient
    Real K1[N + 1];
    //Vapour Phase Mole Fraction
    Real y1[N + 1](each start = 0.5), y2[N + 1](each start = 0.5);
    //Vapour Pressure at the chosen temperature range
    Real Psat[N + 1, 1](each unit = "Pa");
    //Activity coefficients at different Temperatures
    Real gammaBubl1[N + 1], gammaBubl2[N + 1];
    //Gas constant
    parameter Real R_gas = 1.98721;
    //=======================================================================================================
    //Equation Section
  equation
//Calculation of increment step for the total number of points
    delta = 1 / N;
//Empherical parameter (towk) is calculated at different temperatures in the T-x-y mode of operation
    for k in 1:N + 1 loop
      for i in 1:NOC loop
        for j in 1:NOC loop
          towk[k, i, j] = exp(-a[i, j] / (R_gas * T[k]));
        end for;
      end for;
    end for;
//Empherical parameter (tow) is assigned to 1 for T-x-y mode of operation
    for i in 1:NOC loop
      for j in 1:NOC loop
        tow[i, j] = 1;
      end for;
    end for;
//Generation of mole fraction from 0 to 1 in steps of "delta"
    z1[1] = 0;
    for i in 2:N + 1 loop
      z1[i] = z1[i - 1] + delta;
    end for;
    for i in 1:N + 1 loop
      z2[i] = 1 - z1[i];
    end for;
//Calculation of Activity coefficients at different conditions using the function "Gamma_UNIQUAC"
    (gammaBubl1, gammaBubl2) = BinaryPhaseEnvelope.UNIQUAC.Gamma(Choice, N, NOC, z1, z2, R, Q, tow, towk);
//Bubble point calculation
    for i in 1:N + 1 loop
      P = gammaBubl1[i] * z1[i] * OMChemSim.Files.ThermodynamicFunctions.Psat(comp[1].VP, T[i]) + gammaBubl2[i] * z2[i] * OMChemSim.Files.ThermodynamicFunctions.Psat(comp[2].VP, T[i]);
    end for;
//Phase Equilibria
    for i in 1:N + 1 loop
      K1[i] = gammaBubl1[i] * (Psat[i, 1] / P);
      y1[i] = K1[i] * z1[i];
      y2[i] = 1 - y1[i];
      x1[i] = z1[i];
      Tbubl[i] = T[i];
      Tdew[i] = T[i];
    end for;
//Calculation of vapour pressures at different temperatures
    for i in 1:N + 1 loop
      Psat[i, 1] = OMChemSim.Files.ThermodynamicFunctions.Psat(comp[1].VP, T[i]);
    end for;
    annotation(
      experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5),
      Documentation(info = "<html><head></head><body><p>Bubble and dew temperatures of water and ethanol at constant pressure, 101325 Pa by default.</p><p>To plot it in OMEdit, open a <b>New Array Parametric Plot Window</b>. Plot <code>Tbubl</code> over <code>x1</code> and <code>Tdew</code> over <code>y1</code>.</p><p>For other conditions or components, extend this model and give <code>P</code> or <code>comp</code>.</p></body></html>"));
  end Txy;

  //================================================================================================
  //==============================================================================================================
  //================================================================================================================
  annotation(
    Documentation(info = "<html><head></head><body><p>Txy and Pxy diagrams of water/ethanol with the UNIQUAC activity coefficient model and an ideal vapour. Each point is a bubble point of the liquid x1: y<sub>i</sub> = &gamma;<sub>i</sub> x<sub>i</sub> P<sub>i</sub><sup>sat</sup> / P, &Sigma;y = 1. The interaction parameters come from <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.BIPUNIQUAC\">BIPUNIQUAC</a>, and the volume and surface area of the molecules from the component database.</p></body></html>"));
end UNIQUAC;