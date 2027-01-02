within OMChemSim.GuessModels;

model InitialGuess "Start values from guesses of pressure, flow, temperature and composition"

   //Inputs Required to generate Guess Values
      extends GuessInput;
      parameter Integer Nc(start = 2) "Number of components";
      parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
      parameter Boolean HalfVapourGuess = false "Guess the temperature at which the mixture is half vaporised and a vapour fraction of 0.5 (for mixtures with a supercritical gas, where the default guess temperature is far too low)" annotation(Evaluate = true);
      parameter Real zguess[Nc] = fill(1 / Nc, Nc) "Composition guess (mole fractions), used only for start values; default equimolar" annotation(Dialog(tab = "Initialization"));
      parameter Real Tguess(unit = "K") = 0 "Temperature guess, used only for start values; 0 (default): estimated from the bubble and dew temperatures at Pg" annotation(Dialog(tab = "Initialization"));
      //==========================================================================================
      //Guess variables for Pressures and Temperatures
      protected
      parameter Real xguess[Nc](each fixed = false);
       parameter Real Tg(fixed = false);
       parameter Real Temp(fixed = false, start = 300);
       parameter Real Pxc[Nc](each fixed = false), Pxm[Nc](each fixed = false);
       parameter Real Px(fixed = false);
       parameter Real Pmin(fixed = false), Pmax(fixed = false);
       parameter Real Tc[Nc](each fixed = false);
       parameter Real Psatt[Nc](each fixed = false);
       parameter Real Psatbg[Nc](each fixed = false);
       parameter Real Psatdg[Nc](each fixed = false);
       parameter Real Tbg(fixed = false, start = sum(C[:].Tb) / Nc, min = 1) "Bubble temperature at Pg";
       parameter Real Tdg(fixed = false, start = sum(C[:].Tb) / Nc, min = 1) "Dew temperature at Pg";
      
     //Guess Variables for Enthalpies
       parameter Real Htotg(fixed = false);
       parameter Real Hliqg(fixed = false);
       parameter Real Hvapg(fixed = false);
       parameter Real Hmixg(fixed = false);
       parameter Real Hcompg[Nc](each fixed = false);
       parameter Real Hcomplg[Nc](each fixed = false);
       parameter Real Hcompvg[Nc](each fixed = false);
      //Guess variables for MoleFractions
      parameter Real ymol[Nc](each fixed = false), xmol[Nc](each fixed = false);
      parameter Real xg[Nc](each fixed = false), yg[Nc](each fixed = false);
      
      //Guess for VLE variables
      parameter Real xvapg(fixed = false), xliqg(fixed = false);
      parameter Real Beta(fixed = false), Alpha(fixed = false);
      parameter Real K_guess[Nc](each fixed = false);
     
      //Flow Rate-Guess
      parameter Real Fliqg(fixed = false), Fvapg(fixed = false);
      constant Real PaPerK(final unit = "Pa/K") = 1 "Gives both branches of the bubble and dew temperature equations the same unit";
    
      //======================================================================================
    initial equation
//Guessed composition, normalised so that it sums to 1
      xguess = zguess / sum(zguess);
//If-expressions, not if-equations: OpenModelica would evaluate the condition while translating, and Tguess (the
//temperature of a feed) could not be changed between two runs
//Guessed temperature: given by the user; or, with HalfVapourGuess, between the bubble and dew temperatures (unlike
//their average it is not pulled far down by a supercritical component); or their average
      Temp = if Tguess > 0 then Tguess elseif HalfVapourGuess then OMChemSim.GuessModels.HalfVapourTemperature(C[:].VP, xguess, Pg, Tbg, Tdg) else (Tbg + Tdg) / 2;
//Bubble and dew temperatures at Pg. Only needed to estimate the temperature: at a high pressure they may not exist
      0 = if Tguess > 0 then (Tbg - Tguess) * PaPerK else sum(xguess[:] .* Psatbg[:]) - Pg;
      0 = if Tguess > 0 then (Tdg - Tguess) * PaPerK else 1 / sum(xguess[:] ./ Psatdg) - Pg;
      for i in 1:Nc loop
        Psatbg[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, Tbg);
        Psatdg[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, Tdg);
      end for;
//Guessed phase flows, from the guessed vapour fraction (Beta; Alpha = 1 - Beta)
      Fliqg = Alpha * Fg;
      Fvapg = Beta * Fg;
//============================================================================
      Tc = C.Tc;
      for i in 1:Nc loop
        Psatt[i] = OMChemSim.Files.ThermodynamicFunctions.Psat(C[i].VP, Temp);
        K_guess[i] = Psatt[i] / Pg;
      end for;
      xliqg = 1 - xvapg;
//=============================================================================
//With HalfVapourGuess, Temp is where the guessed feed is half vaporised, so the phase compositions below follow from
//Raoult's law and sum to 1
      xvapg = if HalfVapourGuess and Tguess <= 0 then 0.5 elseif Pg >= Pmax then 0 elseif Pg >= Pmin then (Pg - Pmin) / (Pmax - Pmin) else 1;
//==============================================================================
      if xvapg > 1 then
        Beta = 1;
      elseif xvapg < 0 then
        Beta = 0;
      else
        Beta = xvapg;
      end if;
      Alpha = 1 - Beta;
      for i in 1:Nc loop
        if xguess[i] > 0 then
          if Beta > 0 and Beta < 1 then
            ymol[i] = xguess[i] * K_guess[i] / ((K_guess[i] - 1) * xvapg + 1);
          elseif Beta >= 1 then
            ymol[i] = xguess[i];
          else
            ymol[i] = 0;
          end if;
          if Beta > 0 and Beta < 1 then
            xmol[i] = ymol[i] / K_guess[i];
          elseif Beta <= 0 then
            xmol[i] = xguess[i];
          else
            xmol[i] = 0;
          end if;
        else
          xmol[i] = 0;
          ymol[i] = 0;
        end if;
      end for;
      for i in 1:Nc loop
        if xmol[i] < 0 then
          xg[i] = 0;
        elseif xmol[i] > 1 then
          xg[i] = 1;
        else
          xg[i] = xmol[i];
        end if;
        if ymol[i] < 0 then
          yg[i] = 0;
        elseif ymol[i] > 1 then
          yg[i] = 1;
        else
          yg[i] = ymol[i];
        end if;
      end for;
//Algorithm for computing the minimum pressure and maximum pressure of the system
      for i in 1:Nc loop
        Pxc[i] = xguess[i] / Psatt[i];
      end for;
      Px = sum(Pxc[:]);
      Pmin = 1 / Px;
      for i in 1:Nc loop
        Pxm[i] = xguess[i] * Psatt[i];
      end for;
      Pmax = sum(Pxm[:]);
//Generating the temperature in case of PH Flash
      Tg = Temp;
      Htotg = Hmixg;
      for i in 1:Nc loop
        Hcompg[i] = xguess[i] * Htotg;
        Hcomplg[i] = OMChemSim.Files.ThermodynamicFunctions.HLiqId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Temp);
        Hcompvg[i] = OMChemSim.Files.ThermodynamicFunctions.HVapId(C[i].SH, C[i].VapCp, C[i].HOV, C[i].Tc, Temp);
      end for;
//Phase enthalpies from the guessed phase compositions; the mixture weights them by the guessed vapour fraction
      Htotg = Alpha * Hliqg + Beta * Hvapg;
      Hliqg = sum(xg .* Hcomplg);
      Hvapg = sum(yg .* Hcompvg);
    equation
  annotation(
    Documentation(info = "<html><head></head><body><p>Calculates start values for temperatures, flows, compositions, vapour fraction and enthalpies with Raoult's law. The streams and unit operations extend it. The guesses are on the tab <b>Initialization</b>:</p><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><tr><th>Parameter</th><th>Guess of</th><th>Default</th></tr><tr><td>Pg</td><td>Pressure, Pa</td><td>101325</td></tr><tr><td>Fg</td><td>Molar flow, mol/s</td><td>60</td></tr><tr><td>Tguess</td><td>Temperature, K</td><td>0: average of the bubble and dew temperatures at Pg</td></tr><tr><td>zguess</td><td>Mole fractions</td><td>Equimolar</td></tr></table><p>They do not change the solution. If a flowsheet does not solve, give values close to the expected ones, above all Pg when the pressure is far from 1 atm.</p></body></html>"));
end InitialGuess;
