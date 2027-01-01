within Simulator.Files.ThermodynamicFunctions;

 function TowUNIQUAC "Interaction terms tau of the UNIQUAC model"
  extends Modelica.Icons.Function;
  input Integer Nc;
  input  Real a_cc[Nc,Nc];
  input Real T;
  output Real tau_cc[Nc,Nc](each start = 1);
  
  protected  Real R = 1.98721;
  algorithm
  
    for i in 1:Nc  loop
      for j in 1:Nc  loop
        tau_cc[i,j] := exp(-a_cc[i,j]/(R * T));
      end for;
    end for;
  annotation(
    Documentation(info = "<html><head></head><body><p>&tau;<sub>ij</sub> = exp(-a<sub>ij</sub> / (R T)), with a<sub>ij</sub> in cal/mol and R = 1.98721 cal/(mol.K).</p></body></html>"));
end TowUNIQUAC ;
