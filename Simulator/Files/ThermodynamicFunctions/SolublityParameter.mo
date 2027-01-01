within Simulator.Files.ThermodynamicFunctions;

   function SolublityParameter "Function to compute the Solubility Parameter"
   extends Modelica.Icons.Function;
   
   input Integer Nc;
   input Real V_c[Nc];
   input Real SP_c[Nc];
   input Real x_c[Nc];
   
   output Real S;
   protected Real Vs,V;
   
   algorithm
     
     V := sum(x_c[:] .* V_c[:]);
     Vs :=   sum(x_c[:] .* V_c[:] .* SP_c[:]);
     
     if(V==0) then
     S :=0;
     else
     S := Vs / V;
     end if;
     annotation(
       Documentation(info = "<html><head></head><body><p>Solubility parameter of a mixture, averaged by volume: &Sigma; x<sub>i</sub> V<sub>i</sub> &delta;<sub>i</sub> / &Sigma; x<sub>i</sub> V<sub>i</sub>.</p><p>The library no longer uses it. It is kept for existing models.</p></body></html>"));
   end SolublityParameter;
