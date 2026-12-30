within Simulator.Streams;

model MaterialStream "Model representing Material Stream"
  //1 -  Mixture, 2 - Liquid phase, 3 - Gas Phase
  extends Simulator.Files.Icons.MaterialStream;
  import Simulator.Files.*;
  //Thermodynamic package variables, bubble and dew points, phase flows and phase properties
  extends Simulator.Files.Models.PhaseProperties(P(start = Pg), K_c(start = K_guess), T(start = Tg), Pbubl(start = Pmin), Pdew(start = Pmax), x_pc(start = {xguess, xg, yg}), F_p(start = {Fg, Fliqg, Fvapg}), xliq(start = xliqg), xvap(start = xvapg), Cp_p(start = {Hmixg, Hliqg, Hvapg}), H_p(start = {Hmixg, Hliqg, Hvapg}));
  //Feed conditions entered in the dialog
  parameter Boolean IsFeed = false "true: feed stream, with the conditions entered here. false: they come from the connected unit or from equations" annotation(
    Evaluate = true,
    choices(checkBox = true),
    Dialog(tab = "Feed"));
  parameter Simulator.Types.FlashSpec FlashSpec = Simulator.Types.FlashSpec.PT "Which two conditions are given; the third is calculated" annotation(
    Dialog(tab = "Feed", group = "Conditions", enable = IsFeed),
    Evaluate = true);
  parameter Real P_feed(unit = "Pa") = 101325 "Pressure" annotation(
    Dialog(tab = "Feed", group = "Conditions", enable = IsFeed and FlashSpec <> Simulator.Types.FlashSpec.TVF));
  parameter Real T_feed(unit = "K") = 298.15 "Temperature" annotation(
    Dialog(tab = "Feed", group = "Conditions", enable = IsFeed and FlashSpec <> Simulator.Types.FlashSpec.PVF));
  parameter Real xvap_feed(unit = "1") = 0 "Vapour mole fraction: 0 saturated liquid (bubble point), 1 saturated vapour (dew point)" annotation(
    Dialog(tab = "Feed", group = "Conditions", enable = IsFeed and FlashSpec <> Simulator.Types.FlashSpec.PT));
  parameter Simulator.Types.FlowBasis FlowSpec = Simulator.Types.FlowBasis.Molar "Total flow and fractions, or the flow of each component" annotation(
    Dialog(tab = "Feed", group = "Flow", enable = IsFeed),
    Evaluate = true);
  parameter Real F_feed(unit = "mol/s") = 0 "Molar flow" annotation(
    Dialog(tab = "Feed", group = "Flow", enable = IsFeed and FlowSpec == Simulator.Types.FlowBasis.Molar));
  parameter Real Fm_feed(unit = "g/s") = 0 "Mass flow" annotation(
    Dialog(tab = "Feed", group = "Flow", enable = IsFeed and FlowSpec == Simulator.Types.FlowBasis.Mass));
  parameter Real Fc_feed[Nc](each unit = "mol/s") = zeros(Nc) "Molar flow of each component, in the order of C" annotation(
    Dialog(tab = "Feed", group = "Flow", enable = IsFeed and FlowSpec == Simulator.Types.FlowBasis.ComponentMolar));
  parameter Real Fmc_feed[Nc](each unit = "g/s") = zeros(Nc) "Mass flow of each component, in the order of C" annotation(
    Dialog(tab = "Feed", group = "Flow", enable = IsFeed and FlowSpec == Simulator.Types.FlowBasis.ComponentMass));
  parameter Simulator.Types.FractionBasis FractionSpec = Simulator.Types.FractionBasis.Mole "Mole or mass fractions" annotation(
    Dialog(tab = "Feed", group = "Composition (with a total flow)", enable = IsFeed and (FlowSpec == Simulator.Types.FlowBasis.Molar or FlowSpec == Simulator.Types.FlowBasis.Mass)),
    Evaluate = true);
  parameter Real z_feed[Nc](each unit = "1") = zeros(Nc) "Fractions of the components, in the order of C; they must add up to 1" annotation(
    Dialog(tab = "Feed", group = "Composition (with a total flow)", enable = IsFeed and (FlowSpec == Simulator.Types.FlowBasis.Molar or FlowSpec == Simulator.Types.FlowBasis.Mass)));
  final parameter Real x_feed[Nc](each unit = "1") = if not IsFeed then fill(1 / Nc, Nc) elseif FlowSpec == Simulator.Types.FlowBasis.ComponentMolar then Simulator.Files.OtherFunctions.FeedComponents(Fc_feed) elseif FlowSpec == Simulator.Types.FlowBasis.ComponentMass then Simulator.Files.OtherFunctions.FeedComponents(Fmc_feed ./ C[:].MW) else Simulator.Files.OtherFunctions.FeedFractions(z_feed, C[:].MW, FractionSpec == Simulator.Types.FractionBasis.Mass) "Mole fractions of the feed";
  final parameter Real Fmol_feed(unit = "mol/s") = if not IsFeed then 60 elseif FlowSpec == Simulator.Types.FlowBasis.ComponentMolar then sum(Fc_feed) elseif FlowSpec == Simulator.Types.FlowBasis.ComponentMass then sum(Fmc_feed ./ C[:].MW) else Simulator.Files.OtherFunctions.FeedFlow(F_feed, Fm_feed, FlowSpec == Simulator.Types.FlowBasis.Mass, x_feed, C[:].MW) "Molar flow of the feed";
  final parameter Real Pg_feed(unit = "Pa") = if IsFeed and FlashSpec == Simulator.Types.FlashSpec.TVF then Simulator.GuessModels.FeedPressure(C[:].Tc, C[:].Pc, C[:].AF, x_feed, T_feed, xvap_feed) elseif IsFeed then P_feed else 101325 "Pressure guess";
  final parameter Real Tg_feed(unit = "K") = if IsFeed and FlashSpec == Simulator.Types.FlashSpec.PVF then Simulator.GuessModels.FeedTemperature(C[:].Tc, C[:].Pc, C[:].AF, x_feed, P_feed, xvap_feed) elseif IsFeed then T_feed else 0 "Temperature guess";
  final parameter Boolean TwoPhase_feed = IsFeed and FlashSpec <> Simulator.Types.FlashSpec.PT and xvap_feed > 0 and xvap_feed < 1 "true: feed with a given vapour fraction between 0 and 1. It is in two phases, also when the bubble and dew points coincide (pure component)";
  final parameter Boolean Liquid_feed = IsFeed and FlashSpec <> Simulator.Types.FlashSpec.PT and xvap_feed <= 0 "true: feed given as saturated liquid";
  final parameter Boolean Vapour_feed = IsFeed and FlashSpec <> Simulator.Types.FlashSpec.PT and xvap_feed >= 1 "true: feed given as saturated vapour";
  //Stream variables
  Real xmliq(unit = "1", start = xliqg, min = 0, max = 1) "Liquid Phase mass fraction";
  Real xmvap(unit = "1",start =xvapg, min = 0, max = 1) "Vapor Phase Mass fraction";
  Real Fm_p[3](each unit = "g/s", each min = 0, each start = Fg) "Total mass flow in phase (molar flow x molecular weight in kg/kmol, so g/s)";
  Real MW_p[3](each unit = "kg/kmol", each start = 0, each min = 0) "Average Molecular weight in phase";
  Real xm_pc[3, Nc](each unit ="1", start={xguess,xg,yg}, each min = 0, each max = 1) "Component mass fraction in phase";
  Real F_pc[3, Nc](each unit = "mol/s", each start = Fg, each min = 0) "Component molar flow in phase";
  Real Fm_pc[3, Nc](each unit = "g/s", each min = 0, each start = Fg) "Component mass flow in phase (molar flow x molecular weight in kg/kmol, so g/s)";
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));

//The conditions of a feed are also its start values. (A component that is absent gets a trace: the guesses divide by them)
  extends GuessModels.InitialGuess(Pg = Pg_feed, Tguess = Tg_feed, Fg = if IsFeed then Fmol_feed else 60, zguess = if IsFeed then x_feed .+ 1e-4 else fill(1 / Nc, Nc));

equation
//Feed conditions from the dialog
  if IsFeed then
    if FlashSpec == Simulator.Types.FlashSpec.PT then
      assert(T_feed > 0 and P_feed > 0, "Feed stream: the temperature T_feed (K) and the pressure P_feed (Pa) must be greater than 0.");
      T = T_feed;
      P = P_feed;
    else
      if FlashSpec == Simulator.Types.FlashSpec.PVF then
        P = P_feed;
      else
        T = T_feed;
      end if;
//Vapour fraction, or bubble and dew point for a fraction of 0 and 1
      0 = Simulator.Files.OtherFunctions.FeedVapourFraction(xvap_feed, FlashSpec == Simulator.Types.FlashSpec.TVF, {x_pc[1, i] for i in 1:Nc}, C[:].Tc, K_c, T, P, Pbubl, Pdew, retrograde);
      assert(P < 1e11 and not (Liquid_feed and retrograde), "Feed stream: no state with the vapour fraction " + String(xvap_feed) + " was found at this " + (if FlashSpec == Simulator.Types.FlashSpec.PVF then "pressure" else "temperature") + ". It may be above the critical point of the mixture.");
    end if;
    F_p[1] = Fmol_feed;
    for i in 1:Nc loop
      x_pc[1, i] = x_feed[i];
    end for;
  end if;
//Connector equations
  In.P = P;
  In.T = T;
  In.F = F_p[1];
  In.H = H_p[1];
  In.S = S_p[1];
  In.x_pc = x_pc;
  In.xvap = xvap;
  Out.P = P;
  Out.T = T;
  Out.F = F_p[1];
  Out.H = H_p[1];
  Out.S = S_p[1];
  Out.x_pc = x_pc;
  Out.xvap = xvap;
//=====================================================================================
//Mole Balance
  F_p[1] = F_p[2] + F_p[3];
//  x_pc[1, :] .* F_p[1] = x_pc[2, :] .* F_p[2] + x_pc[3, :] .* F_p[3];
//component molar and mass flows
  for i in 1:Nc loop
    F_pc[:, i] = x_pc[:, i] .* F_p[:];
  end for;
  //Saturated streams (P within 1e-7 of the bubble or dew pressure) are taken as single-phase, so a
  //bubble-point liquid or dew-point vapour is classified the same way whatever the last-digit rounding.
  //When Pbubl is an upper dew point (retrograde), the single phase at or above it is vapour.
//Component mass fractions. Mixture: this form also gives the composition from specified mass fractions.
//Liquid and vapour: if-expressions, so that they are explicit (see the phase split below); 0 in an absent phase
  for i in 1:Nc loop
    Fm_pc[1, i] = xm_pc[1, i] * Fm_p[1];
    xm_pc[2, i] = if Liquid_feed or P >= Pbubl * (1 - 1e-7) and not retrograde and not TwoPhase_feed and not Vapour_feed then xm_pc[1, i]
      elseif TwoPhase_feed or P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) and not Vapour_feed then x_pc[2, i] * C[i].MW / MW_p[2]
      else 0;
    xm_pc[3, i] = if Liquid_feed or P >= Pbubl * (1 - 1e-7) and not retrograde and not TwoPhase_feed and not Vapour_feed then 0
      elseif TwoPhase_feed or P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) and not Vapour_feed then x_pc[3, i] * C[i].MW / MW_p[3]
      else xm_pc[1, i];
  end for;
//Composition given by equations or by the connected unit (z_feed of the dialog is checked in FeedFractions, with the same tolerance)
  assert(abs(sum(x_pc[1, :]) - 1) < 1.5e-4, "Material stream: the mole fractions x_pc[1, :] add up to " + String(sum(x_pc[1, :])) + ", not to 1. Give one mole fraction (not a percentage) for each component of C. If the inlet of this stream is connected, check the feed streams.");
  assert(min(x_pc[1, :]) > -1e-6, "Material stream: x_pc[1, :] contains a negative mole fraction (" + String(min(x_pc[1, :])) + ").");
//phase mass fractions (the mole fractions xliq and xvap are defined in PhaseProperties)
  assert(xvap > -1e-6 and xvap < 1 + 1e-6, "Vapour fraction of the stream is " + String(xvap) + ", outside [0, 1]: the flash has no physical solution. Check the specifications and the property package (its K-values must be consistent with its bubble- and dew-point pressures).");
  xmliq = Fm_p[2] / Fm_p[1];
  xmvap = Fm_p[3] / Fm_p[1];
//Conversion between mole and mass flow
  for i in 1:Nc loop
    Fm_pc[:, i] = F_pc[:, i] * C[i].MW;
  end for;
  Fm_p[:] = F_p[:] .* MW_p[:];
//Phase heat capacities, enthalpies and entropies: in PhaseProperties
//Bubble and dew point pressures: in PhaseEquilibrium
//Phase split: at or above the bubble point (liquid), between the dew and bubble points (two phases), or
//at or below the dew point (vapour). It is written as if-expressions, not as an if-equation: every
//variable then has its own explicit equation in each region. With an if-equation, OpenModelica has to
//iterate on all the phase compositions together with an unknown temperature (2 Nc + 2 unknowns instead of 1).
//Vapour fraction: Rachford-Rice, solved by bisection in a function (no spurious root at infinite vapour fraction)
  xvap = if Liquid_feed or P >= Pbubl * (1 - 1e-7) and not retrograde and not TwoPhase_feed and not Vapour_feed then 0
    elseif TwoPhase_feed or P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) and not Vapour_feed then (if TwoPhase_feed then xvap_feed else Simulator.Files.ThermodynamicFunctions.RachfordRice(Nc, {x_pc[1, i] for i in 1:Nc}, K_c))
    else 1;
//Phase compositions; those of an absent phase are 0
  for i in 1:Nc loop
    x_pc[2, i] = if Liquid_feed or P >= Pbubl * (1 - 1e-7) and not retrograde and not TwoPhase_feed and not Vapour_feed then x_pc[1, i]
      elseif TwoPhase_feed or P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) and not Vapour_feed then x_pc[1, i] / (1 + xvap * (K_c[i] - 1))
      else 0;
    x_pc[3, i] = if Liquid_feed or P >= Pbubl * (1 - 1e-7) and not retrograde and not TwoPhase_feed and not Vapour_feed then 0
      elseif TwoPhase_feed or P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) and not Vapour_feed then K_c[i] * x_pc[1, i] / (1 + xvap * (K_c[i] - 1))
      else x_pc[1, i];
  end for;
algorithm
  for i in 1:Nc loop
    MW_p[:] := MW_p[:] + C[i].MW * x_pc[:, i];
  end for;

annotation(
    Documentation(info = "<html><head></head><body><div><!--StartFragment-->A <strong>Material Stream</strong> represents whatever enters and leaves the simulation passing through the unit operations.<!--EndFragment-->

</div><div><br></div><div>For variables which are declared as 1-D array, the index is the phase, where 1 represents mixed phase, 2 represents liquid phase and 3 represents vapor phase.</div><div><br></div><div>For example, variable <b>F_p[3]</b> represents <i>Total molar flow in different phase</i>. So when simulated, the variables in the results will be as follow:</div><div>F_p[1] is Molar flow in mixed phase</div><div>F_p[2] is Molar flow in liquid phase</div><div>F_p[3] is Molar flow in vapor phase</div><div><br></div><div><br></div><div>For variables which are declared as 2-D array, the first index represents the phase and the second the component.<div><br></div><div>For example, variable&nbsp;<b>F_pc[3,Nc]</b>&nbsp;represents <i>Component&nbsp;molar flow in different phase</i>. So when simulated, the variables in the results will be as follow:</div><div>F_pc[1,Nc] is Molar flow of Nc<sup>th</sup> in mixed phase</div><div>F_pc[2,Nc] is Molar flow of Nc<sup>th</sup> in liquid phase</div><div>F_pc[3,Nc] is Molar flow of Nc<sup>th</sup> in vapor phase</div></div><div><br></div><div><br></div><div><b>Feed conditions.</b> A stream that leaves a unit operation gets its state from there. For a feed stream there are two ways:</div><ul><li><b>In the dialog</b>: tick <b>IsFeed</b> on the tab <b>Feed</b> and enter two conditions (<b>FlashSpec</b>: pressure and temperature, pressure and vapour fraction, or temperature and vapour fraction), and either the total molar or mass flow with mole or mass fractions, or the molar or mass flow of each component (<b>FlowSpec</b>). Components are in the order of C. The values also serve as the initial guesses. The fractions must add up to 1.</li><li><b>In the equation section</b> (IsFeed not ticked, the default), for example S1.T = 351. This way pressure and enthalpy, or pressure and entropy, can be given too. The mole fractions must add up to 1, otherwise the simulation stops with a message.</li></ul><div>Do not tick IsFeed for a stream whose inlet is connected, and do not use both ways for one stream: the model then has more equations than unknowns.</div><div><br></div><div><!--StartFragment--><span style=\"font-size: 12px;\">For demonstration on how to use this model to simulate a Material Stream,</span><span style=\"font-size: 12px;\">&nbsp;go to&nbsp;<a href=\"modelica://Simulator.Examples.CompositeMS\">Material Stream Example</a></span><!--EndFragment--></div></body></html>"));
    
    end MaterialStream;

