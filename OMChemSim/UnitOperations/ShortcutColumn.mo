within OMChemSim.UnitOperations;

model ShortcutColumn "Model of a shortcut column to calculate minimum reflux in a distillation column"

//==============================================================================
  //Header Files and Parameters
  extends OMChemSim.Files.Icons.DistillationColumn;
  extends GuessModels.InitialGuess;
  import data = OMChemSim.Files.ChemsepDatabase;
  parameter data.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Column Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Column Specifications", group = "Component Parameters"));
  parameter Integer HKey "Heavy key: position of the component in C" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
  parameter Integer LKey "Light key: position of the component in C" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
  parameter OMChemSim.Types.CondenserType CondType = OMChemSim.Types.CondenserType.Total "Condenser type: total (liquid distillate) or partial (vapour distillate)" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
  parameter String Ctype = "" "Deprecated, removed in version 3.0: use CondType. If set, it overrides CondType: ''Total'' or ''Partial''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
  replaceable model State = OMChemSim.Files.Models.MixtureStateRaoult constrainedby OMChemSim.Files.Models.MixtureState "Feed, condenser and reboiler properties, with the thermodynamic package of the column (default: Raoult's law)" annotation(
    choicesAllMatching = true,
    Dialog(tab = "Column Specifications", group = "Thermodynamics"));
protected
  final parameter OMChemSim.Types.CondenserType CondType_used = if Ctype == "Total" then OMChemSim.Types.CondenserType.Total elseif Ctype == "Partial" then OMChemSim.Types.CondenserType.Partial else CondType "CondType, or the value given by the deprecated Ctype" annotation(Evaluate = true);
public
  //Thermodynamics packages variables  
  Real K_c[Nc](each min = 0), Cpres_p[3], Hres_p[3], Sres_p[3]; 
  Real gma_c[Nc], gmabubl_c[Nc](each start = 1), gmadew_c[Nc](each start = 1);
  Real philiqbubl_c[Nc], phivapdew_c[Nc], Pvap_c[Nc];
  //==============================================================================
  //Model Variables
  Real F_p[3](each unit = "mol/s", each min = 0, each start = Fg) "Inlet stream molar flow";
  Real x_pc[3, Nc](each unit = "1",  start = {xguess,xg,yg}, each min = 0, each max = 1) "Inlet stream mole fraction";
  Real H_p[3](each unit = "kJ/kmol",start={Htotg,Hliqg,Hvapg}) "Inlet stream molar enthalpy ";
  Real S_p[3](each unit = "kJ/(kmol.K)") "Inlet stream molar entropy";
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet stream pressure";
  Real Tin(unit = "K", min = 0, start = Tg)"Inlet stream temperature";
  Real xin_pc[3, Nc](each unit = "1", each min = 0, each max = 1, start={xguess,xg,yg}) "Inlet stream components mole fraction";
  
  Real Ntmin(unit = "1", min = 0, start = 10) "Minimum number of stages, with the reboiler but without the condenser";
  Real d_c[Nc](each unit = "mol/s", each min = 0) "Component flows in the distillate";
  Real lnrHK(start = -2) "ln of the heavy key's distillate-to-bottoms flow ratio";
  Real RRmin(unit = "1", start = 1) "Minimum Reflux Ratio";
  Real alpha_c[Nc](each unit = "1") "Relative Volatility";
  Real theta(unit = "1", start = 1) "Fraction";
  Real T(start=Tg) "Thermodynamic Adjustment", P(start=Pg) "Thermodynamic Adjustment";
  Real Tcond(unit = "K", start = OMChemSim.GuessModels.WilsonBubbleTemperature(Nc, C[:].Tc, C[:].Pc, C[:].AF, Pg, {if i == LKey then 1 else 0 for i in 1:Nc}), min = 0) "Condenser temperature";
  Real Pcond(unit = "Pa", min = 0, start = 101325) "Condenser pressure";
  Real Preb(unit = "Pa", min = 0, start = 101325)"Reboiler pressure";
  Real Treb(unit = "K", start = OMChemSim.GuessModels.WilsonBubbleTemperature(Nc, C[:].Tc, C[:].Pc, C[:].AF, Pg, {if i == HKey then 1 else 0 for i in 1:Nc}), min = 0) "Reboiler temperature";
  Real xvap_p[3](each unit = "1", each min = 0, each max = 1, each start = xvapg) "Vapor Phase Mole Fraction";
  Real Hliqcond(unit = "kJ/kmol",start=Hliqg) "Enthalpy of liquid in condenser";
  Real Hvapcond(unit = "kJ/kmol",start=Hvapg) "Enthalpy of vapor in condenser";
  Real Hvapcond_c[Nc](each unit = "kJ/kmol") "Component enthalpy of vapor in condenser";
  Real Hliqcond_c[Nc](each unit = "kJ/kmol") "Component enthalpy of vapor in condenser";
  Real xliqcond_c[Nc](each unit = "1", each min = 0, each max = 1,  start = xg)"Component mole fraction in liquid phase in condenser";
  Real xvapcond_c[Nc](each unit = "1", each min = 0, each max = 1,  start = yg)"Component mole fraction in vapor phase in condenser";
  
  Real Pdew(unit = "Pa", min = 0, start = Pmax)"Dew point pressure";
  Real Pbubl(unit = "Pa", min = 0, start = Pmin)"Bubble point pressure";
  State feed(Nc = Nc, C = C, x_pc(each start = 1 / Nc)) "Feed: K-values for the relative volatilities";
  State top(Nc = Nc, C = C, P(start = Pg), Pbubl(start = Pg), Pdew(start = Pg), x_pc(each start = 1 / Nc)) "Condenser: distillate (1), reflux (2) and vapour to the condenser (3)";
  State bottom(Nc = Nc, C = C, P(start = Pg), Pbubl(start = Pg), Pdew(start = Pg), x_pc(each start = 1 / Nc)) "Reboiler: bottoms product";
  Real RR "Actual Reflux Ratio";
  Real Nt "Number of stages, with the reboiler but without the condenser";
  Real x "Intermediate variable";
  Real y "Intermediate variable";
  Real Intray "Feed stage counted from the bottom, the reboiler is stage 1. In DistCol: InT_s = Nt + 1 - Intray, rounded";
  Real Fliqrec(unit = "mol/s", min = 0, start = Fg) "Liquid molar flow in rectification section";
  Real Fvaprec(unit = "mol/s", min = 0, start = Fg)"Vapor molar flow in rectification section";
  Real Fliqstrip(unit = "mol/s", min = 0, start = Fg) "Liquid molar flow in stripping section";
  Real Fvapstrip(unit = "mol/s", min = 0, start = Fg)"Vapor molar flow in stripping section";
  Real Qr(unit = "W") "Reboiler Duty";
  Real Qc(unit = "W") "Condenser Duty";

//==============================================================================
  //Instantiation of Connections
  OMChemSim.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-250, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-250, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out1(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {250, 336}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, 300}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.matConn Out2(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {250, -266}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, -300}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  OMChemSim.Files.Interfaces.enConn En1 annotation(
    Placement(visible = true, transformation(origin = {248, 594}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, 600}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  function UnderwoodRoot "Root of the Underwood equation between the heavy key and the next more volatile component"
    extends Modelica.Icons.Function;
    input Integer Nc "Number of components";
    input Real alpha[Nc] "Relative volatilities (heavy key = 1)";
    input Real z[Nc] "Feed mole fractions";
    input Real q1 "Feed vapour fraction, 1 - q";
    input Integer HKey "Heavy key";
    output Real theta "Underwood root";
  protected
    Real lo, hi, mid, f;
  algorithm
    assert(z[HKey] > 0, "Underwood: the heavy key is absent from the feed.");
    lo := alpha[HKey];
    hi := Modelica.Constants.inf;
    for i in 1:Nc loop
      if z[i] > 0 and alpha[i] > lo and alpha[i] < hi then
        hi := alpha[i];
      end if;
    end for;
    assert(hi < Modelica.Constants.inf, "Shortcut column: no component in the feed is more volatile than the heavy key. Check LKey and HKey: they may be swapped.");
//f(theta) = sum(alpha*z/(alpha - theta)) - q1 rises from -inf to +inf on (lo, hi): bisection
    for iter in 1:200 loop
      mid := (lo + hi) / 2;
      if mid <= lo or mid >= hi then
        break;
      end if;
      f := -q1;
      for i in 1:Nc loop
        if z[i] > 0 then
          f := f + alpha[i] * z[i] / (alpha[i] - mid);
        end if;
      end for;
      if f > 0 then
        hi := mid;
      else
        lo := mid;
      end if;
    end for;
    theta := (lo + hi) / 2;
  end UnderwoodRoot;
  OMChemSim.Files.Interfaces.enConn En2 annotation(
    Placement(visible = true, transformation(origin = {254, -592}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, -600}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));

protected
  function CheckedPurity "Return 0, or stop with a message if a specified product cannot be made from the feed"
    extends Modelica.Icons.Function;
    input Real zLK "Light key in the feed";
    input Real zHK "Heavy key in the feed";
    input Real xLK "Light key in the bottoms";
    input Real yHK "Heavy key in the distillate";
    output Real ok;
  algorithm
    assert(xLK < zLK, "Shortcut column: the mole fraction of the light key in the bottoms, x_pc[2, LKey] = " + String(xLK) + ", must be smaller than in the feed (" + String(zLK) + ").");
    assert(yHK < zHK, "Shortcut column: the mole fraction of the heavy key in the distillate, x_pc[3, HKey] = " + String(yHK) + ", must be smaller than in the feed (" + String(zHK) + ").");
    ok := 0;
  end CheckedPurity;
  parameter Real PurityCheck(fixed = false) "0, once the specified purities are checked";
initial equation
  PurityCheck = CheckedPurity(x_pc[1, LKey], x_pc[1, HKey], x_pc[2, LKey], x_pc[3, HKey]);
equation
  assert(Ctype == "" or Ctype == "Total" or Ctype == "Partial", "Shortcut column: Ctype = \"" + Ctype + "\" is not one of \"Total\", \"Partial\". Better: leave Ctype empty and set CondType = OMChemSim.Types.CondenserType.Total or Partial.");
//==============================================================================
// Connector equations
  In.P = Pin;
  In.T = Tin;
  In.F = F_p[1];
  In.x_pc[1, :] = x_pc[1, :];
  In.H = H_p[1];
  In.S = S_p[1];
  In.xvap = xvap_p[1];
  Out2.P = Preb;
//KeepStart: with a plain Out2.T = Treb the start value of the product stream would replace that of the column
  Out2.T = OMChemSim.GuessModels.KeepStart(Treb);
  Out2.F = F_p[2];
  Out2.x_pc[1, :] = x_pc[2, :];
  Out2.H = H_p[2];
  Out2.S = S_p[2];
  Out2.xvap = xvap_p[2];
  Out1.P = Pcond;
  Out1.T = OMChemSim.GuessModels.KeepStart(Tcond);
  Out1.F = F_p[3];
  Out1.x_pc[1, :] = x_pc[3, :];
  Out1.H = H_p[3];
  Out1.S = S_p[3];
  Out1.xvap = xvap_p[3];
  En2.Q = Qr;
  En1.Q = Qc;
//==============================================================================
//The package at the feed, the condenser and the reboiler. The package that the column itself extends sees x_pc, whose
//rows are the feed, the bottoms and the distillate here, not the phases of one mixture: its K_c and gma_c are not used
  assert(not feed.IsDefault or max(abs(gmabubl_c ./ philiqbubl_c .- 1)) < 1e-6, "Shortcut column: the column extends a thermodynamic package other than Raoult's law, but its State model is still Raoult's law. Redeclare State with a model that extends OMChemSim.Files.Models.MixtureState and the same package (see the documentation of ShortcutColumn).");
  feed.T = Tin;
  feed.P = Pin;
  top.T = Tcond;
  top.P = Pcond;
  bottom.T = Treb;
  bottom.P = Preb;
  for i in 1:Nc loop
    feed.x_pc[1, i] = x_pc[1, i];
    feed.x_pc[2, i] = if xvap_p[1] < 1 - 1e-9 then In.x_pc[2, i] else x_pc[1, i];
    feed.x_pc[3, i] = if xvap_p[1] > 1e-9 then In.x_pc[3, i] else x_pc[1, i];
    top.x_pc[1, i] = x_pc[3, i];
    top.x_pc[2, i] = xliqcond_c[i];
    top.x_pc[3, i] = xvapcond_c[i];
    bottom.x_pc[1, i] = x_pc[2, i];
    bottom.x_pc[2, i] = x_pc[2, i];
    bottom.x_pc[3, i] = x_pc[2, i];
  end for;
//==============================================================================
//Adjustment for thermodynamic packages
  xin_pc[1, :] = x_pc[1, :];
  xin_pc[2, :] = xin_pc[1, :] ./ (1 .+ xvap_p[1] .* (feed.K_c[:] .- 1));
  for i in 1:Nc loop
    xin_pc[3, i] = feed.K_c[i] * xin_pc[2, i];
  end for;
  T = Tin;
  P = Pin;
//==============================================================================
//Bubble point calculation
  Pbubl = sum(gmabubl_c[:] .* xin_pc[1, :] .* OMChemSim.Files.ThermodynamicFunctions.Psat(C[:].VP, Tin) ./ philiqbubl_c[:]);
//==============================================================================
//Dew point calculation
  Pdew = 1 / sum(xin_pc[1, :] ./ (gmadew_c[:] .* OMChemSim.Files.ThermodynamicFunctions.Psat(C[:].VP, Tin)) .* phivapdew_c[:]);
//Fenske distribution written with recoveries: d_i/b_i = alpha_i^N * (d_HK/b_HK), N = Ntmin (total
//condenser) or Ntmin + 1 (partial). Every distillate and bottoms flow then lies between 0 and the feed
//flow, so the balances cannot converge to negative flows.
  for i in 1:Nc loop
    d_c[i] = F_p[1] * x_pc[1, i] / (1 + exp(-((if CondType_used == OMChemSim.Types.CondenserType.Partial then Ntmin + 1 else Ntmin) * log(alpha_c[i]) + lnrHK)));
    x_pc[3, i] = d_c[i] / F_p[3];
    x_pc[2, i] = (F_p[1] * x_pc[1, i] - d_c[i]) / F_p[2];
  end for;
  F_p[3] = sum(d_c);
  F_p[1] = F_p[2] + F_p[3];
//==============================================================================
//Relative Volatility
  alpha_c[:] = feed.K_c[:] / feed.K_c[HKey];
  assert(alpha_c[LKey] > 1.001, "Shortcut column: at the feed conditions (" + String(Tin) + " K, " + String(Pin / 1e5) + " bar) the light key is not more volatile than the heavy key (relative volatility " + String(alpha_c[LKey]) + "). Check LKey and HKey. An equation-of-state package gives equal K-values if the feed is too hot to form a liquid at any pressure: then use a colder feed. An azeotrope cannot be separated in a shortcut column.");
//==============================================================================
//Calculation of temperature at Distillate and Bottoms
//Distillate: dew point (partial condenser) or bubble point (total condenser) at Pcond; bottoms: bubble point at Preb
//(in logarithms: nearly linear in T, so the solver finds them from a distant start value)
  if CondType_used == OMChemSim.Types.CondenserType.Partial then
    log(top.Pdew / Pcond) = 0;
  else
    log(top.Pbubl / Pcond) = 0;
  end if;
  log(bottom.Pbubl / Preb) = 0;
  assert(not bottom.retrograde and (CondType_used == OMChemSim.Types.CondenserType.Partial or not top.retrograde), "Shortcut column: a product has no bubble point at the temperature found (condenser " + String(Tcond) + " K, reboiler " + String(Treb) + " K). Lower the pressure, or set the pressure guess Pg to about the column pressure.");
//==============================================================================
//Minimum Reflux, Underwoods method
//theta is the root of sum(alpha*z/(alpha - theta)) = 1 - q = feed vapour fraction lying between alpha(HKey)
//and the next larger relative volatility (alpha(LKey) when the keys are adjacent)
//(x_pc element by element: OpenModelica 1.27 can read the slice x_pc[1, :] from the wrong memory in an array of columns)
  theta = UnderwoodRoot(Nc, alpha_c, {x_pc[1, i] for i in 1:Nc}, xvap_p[1], HKey);
  RRmin + 1 = sum(alpha_c[:] .* x_pc[3, :] ./ (alpha_c[:] .- theta));
//==============================================================================
//Actual number of trays,Gillilands method
  x = (RR - RRmin) / (RR + 1);
  y = (Nt - Ntmin) / (Nt + 1);
//(without a volatility difference the check above gives the reason)
  assert(RR > RRmin or alpha_c[LKey] <= 1.001, "Reflux ratio RR = " + String(RR) + " is not above the minimum reflux ratio RRmin = " + String(RRmin) + ".");
  if x >= 0 then
    y = 0.75 * (1 - x ^ 0.5668);
  else
    y = -1;
  end if;
//==============================================================================
// Feed location, Fenske equation
  Intray = Nt / Ntmin * log(x_pc[1, LKey] / x_pc[1, HKey] * (x_pc[2, HKey] / x_pc[2, LKey])) / log(alpha_c[LKey] / alpha_c[HKey]);
//==============================================================================
//Rectifying and Stripping flows Calculation
  Fliqrec = RR * F_p[3];
  Fliqstrip = (1 - xvap_p[1]) * F_p[1] + Fliqrec;
  Fvapstrip = Fliqstrip - F_p[2];
  Fvaprec = xvap_p[1] * F_p[1] + Fvapstrip;
  for i in 1:Nc loop
    Hvapcond_c[i] = OMChemSim.Files.ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Tcond);
    Hliqcond_c[i] = OMChemSim.Files.ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Tcond);
  end for;
  if CondType_used == OMChemSim.Types.CondenserType.Total then
    Hliqcond = H_p[3];
  else
    Hliqcond = sum(xliqcond_c[:] .* Hliqcond_c[:]) + top.Hres_p[2];
  end if;
  Hvapcond = sum(xvapcond_c[:] .* Hvapcond_c[:]) + top.Hres_p[3];
  Fvaprec .* xvapcond_c[:] = Fliqrec .* xliqcond_c[:] + F_p[3] .* x_pc[3, :];
  if CondType_used == OMChemSim.Types.CondenserType.Partial then
//The reflux is the liquid in equilibrium with the vapour distillate at its dew point
    xliqcond_c[:] = x_pc[3, :] .* Pcond .* top.phivapdew_c[:] ./ (top.gmadew_c[:] .* top.Pvap_c[:]);
  else
    x_pc[3, :] = xliqcond_c[:];
  end if;
//==============================================================================
//Energy Balance
  F_p[1] * H_p[1] + Qr - Qc = F_p[2] * H_p[2] + F_p[3] * H_p[3];
  Fvaprec * Hvapcond = Qc + F_p[3] * H_p[3] + Fliqrec * Hliqcond;
annotation(
    Icon(coordinateSystem(extent = {{-250, -600}, {250, 600}})),
    Diagram(coordinateSystem(extent = {{-250, -600}, {250, 600}})),
    __OpenModelica_commandLineOptions = "",
  Documentation(info = "<html><head></head><body><!--StartFragment--><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">The&nbsp;<b>Shortcut Column</b>&nbsp;is used to calculate the minimum reflux in a distillation column by Fenske-Underwood-Gilliland (FUG) method.&nbsp;</span><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\"><br></span></div><div><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">The shortcut column model have following connection ports:</span></div><div><ol><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">Three Material Streams</span></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">a single feed stage</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">two products (top and bottom)</span></li></ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">Two Energy Streams</span></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">condenser (total or partial)</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">reboiler</span></li></ul></ol><div style=\"orphans: 2; widows: 2;\"><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\"><br></span></font></div><div style=\"orphans: 2; widows: 2;\"><div><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">The results are:</span></font></div><div><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Minumum Reflux Ratio</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Actual Reflux Ratio</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Total Number of Stages</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Feed Stage (<b>Intray</b>), counted from the bottom: the reboiler is stage 1 and the condenser is not counted</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Condenser and Reboiler Duty</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Liquid and Vapor flows in Rectification and Stripping section</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Pressure and Temperature of Condenser and Reboiler</span></font></li></ol><div><br></div></div><div><br></div></div><div style=\"orphans: 2; widows: 2;\"><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">To simulate a shortcut column, following calculation parameters must be provided:</span></font></div><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Condenser Type (<b>CondType</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Heavy Key Component (<b>HKey</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Light Key Component (<b>LKey</b>)</span></font></li></ol><div><span style=\"font-size: 12px; orphans: auto; widows: auto;\">The first one (<b>CondType</b>) is of type <a href=\"modelica://OMChemSim.Types.CondenserType\">OMChemSim.Types.CondenserType</a> (a drop-down list in OMEdit; default Total):</span></div><div><ol><li><span style=\"font-size: 12px; orphans: auto; widows: auto;\"><b>Total</b>: To indicate that the condenser is Total Condenser</span></li><li><span style=\"font-size: 12px; orphans: auto; widows: auto;\"><b>Partial</b>: To indicate that the condenser is Partial Condenser</span></li></ol><p>The older text option <b>Ctype</b> (<i>\"Total\"</i> or <i>\"Partial\"</i>) still works in version 2.x and overrides CondType when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><span style=\"font-size: 12px; orphans: auto; widows: auto;\">The other two variables are of type&nbsp;</span><i style=\"font-size: 12px; orphans: auto; widows: auto;\">parameter Integer</i><span style=\"font-size: 12px; orphans: auto; widows: auto;\">. These are to indicate the heavy key and the light key component. They can be indicated by the corresponding indices from variable&nbsp;<b>C[Nc]</b>.</span></div><div><span style=\"font-size: 12px; orphans: auto; widows: auto;\"><br></span></div><div><div style=\"orphans: auto; widows: auto;\">During simulation, their values can specified directly under <b>Column Specifications</b>&nbsp;by double clicking on the shortcut column model instance.</div></div><div><span style=\"font-size: 12px; orphans: auto; widows: auto;\"><br></span></div><div><span style=\"font-size: 12px; orphans: auto; widows: auto;\"><br></span></div></div><div style=\"orphans: 2; widows: 2;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">Additionally, following input for following variables must be provided:</span></div><div style=\"orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Reflux Ratio (<b>RR</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Light Key Component Mole Fraction in Bottoms (<b>x_pc[2, LKey]</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Heavy Key Component Mole Fraction in Distillate&nbsp;</span></font><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">(<b>x_pc[3, HKey]</b>)</span></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Condenser and Reboiler Pressure (<b>Pcond</b>&nbsp;and&nbsp;<b>Preb</b>)</span></font></li></ol></div><div style=\"orphans: 2; widows: 2;\"><div><div style=\"font-size: 12px; orphans: auto; widows: auto;\">These variables are declared of type&nbsp;<i>Real.</i></div><div style=\"font-size: 12px; orphans: auto; widows: auto;\">During simulation, value of all these variables need to be defined in the equation section.</div></div><div><span style=\"font-size: 12px; orphans: auto; widows: auto;\"><br></span></div><div><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\"><br></span></font></div><div><span style=\"font-size: 12px; orphans: auto; widows: auto;\">For detailed explanation on how to use this model to simulate a Shortcut Column,</span><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">&nbsp;go to&nbsp;<a href=\"modelica://OMChemSim.Examples.ShortcutColumn\">Shortcut Column Example</a></span></font></div></div></div><!--EndFragment--><div><!--EndFragment--></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Thermodynamic package:</b> the column needs properties at the feed (relative volatilities), the condenser and the reboiler (bubble and dew points, reflux composition). It has a <a href=\"modelica://OMChemSim.Files.Models.MixtureState\">MixtureState</a> for each; Raoult's law is the default. For any other package, define a state with it and redeclare <b>State</b>, in addition to extending the package:</div>
<pre>model StateWilson
  extends OMChemSim.Files.Models.MixtureState;
  extends OMChemSim.Files.ThermodynamicPackages.Wilson;
end StateWilson;
model ShortcutWilson
  extends OMChemSim.UnitOperations.ShortcutColumn(redeclare model State = StateWilson);
  extends OMChemSim.Files.ThermodynamicPackages.Wilson;
end ShortcutWilson;</pre>
<div style=\"font-size: 12px;\">The relative volatilities are those at the feed and are taken as constant. This is a rough approximation for strongly non-ideal mixtures, and the method cannot describe an azeotrope. For a column at another pressure than atmospheric, set the pressure guess Pg to about the column pressure.</div></body></html>"));
  end ShortcutColumn;
