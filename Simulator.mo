package Simulator = OMChemSim "Deprecated: old name of OMChemSim, for models made with version 2.1 and earlier. Use OMChemSim"
  annotation(
    version = "2.2.0",
    uses(OMChemSim(version = "2.2.0")),
    conversion(noneFromVersion = "2.1.0"),
    obsolete = "The library Simulator is now called OMChemSim. Replace Simulator. by OMChemSim. in your models; this name will be removed in version 3.0.");
