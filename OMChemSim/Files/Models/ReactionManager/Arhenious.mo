within OMChemSim.Files.Models.ReactionManager;

    function Arhenious "Function to compute the Arrhenius rate constant"
      extends Modelica.Icons.Function;
    // Reaction rate constant k = A*exp(-E/RT)
      input Integer Nr ;    
      input Real Af_r "To calulate reaction rate for forward reaction (Arrhenius constants of forward reaction)";
      input Real Ef_r "To calculate reaction rate for forward reaction";
      input Real T;
      
      output Real kf_r "reaction rate constants for forward reaction";
      
    algorithm
     
      kf_r := Af_r .* exp(-Ef_r/(8.314*T));
      annotation(
        Documentation(info = "<html><head></head><body><p>k = A<sub>f</sub> exp(-E<sub>f</sub> / (R T)), with E<sub>f</sub> in J/mol, T in K and R = 8.314 J/(mol.K). The unit of k is that of A<sub>f</sub>. Nr is not used.</p></body></html>"));
    end Arhenious;
