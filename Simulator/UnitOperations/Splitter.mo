within Simulator.UnitOperations;

model Splitter "Model of a splitter to split one material stream into multiple ones"
  //============================================================================
  //Header Files and Parameters
  extends Simulator.Files.Icons.Splitter;
  parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Splitter Specifications", group = "Component Parameters"));
  parameter Integer Nc "Number of Components" annotation(
    Dialog(tab = "Splitter Specifications", group = "Component Parameters"));
  parameter Integer No "Number of outlet streams" annotation(
    Dialog(tab = "Splitter Specifications", group = "Splitter Parameters"));
  parameter Simulator.Types.SplitSpec SplitCalc = Simulator.Types.SplitSpec.SplitRatio "What the specification values SpecVal_s give: split ratio, molar flow (mol/s) or mass flow (g/s) of each outlet" annotation(
    Dialog(tab = "Splitter Specifications", group = "Splitter Parameters"));
  parameter String CalcType = "" "Deprecated, removed in version 3.0: use SplitCalc. If set, it overrides SplitCalc: ''Split_Ratio'', ''Mass_Flow'' or ''Molar_Flow''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.SplitSpec SplitCalc_used = if CalcType == "Split_Ratio" then Simulator.Types.SplitSpec.SplitRatio elseif CalcType == "Molar_Flow" then Simulator.Types.SplitSpec.MolarFlow elseif CalcType == "Mass_Flow" then Simulator.Types.SplitSpec.MassFlow else SplitCalc "SplitCalc, or the value given by the deprecated CalcType" annotation(Evaluate = true);
public
  //=============================================================================
  //Model Variables
  Real Pin(unit = "Pa", min = 0, start = Pg) "Inlet pressure";
  Real Tin(unit = "K", min = 0, start = Tg) "Inlet Temperature";
  Real xin_c[Nc](each unit = "1", each min = 0, each max = 1,  start =xg) "Inlet Mixture Mole Fraction";
  Real Fin(unit = "mol/s", min = 0, start = Fg) "Inlet Mixture Molar Flow";
  
  Real SplRat_s[No](each min = 0, each max = 1) "Split ratio";
  Real MW(unit = "kg/kmol", min = 0) "Average molecular weight";
  Real SpecVal_s[No] "Specification value: split ratio (Split_Ratio), molar flow in mol/s (Molar_Flow) or mass flow in g/s (Mass_Flow)"; 
  
  Real Pout_s[No](each unit = "Pa", each min = 0, each start = Pg) "Outlet Pressure";
  Real Tout_s[No](each unit = "K", each min = 0, each start = Tg) "Outlet Temperature";
  Real xout_sc[No, Nc](each unit = "1", each min = 0, each max = 1) "Outlet Mixture Molar Fraction";
  Real Fout_c[No](each unit = "mol/s", each min = 0, each start = Fg) "Outlet Mixture Molar Flow";
  Real Fmout_c[No](each unit = "g/s", each min = 0, each start = Fg) "Outlet Mixture Mass Flow (molar flow x molecular weight in kg/kmol, so g/s)";
  //==============================================================================
  //Instantiation of Connectors
  Simulator.Files.Interfaces.matConn In(Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  Simulator.Files.Interfaces.matConn Out[No](each Nc = Nc) annotation(
    Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  
  extends GuessModels.InitialGuess;
  
  equation
//==============================================================================
//Connector equations
  In.P = Pin;
  In.T = Tin;
  In.x_pc[1, :] = xin_c[:];
  In.F = Fin;
  for i in 1:No loop
    Out[i].P = Pout_s[i];
    Out[i].T = Tout_s[i];
    Out[i].x_pc[1, :] = xout_sc[i, :];
    Out[i].F = Fout_c[i];
  end for;
//================================================================================
//Specification value assigning equation
  assert(CalcType == "" or CalcType == "Split_Ratio" or CalcType == "Molar_Flow" or CalcType == "Mass_Flow", "Splitter: CalcType = \"" + CalcType + "\" is not one of \"Split_Ratio\", \"Molar_Flow\", \"Mass_Flow\". Better: leave CalcType empty and set SplitCalc = Simulator.Types.SplitSpec.SplitRatio, MolarFlow or MassFlow.");
  if SplitCalc_used == Simulator.Types.SplitSpec.SplitRatio then
    SplRat_s[:] = SpecVal_s[:];
  elseif SplitCalc_used == Simulator.Types.SplitSpec.MolarFlow then
    Fout_c[:] = SpecVal_s[:];
  else
    Fmout_c[:] = SpecVal_s[:];
  end if;
//=================================================================================
//Balance equation
  for i in 1:No loop
    Pin = Pout_s[i];
    Tin = Tout_s[i];
    xin_c[:] = xout_sc[i, :];
    SplRat_s[i] = Fout_c[i] / Fin;
    MW * Fout_c[i] = Fmout_c[i];
  end for;
//The specification values are independent of each other, so the total balance has to be checked
  assert(abs(sum(Fout_c) - Fin) <= 1.5e-4 * abs(Fin), "Splitter: the outlet flows add up to " + String(sum(Fout_c)) + " mol/s, but the inlet flow is " + String(Fin) + " mol/s. Check SpecVal_s: split ratios (fractions, not percentages) must add up to 1, and the molar or mass flows to the inlet flow.");
  assert(min(Fout_c) >= -1e-6 * abs(Fin), "Splitter: an outlet flow is negative (" + String(min(Fout_c)) + " mol/s). Check SpecVal_s.");
//==================================================================================
//Average Molecular Weight Calculation
algorithm
  MW := 0;
  for i in 1:Nc loop
    MW := MW + C[i].MW * xin_c[i];
  end for;
annotation(
    Documentation(info = "<html><head></head><body><p>The <b>Splitter</b> splits one material stream into <b>No</b> outlet streams with the inlet composition, temperature and pressure.</p><p>The calculation parameter <b>SplitCalc</b>, of type <a href=\"modelica://Simulator.Types.SplitSpec\">Simulator.Types.SplitSpec</a> (a drop-down list in OMEdit), says what the specification values <b>SpecVal_s</b> give for each outlet:</p><ol><li><b>SplitRatio</b> (default): fraction of the inlet molar flow going to the outlet</li><li><b>MolarFlow</b>: molar flow of the outlet, mol/s</li><li><b>MassFlow</b>: mass flow of the outlet, g/s</li></ol><p>For example: <code>Splitter B1(..., No = 2, SplitCalc = Simulator.Types.SplitSpec.MolarFlow)</code> with <code>B1.SpecVal_s = {20, 80};</code> in the equation section.</p><p>The split ratios must add up to 1, and the molar or mass flows to the inlet flow. Otherwise the simulation stops with a message. To let the balance calculate the last outlet, give an equation for the others and one for the total, for example <code>B1.SpecVal_s[1] = 20; sum(B1.Fout_c) = B1.Fin;</code>.</p><p>The older text option <b>CalcType</b> (<i>\"Split_Ratio\"</i>, <i>\"Molar_Flow\"</i> or <i>\"Mass_Flow\"</i>) still works in version 2.x and overrides SplitCalc when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><p>For detailed explanation on how to use this model to simulate a Splitter, go to <a href=\"modelica://Simulator.Examples.Splitter\">Splitter Example</a>.</p></body></html>"));
    end Splitter;
