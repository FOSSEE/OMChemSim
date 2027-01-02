within OMChemSim.UnitOperations;
model RecycleBlock "Obsolete: closes a recycle; connect the stream directly instead"
  extends OMChemSim.Files.Icons.Recycle;
//========================================================================================
      Real Fin(start = Fg) "inlet mixture molar flow rate";
      Real Fout(start = Fg) "outlet mixture molar flow rate";
      Real Pin(start = Pg) "Inlet pressure";
      Real Pout(start = Pg) "Outlet pressure";
      Real Tin(start = Tg) "Inlet Temperature";
      Real Tout(start = Tg) "Outlet Temperature";
      //========================================================================================
      Real xin_c[Nc](each min = 0, each max = 1, start = xguess) "mixture mole fraction";
      Real xout_c[Nc](each min = 0, each max = 1, start = xguess);
      parameter Integer Nc(start = 2) "Number of components";
      parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
      //========================================================================================
      OMChemSim.Files.Interfaces.matConn inlet(Nc = Nc) annotation(
        Placement(visible = true, transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
      OMChemSim.Files.Interfaces.matConn outlet(Nc = Nc) annotation(
        Placement(visible = true, transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}, rotation = 0), iconTransformation(origin = {100, -2}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
      //=========================================================================================
      extends OMChemSim.GuessModels.InitialGuess;
    equation
//OpenModelica does not show the annotation "obsolete"
  assert(false, "RecycleBlock is obsolete and will be removed in version 3.0. It is not needed: connect the recycle stream directly.", AssertionLevel.warning);
//connector equations
      inlet.P = Pin;
      inlet.T = Tin;
      inlet.F = Fin;
      inlet.x_pc[1, :] = xin_c[:];
      outlet.P = Pout;
      outlet.T = Tout;
      outlet.F = Fout;
      outlet.x_pc[1, :] = xout_c[:];
//=============================================================================================
      Fin = Fout;
//material balance
      xin_c = xout_c;
//energy balance
      Pin = Pout;
//pressure calculation
      Tin = Tout;
//temperature calculation
  
  annotation(obsolete = "Obsolete, removed in version 3.0: not needed, because OpenModelica solves the recycle together with the other equations. Connect the recycle stream directly",
    Documentation(info = "<html><head></head><body><p><b>Obsolete, removed in version 3.0.</b> Outlet pressure, temperature, flow and composition are those of the inlet.</p><p>The block is not needed: OpenModelica solves all equations of a flowsheet together, so a recycle is closed by connecting the stream directly. Give starting values in the recycle stream if the flowsheet does not solve: <code>Tguess</code>, <code>Pg</code>, <code>Fg</code> and <code>zguess</code> (tab Initialization). See the sample flowsheet <code>Sample_Flowsheets/Cavett_Problem.mo</code>, with three recycle loops.</p></body></html>"));
    end RecycleBlock;
