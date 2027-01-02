within OMChemSim.Files.Models.ReactionManager;

  model KineticReaction "Model of a kinetic reaction used in PFR or CSTR"
  //===================================================================================================
  import OMChemSim.Files.*;
  import data = OMChemSim.Files.ChemsepDatabase;
  parameter ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
  parameter Integer Nc(start = 2) "Number of components";
  parameter Integer Nr "Number of reactions" annotation (Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Integer BC_r[Nr] "Base component of reactions" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
 //  parameter Integer Comp annotation(
  //   Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  //Number of components involved in the reaction
  parameter Real Coef_cr[Nc, Nr] "Stoichiometric coefficient of the components" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real DO_cr[Nc, Nr] "Forward order of the components" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real RO_cr[Nc, Nr] = zeros(Nc, Nr) "Reverse order of the components (used only with a reverse Arrhenius constant)" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  Real Schk_r[Nr];
  //Returns whether the specified stoichiometry is correct
  Real Hf_c[Nc];
  Real Hr_r[Nr];
  parameter Real Af_r[Nr] "Arrhenius constants of forward reaction" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real Ef_r[Nr] "Activation Energy of the forward reaction" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real Ab_r[Nr] = zeros(Nr) "Arrhenius constants of the reverse reactions (0: irreversible)" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
  parameter Real Eb_r[Nr] = zeros(Nr) "Activation energy of the reverse reactions" annotation(Dialog(tab = "Reactions", group = "Kinetic Reaction Parameters"));
equation
//Check of stoichiometric balance
  Schk_r = Stoichiometrycheck(Nr, Nc, C[:].MW, Coef_cr);
  for i in 1:Nr loop
    assert(Schk_r[i] > 0.5, "Reaction " + String(i) + " is not balanced: Coef_cr[:, " + String(i) + "] creates " + String(sum(C[:].MW .* Coef_cr[:, i])) + " kg of mass per kmol of reaction. Check the coefficients and their order, which is that of the components in C.", AssertionLevel.warning);
  end for;
//Calculation of Heat of Reaction
  Hf_c[:] = C[:].IGHF .* 1E-3;
//=============================================================================================
  for i in 1:Nr loop
    Hr_r[i] = sum(Hf_c[:] .* Coef_cr[:, i]) / abs(Coef_cr[BC_r[i], i]);
    assert(Ab_r[i] <= 0 or sum(abs(RO_cr[:, i])) > 0, "Reaction " + String(i) + " has a reverse Arrhenius constant (Ab_r) but no reverse orders (RO_cr are all 0), so its reverse rate does not depend on the composition.", AssertionLevel.warning);
  end for;

annotation(
    Documentation(info = "<html><head></head><body><div>The <b>Kinetic Reaction</b>&nbsp;defined is used either in the PFR or CSTR for the following purposes:</div><div><ul><li>Check if the stoichiometry specified for the reaction is balanced</li><li>Calculate the heat of formation</li><li>Calculate the heat of reaction</li></ul></div><div><br></div>In a kinetic reaction model, following calculation parameters are defined:<div><ol><li>Number of Reactions (<b>Nr</b>)</li><li>Base Component (<b>BC_r</b>)</li><li>Stoichiometric Coefficient of Components in Reaction (<b>Coef_cr</b>)</li><li>Forward order of the components (<b>DO_cr</b>)</li><li>Arrehenius Constant of Forward Reaction (<b>Af_r</b>)</li><li>Activation Energy of Forward Reaction (<b>Ef_r</b>)</li><li>Reverse order of the components (<b>RO_cr</b>), Arrhenius constant (<b>Ab_r</b>) and activation energy (<b>Eb_r</b>) of the reverse reactions: all zero by default (irreversible reactions). Reverse reactions are used by the <a href=\"modelica://OMChemSim.UnitOperations.PFR.DiscretisedPFR\">discretised PFR</a>; the PFR and the CSTR reject them.</li></ol><div><div style=\"font-size: 12px; orphans: 2; widows: 2;\"><span style=\"orphans: auto; widows: auto;\">All the above variables are of type <i>parameter Real </i>or<i> parameter Integer.</i></span></div><div style=\"font-size: 12px; orphans: 2; widows: 2;\">During simulation, their values can specified directly under&nbsp;<b>Reactions </b>tab<b>&nbsp;</b>by double clicking on the reactor model instance.</div></div></div><div><br></div></body></html>"));
    end KineticReaction;
