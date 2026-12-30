within Simulator.Files.Models;

 model Flash "Isothermal flash at T and P: splits the feed x_pc[1, :] into liquid x_pc[2, :] and vapour x_pc[3, :]"
    //Basic flash model (FlashCore with start-value guesses), used by the Flash unit operation and by the compressor and expander.
    //Nc and C are set by the model that uses it, and a thermodynamic package must be extended
    //alongside it for the K-values.
    extends Simulator.Files.Models.FlashCore(P(start = Pg), K_c(start = K_guess), T(min = 0, start = Tg), Pbubl(start = Pmin), Pdew(start = Pmax), x_pc(start = {xguess, xg, yg}), F_p(start = {Fg, Fliqg, Fvapg}), xliq(start = xliqg), xvap(start = xvapg));
    extends GuessModels.InitialGuess;
    //The flash equations are in FlashCore.
  end Flash;
