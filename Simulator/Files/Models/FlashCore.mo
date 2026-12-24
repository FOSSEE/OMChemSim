within Simulator.Files.Models;

 partial model FlashCore "Isothermal flash at T and P, without start-value guesses: splits x_pc[1, :] into liquid x_pc[2, :] and vapour x_pc[3, :]"
    //The flash equations shared by Flash (with start-value guesses) and by the cell faces of the
    //discretised PFR (start values from the reactor). Nc and C are set by the model that uses it, and a
    //thermodynamic package must be extended alongside it for the K-values.
    extends Simulator.Files.Models.PhaseProperties;
  equation
//Mole Balance
    F_p[1] = F_p[2] + F_p[3];
    x_pc[1, :] .* F_p[1] = x_pc[2, :] .* F_p[2] + x_pc[3, :] .* F_p[3];
    //Saturated streams (P within 1e-7 of the bubble or dew pressure) are taken as single-phase, so a
    //bubble-point liquid or dew-point vapour is classified the same way whatever the last-digit rounding.
    //When Pbubl is an upper dew point (retrograde), the single phase at or above it is vapour.
    if P >= Pbubl * (1 - 1e-7) and not retrograde then
//below bubble point region
      x_pc[3, :] = zeros(Nc);
      F_p[3] = 0;
    elseif P > Pdew * (1 + 1e-7) and P < Pbubl * (1 - 1e-7) then
//VLE region
      for i in 1:Nc loop
        x_pc[2, i] = x_pc[1, i] ./ (1 + xvap * (K_c[i] - 1));
      end for;
      //Rachford-Rice, solved by bisection in a function (no spurious root at infinite vapour fraction)
      //(x_pc element by element: OpenModelica 1.27 can read the slice x_pc[1, :] from the wrong memory in an array of flashes, such as the PFR's cells)
      xvap = Simulator.Files.ThermodynamicFunctions.RachfordRice(Nc, {x_pc[1, i] for i in 1:Nc}, K_c);
    else
//above dew point region
      x_pc[2, :] = zeros(Nc);
      F_p[2] = 0;
    end if;
  annotation(
    Documentation(info = "<html><head></head><body><p>The equations of the isothermal flash at T and P: the mole balances, and the liquid, two-phase or vapour state from the bubble and dew pressures (with <i>retrograde</i>, the single phase at or above Pbubl is vapour). It has neither a thermodynamic package nor start values: <a href=\"modelica://Simulator.Files.Models.Flash\">Flash</a> adds the start-value guesses, and the <a href=\"modelica://Simulator.UnitOperations.PFR.FaceFlash\">cell faces of the discretised PFR</a> take their start values from the reactor.</p></body></html>"));
  end FlashCore;
