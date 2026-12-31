within Simulator.UnitOperations.DistillationColumn;

  model DistCol "Model of a distillation column representing fractionating towers where mixture is separated in equilibrium stages"
    extends Simulator.Files.Icons.DistillationColumn;
     parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array" annotation(
    Dialog(tab = "Column Specifications", group = "Component Parameters"));
    parameter Integer Nc "Number of components" annotation(
    Dialog(tab = "Column Specifications", group = "Component Parameters"));
    import data = Simulator.Files.ChemsepDatabase;
    parameter Boolean Bin_t[Nt] = Simulator.Files.OtherFunctions.colBoolCalc(Nt, Ni, InT_s) "Not a setting, calculated from InT_s: stages that have a feed" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
    //Guesses passed to all stages; used only for start values
    extends Simulator.GuessModels.GuessInput;
    parameter Integer Nt = 4 "Number of stages, including the condenser and the reboiler (at least 3)" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
    parameter Integer Nout = 0 "Must be 0, removed in version 3.0: side draws are not available" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
    parameter Integer NQ = 0 "Has no effect, removed in version 3.0: heat loads on the trays are not available" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
    parameter Integer Ni = 1 "Number of feed streams" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
    parameter Integer InT_s[Ni] "Stage of each feed, counted from the top: 1 is the condenser, Nt the reboiler" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
    parameter Simulator.Types.CondenserType CondType = Simulator.Types.CondenserType.Total "Condenser type: total (liquid distillate) or partial (vapour distillate)" annotation(
    Dialog(tab = "Column Specifications", group = "Calculation Parameters"));
    parameter String Ctype = "" "Deprecated, removed in version 3.0: use CondType. If set, it overrides CondType: ''Total'' or ''Partial''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
    parameter Boolean UseStartProfile = true "true: start every stage from an approximate profile (Simulator.GuessModels.ColumnProfile) calculated from the guesses below; false: start all stages from the same estimate" annotation(Evaluate = true,
    Dialog(tab = "Initialization"));
    parameter Real zguess[Nc] = fill(1 / Nc, Nc) "Guess of the feed composition (all feeds together), used only for start values; default equimolar" annotation(
    Dialog(tab = "Initialization"));
    parameter Real RRguess = 2 "Guess of the reflux ratio, used only for start values" annotation(
    Dialog(tab = "Initialization"));
    parameter Real DFguess = 0.5 "Guess of the distillate flow as a fraction of the feed flow, used only for start values" annotation(
    Dialog(tab = "Initialization"));
  protected
    final parameter Real Prof[Nt, 3 + 2 * Nc] = Simulator.GuessModels.ColumnProfile(Nt, Nc, Ni, InT_s, C[:].Tc, C[:].Pc, C[:].AF, Pg, Fg, zguess, RRguess, DFguess, CondType_used == Simulator.Types.CondenserType.Partial) "Start values of every stage";
    final parameter Simulator.Types.CondenserType CondType_used = if Ctype == "Total" then Simulator.Types.CondenserType.Total elseif Ctype == "Partial" then Simulator.Types.CondenserType.Partial else CondType "CondType, or the value given by the deprecated Ctype" annotation(Evaluate = true);
    Real Ftot(unit = "mol/s") = sum({In_s[i].F for i in 1:Ni}) "Total feed flow";
  public

    Real RR(min = 0) "Reflux ratio";
    Simulator.Files.Interfaces.matConn In_s[Ni](each Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-248, -40}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-250, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.matConn Dist(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {250, 316}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, 298}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.matConn Bot(Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {250, -296}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {252, -300}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.enConn Cduty annotation(
      Placement(visible = true, transformation(origin = {246, 590}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, 600}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.enConn Rduty annotation(
      Placement(visible = true, transformation(origin = {252, -588}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {250, -598}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    Simulator.Files.Interfaces.matConn Out_s[Nout](each Nc = Nc) annotation(
      Placement(visible = true, transformation(origin = {-36, 32}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-70, 60}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    //Simulator.Files.Interfaces.enConn En[NQ](each Nc = Nc) annotation(
    //  Placement(visible = true, transformation(origin = {-34, -54}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-70, -60}, extent = {{-10, -10}, {10, 10}}, rotation = 0))); //Commented out since energy connectors don't have Nc parameters
    replaceable Simulator.UnitOperations.DistillationColumn.Cond condenser(Nc = Nc, C = C, CondType = CondType_used, Bin = Bin_t[1], Pg = Pg, Fg = Fg, UseStartProfile = UseStartProfile, StartProfile = {Prof[1, :], Prof[1, :], Prof[2, :]});
    replaceable Simulator.UnitOperations.DistillationColumn.Reb  reboiler(Nc = Nc, C = C, Bin = Bin_t[Nt], Pg = Pg, Fg = Fg, UseStartProfile = UseStartProfile, StartProfile = {Prof[Nt - 1, :], Prof[Nt, :], Prof[Nt, :]});
    replaceable Simulator.UnitOperations.DistillationColumn.DistTray tray[2](each Nc = Nc, each C = C, Bin = Bin_t[2:Nt - 1], each Pg = Pg, each Fg = Fg, each UseStartProfile = UseStartProfile, StartProfile = {{Prof[i, :], Prof[i + 1, :], Prof[i + 2, :]} for i in 1:Nt - 2});
    
  equation
    assert(Nout == 0, "Distillation column: side draws are not available. Leave Nout at 0.");
    assert(Ctype == "" or Ctype == "Total" or Ctype == "Partial", "Distillation column: Ctype = \"" + Ctype + "\" is not one of \"Total\", \"Partial\". Better: leave Ctype empty and set CondType = Simulator.Types.CondenserType.Total or Partial.");
  for i in 1:Ni loop
    if InT_s[i] == 1 then
      connect(In_s[i], condenser.In);
    elseif InT_s[i] == Nt then
      connect(In_s[i], reboiler.In);
    elseif InT_s[i] > 1 and InT_s[i] < Nt then
      connect(In_s[i], tray[InT_s[i] - 1].In);
    end if;
  end for;
    connect(condenser.Out, Dist);
    connect(reboiler.Out, Bot);
    connect(condenser.En, Cduty);
    connect(reboiler.En, Rduty);
    for i in 1:Nt - 3 loop
      connect(tray[i].Out_Liq, tray[i + 1].In_Liq);
      connect(tray[i].In_Vap, tray[i + 1].Out_Vap);
    end for;
    connect(tray[1].Out_Vap, condenser.In_Vap);
    connect(condenser.Out_Liq, tray[1].In_Liq);
    connect(tray[Nt - 2].Out_Liq, reboiler.In_Liq);
    connect(reboiler.Out_Vap, tray[Nt - 2].In_Vap);
//tray pressures
  for i in 1:Nt - 2 loop
    tray[i].P = condenser.P + i * (reboiler.P - condenser.P) / (Nt - 1);
  end for;
    
    for i in 2:Nt - 1 loop
      tray[i - 1].OutType = "Null";
      tray[i - 1].Out.x_pc = zeros(3, Nc);
      tray[i - 1].Out.F = 0;
      tray[i - 1].Out.H = 0;
      tray[i - 1].Out.S = 0;
      tray[i - 1].Out.xvap = 0;
      tray[i - 1].Q = 0;
    end for;
    RR = condenser.Fliqout / condenser.Out.F;
//Checks of the solution
    assert(min({condenser.Fout, condenser.Fliqout}) >= -1e-6 * Ftot and min({min(condenser.xout_c[i], condenser.xliqout_c[i]) for i in 1:Nc}) >= -1e-6, "Distillation column, condenser: a flow or a mole fraction is negative, which is not a physical solution. Either the specifications cannot be met (for example a product flow larger than the feed, or a reflux ratio too low for a superheated feed), or the solver found a spurious solution: give better start values (tab Initialization: Pg, zguess, RRguess, DFguess).");
    assert(min({reboiler.Fout, reboiler.Fvapout}) >= -1e-6 * Ftot and min({min(reboiler.xout_c[i], reboiler.xvapout_c[i]) for i in 1:Nc}) >= -1e-6, "Distillation column, reboiler: a flow or a mole fraction is negative, which is not a physical solution. Either the specifications cannot be met (for example a product flow larger than the feed, or a reflux ratio too low for a superheated feed), or the solver found a spurious solution: give better start values (tab Initialization: Pg, zguess, RRguess, DFguess).");
    for i in 1:Nt - 2 loop
      assert(min({tray[i].Fvap_s[2], tray[i].Fliq_s[2]}) >= -1e-6 * Ftot and min({min(tray[i].xvap_sc[2, k], tray[i].xliq_sc[2, k]) for k in 1:Nc}) >= -1e-6, "Distillation column, stage " + String(i + 1) + ": a flow or a mole fraction is negative, which is not a physical solution. Either the specifications cannot be met (for example a product flow larger than the feed, or a reflux ratio too low for a superheated feed), or the solver found a spurious solution: give better start values (tab Initialization: Pg, zguess, RRguess, DFguess).");
    end for;
  annotation(
      Icon(coordinateSystem(extent = {{-250, -600}, {250, 600}})),
      Diagram(coordinateSystem(extent = {{-250, -600}, {250, 600}})),
      __OpenModelica_commandLineOptions = "",
  Documentation(info = "<html><head></head><body><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">The&nbsp;<b>Distillation Column</b>&nbsp;is used to separate the component mixture into component parts or fraction based on difference in volatalities.</span><div style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\"><br></span></div><div style=\"font-size: 12px;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">The distillation column model have following connection ports:</span></div><div><ol style=\"font-size: 12px;\"><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">Material Streams</span></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">any number of feed stage</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">two products (distillate and bottom)</span></li></ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">Two Energy Streams</span></li><ul><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">condenser (total or partial)</span></li><li><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13.3333px; orphans: 2; widows: 2;\">reboiler</span></li></ul></ol><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\"><br></span></font></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><div><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">The results are:</span></font></div><div><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Molar flow rate of Distillate and Bottoms</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Composition of Components in Distillate and Bottoms</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Condenser and Reboiler Duty</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Stagewise Liquid and Vapor Flows</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Temperature Profile</span></font></li></ol><div><br></div></div><div><br></div></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">To simulate a distillation column, following calculation parameters must be provided:</span></font></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Number of Stages (<b>Nt</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Number of Feed Streams (<b>Ni</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Feed Tray Location (<b>InT_s</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Condenser Type (<b>CondType</b>)</span></font></li></ol><div><span style=\"orphans: auto; widows: auto;\">All the variables are of type <i>parameter Real</i> except the last one (<b>CondType</b>), which is of type <a href=\"modelica://Simulator.Types.CondenserType\">Simulator.Types.CondenserType</a> (a drop-down list in OMEdit; default Total):</span></div><div><ol><li><span style=\"orphans: auto; widows: auto;\"><b>Total</b>: To indicate that the condenser is Total Condenser</span></li><li><span style=\"orphans: auto; widows: auto;\"><b>Partial</b>: To indicate that the condenser is Partial Condenser</span></li></ol><p>The older text option <b>Ctype</b> (<i>\"Total\"</i> or <i>\"Partial\"</i>) still works in version 2.x and overrides CondType when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p><span style=\"orphans: auto; widows: auto;\">During simulation, their values can specified directly under&nbsp;</span><b style=\"orphans: auto; widows: auto;\">Column Specifications</b><span style=\"orphans: auto; widows: auto;\">&nbsp;by double clicking on the column instance.</span></div><div><span style=\"orphans: auto; widows: auto;\"><br></span></div><div><span style=\"orphans: auto; widows: auto;\"><br></span></div></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><span style=\"font-family: Arial, Helvetica, sans-serif; font-size: 13px;\">Additionally, following input for following variables must be provided:</span></div><div style=\"orphans: 2; widows: 2;\"><ol style=\"font-size: 12px;\"><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Condenser Pressure (<b>condenser.P</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Reboiler Pressure (<b>reboiler.P</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Top Specification</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Bottom Specification</span></font></li></ol><div><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Any one of the following variables can be considered as Top Specification:</span></font></div><div><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Reflux Ratio (<b>RR</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Molar Flow rate (<b>F_p[1]</b>)</span></font></li></ol><div><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Any one of the following can be considered as Bottoms Specification:</span></font></div></div><div><ol><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Molar Flow rate (<b>F_p[1]</b>)</span></font></li><li><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">Mole Fraction of Component (<b>x_pc[1,:]</b>)</span></font></li></ol></div></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><div><span style=\"orphans: auto; widows: auto;\">These variables are declared of type&nbsp;</span><i style=\"orphans: auto; widows: auto;\">Real</i><span style=\"orphans: auto; widows: auto;\">&nbsp;and therefore all these variables need to be declared in the equation section while simulating the model.</span></div><div><span style=\"orphans: auto; widows: auto;\"><br></span></div><div><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\"><br></span></font></div><div><span style=\"orphans: auto; widows: auto;\">For detailed explanation on how to use this model to simulate a Distillation Column,</span><font face=\"Arial, Helvetica, sans-serif\"><span style=\"font-size: 13px;\">&nbsp;go to&nbsp;<a href=\"modelica://Simulator.Examples.Distillation\">Distillation Column Example</a></span></font></div></div></div><div style=\"font-size: 12px;\"><br></div><div style=\"font-size: 12px;\"><b>Starting values</b> (tab Initialization; they do not change the result): before solving, the column calculates an approximate temperature, flow and composition profile and starts every stage from it. It uses the pressure guess <b>Pg</b>, the feed flow guess <b>Fg</b> and composition guess <b>zguess</b>, the reflux ratio guess <b>RRguess</b> and the distillate-to-feed guess <b>DFguess</b>. Always set Pg to about the column pressure if it is not atmospheric. The other defaults (equimolar feed, reflux ratio 2, half of the feed as distillate) are often good enough; if a column with many stages or components does not solve or is slow, set them to about the expected values. This matters most when a product purity is specified instead of the reflux ratio: then RRguess and DFguess should be realistic. Set <b>UseStartProfile</b> to false to start all stages from the same estimate instead.</div></body></html>"));
  end DistCol;
