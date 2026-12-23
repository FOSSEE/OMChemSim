within Simulator.Files.Models;

 model Flash "Isothermal flash at T and P: splits the feed x_pc[1, :] into liquid x_pc[2, :] and vapour x_pc[3, :]"
    //Basic flash model, used by the Flash unit operation and by the compressor and expander.
    //Nc and C are set by the model that uses it, and a thermodynamic package must be extended
    //alongside it for the K-values.
    extends Simulator.Files.Models.PhaseProperties(P(start = Pg), T(min = 0, start = Tg), Pbubl(start = Pmin), Pdew(start = Pmax), x_pc(start = {xguess, xg, yg}), F_p(start = {Fg, Fliqg, Fvapg}), xliq(start = xliqg), xvap(start = xvapg));
    extends GuessModels.InitialGuess;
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
      xvap = Simulator.Files.ThermodynamicFunctions.RachfordRice(Nc, x_pc[1, :], K_c);
    else
//above dew point region
      x_pc[2, :] = zeros(Nc);
      F_p[2] = 0;
    end if;
  end Flash;
