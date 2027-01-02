within OMChemSim.Files.Models;

 partial model FlashCore "Isothermal flash at T and P, without start-value guesses: splits x_pc[1, :] into liquid x_pc[2, :] and vapour x_pc[3, :]"
    //The flash equations shared by Flash (with start-value guesses) and by the cell faces of the
    //discretised PFR (start values from the reactor). Nc and C are set by the model that uses it, and a
    //thermodynamic package must be extended alongside it for the K-values.
    extends OMChemSim.Files.Models.PhaseProperties;
  equation
//Mole Balance
    F_p[1] = F_p[2] + F_p[3];
    //Saturated streams (P within 1e-7 of the bubble or dew pressure) are taken as single-phase, so a
    //bubble-point liquid or dew-point vapour is classified the same way whatever the last-digit rounding.
    //When Pbubl is an upper dew point (retrograde), the single phase at or above it is vapour.
    //The split is written as if-expressions, not as an if-equation: every variable then has its own
    //explicit equation in each region. With an if-equation, OpenModelica has to iterate on all the phase
    //compositions together with an unknown temperature (2 Nc + 2 unknowns instead of 1).
//Vapour fraction: Rachford-Rice, solved by bisection in a function (no spurious root at infinite vapour fraction)
//(x_pc element by element: OpenModelica 1.27 can read the slice x_pc[1, :] from the wrong memory in an array of flashes, such as the PFR's cells)
    xvap = if P >= Pbubl * (1 - 1e-7) and not retrograde then 0
      elseif P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) then OMChemSim.Files.ThermodynamicFunctions.RachfordRice(Nc, {x_pc[1, i] for i in 1:Nc}, K_c)
      else 1;
//Phase compositions; those of an absent phase are 0. With the vapour fraction from Rachford-Rice they
//satisfy the component balances z = xliq x + xvap y
    for i in 1:Nc loop
      x_pc[2, i] = if P >= Pbubl * (1 - 1e-7) and not retrograde then x_pc[1, i]
        elseif P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) then x_pc[1, i] / (1 + xvap * (K_c[i] - 1))
        else 0;
      x_pc[3, i] = if P >= Pbubl * (1 - 1e-7) and not retrograde then 0
        elseif P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) then K_c[i] * x_pc[1, i] / (1 + xvap * (K_c[i] - 1))
        else x_pc[1, i];
    end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>The equations of the isothermal flash at T and P: the mole balance, the vapour fraction and the phase compositions, for the liquid, two-phase or vapour state from the bubble and dew pressures (with <i>retrograde</i>, the single phase at or above Pbubl is vapour). It has neither a thermodynamic package nor start values: <a href=\"modelica://OMChemSim.Files.Models.Flash\">Flash</a> adds the start-value guesses, and the <a href=\"modelica://OMChemSim.UnitOperations.PFR.FaceFlash\">cell faces of the discretised PFR</a> take their start values from the reactor.</p></body></html>"));
  end FlashCore;
