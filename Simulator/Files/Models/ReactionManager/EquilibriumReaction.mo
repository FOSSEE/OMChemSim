within Simulator.Files.Models.ReactionManager;

model EquilibriumReaction "Model of an equilibrium reaction used in equilibrium reactor"
  //===================================================================================================
  import Simulator.Files.*;
  import data = Simulator.Files.ChemsepDatabase;

  parameter Integer Nr "Number of reactions" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  Integer BC_r[Nr] "Base component of reactions (the limiting reactant, computed by the reactor)";
  parameter Real Coef_cr[Nc, Nr] "Stoichiometric coefficient of components" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  parameter Simulator.Types.EquilibriumConstantSpec KSpec = Simulator.Types.EquilibriumConstantSpec.Constant "How K is given: constant Kg, or a function of temperature with coefficients A and B" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  parameter String Rmode = "" "Deprecated, removed in version 3.0: use KSpec. If set, it overrides KSpec: ''ConstantK'', ''Tempfunc''" annotation(
    Dialog(tab = "Deprecated", group = "Removed in version 3.0"));
protected
  final parameter Simulator.Types.EquilibriumConstantSpec KSpec_used = if Rmode == "ConstantK" then Simulator.Types.EquilibriumConstantSpec.Constant elseif Rmode == "Tempfunc" then Simulator.Types.EquilibriumConstantSpec.TemperatureFunction else KSpec "KSpec, or the value given by the deprecated Rmode" annotation(Evaluate = true);
public
  parameter Real Kg[Nr] "Equilibrium Constant, applicable if KSpec = Constant" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  parameter Real A[Nr,4] = fill(1,Nr,4) "Coefficients A of ln K = (A1 + A2*T + A3*T^2 + A4*ln T)/(B1 + B2*T + B3*T^2 + B4*ln T), applicable if KSpec = TemperatureFunction" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
  parameter Real B[Nr,4] = fill(1,Nr,4) "Coefficients B of ln K = (A1 + A2*T + A3*T^2 + A4*ln T)/(B1 + B2*T + B3*T^2 + B4*ln T), applicable if KSpec = TemperatureFunction" annotation(
    Dialog(tab = "Reactions", group = "Equilibrium Reaction Parameters"));
   Real T;
  //Stochiometry of reactions
  Real Schk_r[Nr];
  //Returns whether the specified stoichiometry is correct
  Real Hf_c[Nc];
  Real Hr_r[Nr];

  
  //Equilibrium Constant
  Real K[Nr](each start=xliqg);
  Real N[Nr](each start= Fg),D[Nr](each start=Fg);
  
  extends Simulator.GuessModels.InitialGuess;
equation
  assert(Rmode == "" or Rmode == "ConstantK" or Rmode == "Tempfunc", "Equilibrium reaction: Rmode = \"" + Rmode + "\" is not one of \"ConstantK\", \"Tempfunc\". Better: leave Rmode empty and set KSpec = Simulator.Types.EquilibriumConstantSpec.Constant or TemperatureFunction.");
 

//Check of stoichiometric balance
  Schk_r = Simulator.Files.Models.ReactionManager.Stoichiometrycheck(Nr, Nc, C[:].MW, Coef_cr);
  for i in 1:Nr loop
    assert(Schk_r[i] > 0.5, "Reaction " + String(i) + " is not balanced: Coef_cr[:, " + String(i) + "] creates " + String(sum(C[:].MW .* Coef_cr[:, i])) + " kg of mass per kmol of reaction. Check the coefficients and their order, which is that of the components in C.", AssertionLevel.warning);
  end for;
//Calculation of Heat of Reaction
  Hf_c[:] = C[:].IGHF .* 1E-3;
//=============================================================================================
  for i in 1:Nr loop
    Hr_r[i] = sum(Hf_c[:] .* Coef_cr[:, i]) / abs(Coef_cr[BC_r[i], i]);
  end for;

if KSpec_used == Simulator.Types.EquilibriumConstantSpec.Constant then
 K = Kg;
 for i in 1:Nr loop
 N[i] =0;
 D[i]=0;
 end for; 
else
 for i in 1:Nr loop
 N[i] = (A[i,1]+A[i,2]*T+A[i,3]*T^2+A[i,4]*log(T));
 D[i] = (B[i,1]+B[i,2]*T+B[i,3]*T^2+B[i,4]*log(T));
end for; 
(K)= exp(N./D);
end if;  

annotation(
    Icon(coordinateSystem(initialScale = 0)),
    Documentation(info = "<html><head></head><body><div>The <b>Equilibrium Reaction</b>&nbsp;defined is used in the equilibrium reactor for the following purposes:</div><div><ul><li>Check if the stoichiometry specified for the reaction is balanced</li><li>Calculate the heat of formation</li><li>Calculate the heat of reaction</li></ul></div><div><br></div>In an equilibrium reaction model, following calculation parameters are defined:<div><ol><li>Number of Reactions (<b>Nr</b>)</li><li>Stoichiometric Coefficient of Components in Reaction (<b>Coef_cr</b>)</li><li>How the Equilibrium Constant is given (<b>KSpec</b>)</li><li>Equilibrium Constant (<b>Kg</b>) (<!--StartFragment--><span style=\"font-size: 12px;\">if KSpec is Constant</span>)</li><li>Temperature function coefficients (<b>A</b> and <b>B</b>)&nbsp;(<span style=\"font-size: 12px;\">if KSpec is TemperatureFunction</span>)</li></ol><div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><span style=\"orphans: auto; widows: auto;\">All the above variables are of type <i>parameter Real </i>except Mode of specifying Equilibrium Constant (<b>KSpec</b>) is of type <a href=\"modelica://Simulator.Types.EquilibriumConstantSpec\">Simulator.Types.EquilibriumConstantSpec</a> (a drop-down list in OMEdit; default Constant):</span></div><!--StartFragment--><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><ol><li><b>Constant</b>: If the equilibrium constant is given directly (<b>Kg</b>)</li><li><b>TemperatureFunction</b>: If the equilibrium constant is calculated from the given function of temperature (<b>A</b>, <b>B</b>)</li></ol><p>The older text option <b>Rmode</b> (<i>\"ConstantK\"</i> or <i>\"Tempfunc\"</i>) still works in version 2.x and overrides KSpec when set; any other text is rejected. It is on the <b>Deprecated</b> tab and will be removed in version 3.0.</p></div><!--EndFragment--><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><br></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\">During simulation, their values can specified directly under&nbsp;<b>Reactions </b>tab<b>&nbsp;</b>by double clicking on the reactor model instance.</div></div></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><br></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><br></div><div><br></div></body></html>"));
end EquilibriumReaction;
