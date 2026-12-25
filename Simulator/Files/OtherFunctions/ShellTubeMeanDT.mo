within Simulator.Files.OtherFunctions;

function ShellTubeMeanDT "Effective mean temperature difference of a shell and tube heat exchanger"
  extends Modelica.Icons.Function;
  input Real dT(unit = "K") "Hot inlet minus cold inlet temperature";
  input Real UA(unit = "W/K") "Overall heat transfer coefficient x total area";
  input Real Ch(unit = "W/K") "Heat capacity flow of the hot fluid";
  input Real Cc(unit = "W/K") "Heat capacity flow of the cold fluid";
  input Real shellPasses "Total number of shell passes";
  input Real tubePasses "Tube passes per shell";
  input Boolean counterCurrent "Direction of flow; only used with one tube pass";
  output Real dTm(unit = "K") "Heat transferred / UA";
protected
  Real Cmin = max(min(Ch, Cc), 1e-6);
  Real r = min(Cmin / max(max(Ch, Cc), 1e-6), 1) "Ratio of the heat capacity flows";
  Real NTU = max(UA / Cmin, 1e-6);
  Real g;
  Real e1 "Effectiveness of one shell pass";
  Real q;
  Real E;
  Real eps "Effectiveness";
algorithm
  if tubePasses > 1.5 then
//One shell pass with two or more tube passes, for its share of the NTU
    g := sqrt(1 + r ^ 2);
    e1 := 2 / (1 + r + g / tanh(NTU / shellPasses * g / 2));
//Shell passes in series, with the fluids in overall counter-current. E = (1 - ((1 - e1)/(1 - r e1))^N)/(1 - r); near
//r = 1, where that is 0/0, its series
    q := e1 / max(1 - e1, 1e-12);
    if (1 - r) * q < 1e-4 then
      E := shellPasses * q * (1 - (shellPasses + 1) / 2 * (1 - r) * q + (shellPasses + 1) * (shellPasses + 2) / 6 * ((1 - r) * q) ^ 2);
    else
      E := (1 - (1 + (1 - r) * q) ^ (-shellPasses)) / (1 - r);
    end if;
    eps := E / (1 + r * E);
  elseif counterCurrent then
//One tube pass: true counter-current flow
    q := NTU * (1 - r);
    E := if q < 1e-4 then NTU * (1 - q / 2 + q ^ 2 / 6) else (1 - exp(-q)) / (1 - r);
    eps := E / (1 + r * E);
  else
    eps := (1 - exp(-NTU * (1 + r))) / (1 + r);
  end if;
  dTm := eps / NTU * dT;
  annotation(
    Documentation(info = "<html><head></head><body><p>Mean temperature difference dTm, so that the heat transferred is UA dTm, from the effectiveness-NTU relations (for example Incropera and DeWitt, Fundamentals of Heat and Mass Transfer):</p><ul><li>two or more tube passes: one or more shell passes in series, overall counter-current; the shell fluid is taken as mixed and U and the heat capacities as constant. The direction of flow makes no difference within a shell pass;</li><li>one tube pass: counter-current or co-current flow.</li></ul><p>This is the logarithmic mean temperature difference for counter-current flow times the usual correction factor F, but it is defined for every UA and every pair of heat capacity flows. The formula for F from the outlet temperatures has roots and logarithms that become invalid while a solver is still searching for these temperatures.</p></body></html>"));
end ShellTubeMeanDT;
