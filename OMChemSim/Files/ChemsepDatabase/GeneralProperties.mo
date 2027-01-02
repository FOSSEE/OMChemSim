within OMChemSim.Files.ChemsepDatabase;

record GeneralProperties "Thermophysical properties of a component"
    extends Modelica.Icons.Record;
  parameter Integer SN "Serial Number";
  parameter String name "Compound Name";
  parameter String CAS "CAS Number";
  parameter Real Tc (unit="K") "Critical Temperature";
  parameter Real Pc (unit="Pa") "Critical Pressure";
  parameter Real Vc (unit="m3/kmol") "Critical Volume";
  parameter Real Cc (unit="1") "Critical Compressibility Factor";
  parameter Real Tb (unit="K") "Boiling Point Temperature";
  parameter Real Tm (unit="K") "Melting Point Temperature";
  parameter Real TT (unit="K") "Triple Point Temperature";
  parameter Real TP (unit="Pa") "Triple Point Pressure";
  parameter Real MW (unit="kg/kmol") "Molecular Weight";
  parameter Real LVB (unit="m3/kmol") "Liquid Molar Volume at Normal Boiling Point";
  parameter Real AF (unit="1") "Acentric Factor";
  parameter Real SP "Solubility Parameter, (J/m3)^0.5";
  parameter Real DM (unit="C.m") "Dipole Moment";
  parameter Real SH (unit="J/kmol") "Absolute Enthalpy";
  parameter Real IGHF (unit="J/kmol") "Standard Heat of Formation";
  parameter Real GEF (unit="J/kmol") "Gibbs Energy of Formation";
  parameter Real AS (unit="J/(kmol.K)") "Absolute Entropy";
  parameter Real HFMP (unit="J/kmol") "Heat of Fusion at Melting Point";
  parameter Real HOC (unit="J/kmol") "Heat of Combustion";
  parameter Real UniquacR (unit="1") "UNIQUAC r";
  parameter Real UniquacQ (unit="1") "UNIQUAC q";
  parameter Real LiqDen[6] "Liquid Density Coefficients: equation number and coefficients (the correlation gives kmol/m3)";
  parameter Real VP[6] "Vapor Pressure Coefficients: equation number and coefficients (the correlation gives Pa)";
  parameter Real LiqCp[6] "Liquid Heat Capacity Coefficients: equation number and coefficients (the correlation gives J/(kmol.K))";
  parameter Real LiqCpT[2](each unit="K") = {0, 0} "Lowest and highest temperature of the fitted range of LiqCp; {0, 0}: not given, no limits";
  parameter Real HOV[6] "Heat of Vaporization Coefficients: equation number and coefficients (the correlation gives J/kmol)";
  parameter Real VapCp[6] "Ideal Gas Heat Capacity Coefficients: equation number and coefficients (the correlation gives J/(kmol.K))";
  parameter Real LiqVis[6] "Liquid Viscosity Coefficients: equation number and coefficients (the correlation gives Pa.s)";
  parameter Real VapVis[6] "Vapor Viscosity Coefficients: equation number and coefficients (the correlation gives Pa.s)";
  parameter Real LiqK[6] "Liquid Thermal Conductivity Coefficients: equation number and coefficients (the correlation gives W/(m.K))";
  parameter Real VapK[6] "Vapor Thermal Conductivity Coefficients: equation number and coefficients (the correlation gives W/(m.K))";
  parameter Real Racketparam (unit="1") "Rackett Parameter";
  parameter Real ChaoSeadAF (unit="1") "Chao-Seader Acentric Factor";
  parameter Real ChaoSeadSP "Chao-Seader Solubility Parameter, (J/m3)^0.5";
  parameter Real ChaoSeadLV (unit="m3/kmol") "Chao-Seader Liquid Volume";
  parameter Real AVP[6] "Antoine Vapor Pressure Coefficients: equation number and coefficients (the correlation gives Pa)";
  parameter Real Sigma[6] "Surface Tension Coefficients: equation number and coefficients (the correlation gives N/m)";
  annotation(
    Documentation(info = "<html><head></head><body><div>This record declares the thermophysical properties that are available for the components of the ChemSep database.</div><div><br></div>In this record, variables for the following properties are defined:<div><br><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\"><caption align=\"bottom\"><br></caption><caption align=\"bottom\"><br></caption><tbody><tr><th>Variables</th><th>Description</th><th>Units</th></tr><tr><td>SN</td><td>Serial Number</td><td>Not Applicable</td></tr><tr><td>name</td><td>Name of the Compound</td><td>Not Applicable</td></tr><tr><td>CAS</td><td>CAS ID</td><td>Not Applicable</td></tr><tr><td>Tc</td><td>Critical Temperature</td><td>K </td></tr><tr><td>Pc</td><td>Critical Pressure</td><td>Pa</td></tr><tr><td>Vc</td><td>Critical Volume</td><td>m3/kmol</td></tr><tr><td>Cc</td><td>Critical Compressibility Factor</td><td>No Units</td></tr><tr><td>Tb</td><td>Boiling Point Temperature</td><td>K </td></tr><tr><td>Tm</td><td>Melting Point Temperature</td><td>K </td></tr><tr><td>TT</td><td>Triple Point Temperature</td><td>K </td></tr><tr><td>TP</td><td>Triple Point Pressure</td><td>Pa</td></tr><tr><td>MW</td><td>Molecular Weight</td><td>kg/kmol</td></tr><tr><td>LVB</td><td>Liquid Molar Volume at Normal Boiling Point</td><td>m3/kmol</td></tr><tr><td>AF</td><td>Acentric Factor</td><td>No Units</td></tr><tr><td>SP</td><td>Solubility Parameter</td><td>(J/m3)^0.5</td></tr><tr><td>DM</td><td>Dipole Moment</td><td>C.m</td></tr><tr><td>SH</td><td>Absolute Enthalpy</td><td>J/kmol</td></tr><tr><td>IGHF</td><td>Standard Heat of Formation</td><td>J/kmol</td></tr><tr><td>GEF</td><td>Gibbs Energy of Formation</td><td>J/kmol</td></tr><tr><td>AS</td><td>Absolute Entropy</td><td>J/(kmol.K)</td></tr><tr><td>HFMP</td><td>Heat of Fusion at Melting Point</td><td>J/kmol</td></tr><tr><td>HOC</td><td>Heat of Combustion</td><td>J/kmol</td></tr><tr><td>UniquacR</td><td>UNIQUAC R</td><td>No Units</td></tr><tr><td>UniquacQ</td><td>UNIQUAC Q</td><td>No Units</td></tr><tr><td>Racketparam</td><td>Rackett parameter</td><td>No Units</td></tr><tr><td>ChaoSeadAF</td><td>Chao-Seader Acentric Factor</td><td>No Units</td></tr><tr><td>ChaoSeadSP</td><td>Chao-Seader Solubility Parameter</td><td>(J/m3)^0.5</td></tr><tr><td>ChaoSeadLV</td><td>Chao-Seader Liquid Volume</td><td>m3/kmol</td></tr></tbody></table>Additionally, array variables for the following temperature dependent properties are also defined.</div><div><br><table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
  <tbody>
   <tr><th>Variables</th><th>Description</th><th>Units</th></tr>
    <tr><td>LiqDen[6]<span class=\"Apple-tab-span\" style=\"white-space:pre\">	</span>&nbsp;</td>
    <td>Liquid Density Coefficients &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;&nbsp;</td>
    <td>kmol/m3 &nbsp; &nbsp; &nbsp; &nbsp;</td>
  </tr>
     <tr>
    <td>VP[6]</td>
    <td>Vapor Pressure Coefficients</td>
    <td>Pa</td>
  </tr>  
   <tr>
    <td>LiqCp[6]</td>
    <td>Liquid Heat Capacity Coefficients</td>
    <td>J/(kmol.K)</td>
  </tr><tr>
    <td>LiqCpT[2]</td>
    <td>Lowest and highest temperature of the fitted range of LiqCp</td>
    <td>K</td>
  </tr>     <tr>
    <td>HOV[6]</td>
    <td>Heat of Vaporization Coefficients</td>
    <td>J/kmol</td>
  </tr>
     <tr>
    <td>VapCp[6]</td>
    <td>Ideal Gas Heat Capacity Coefficients</td>
    <td>J/(kmol.K)</td>
  </tr>       <tr>
    <td>LiqVis[6]</td>
    <td>Liquid Viscosity Coefficients</td>
    <td>Pa.s</td>
  </tr>
   <tr>
    <td>VapVis[6]</td>
    <td>Vapor Viscosity Coefficients</td>
    <td>Pa.s</td>
  </tr>
   <tr>
    <td>LiqK[6]</td>
    <td>Liquid Thermal Conductivity Coefficients</td>
    <td>W/(m.K)</td>
  </tr>
   <tr>
    <td>VapK[6]</td>
    <td>Vapor Thermal Conductivity Coefficients</td>
    <td>W/(m.K)</td></tr>
    <tr>
    <td>AVP[6]</td>
    <td>Antoine Vapor Pressure Coefficients</td>
    <td>Pa</td></tr>
    <tr>
    <td>Sigma[6]</td>
    <td>Surface Tension Coefficients</td>
    <td>N/m</td></tr>
    </tbody></table><br></div><div>

The first element of a coefficient array is the number of the ChemSep equation, and the others are its coefficients A to E. The equations are listed in the documentation of <a href=\"modelica://OMChemSim.Files.ThermodynamicFunctions.Correlation\">Correlation</a>. A single value of 0 can mean that ChemSep has no data; equation number 0 always does.</div></body></html>"));
end GeneralProperties;
