package UNIFACChecks "UNIFAC package: activity coefficients, bubble and dew points and a column, against values calculated outside the library"
  package Pkg "UNIFAC with the groups CH3, CH2, OH and H2O for ethanol and water"
    extends Modelica.Icons.BasesPackage;
    constant Real nuG[2, 4] = {{1, 1, 1, 0}, {0, 0, 0, 1}};
    constant Real RG[4] = {0.9011, 0.6744, 1.0, 0.92};
    constant Real QG[4] = {0.848, 0.54, 1.2, 1.4};
    constant Real aG[4, 4] = {{0, 0, 986.5, 1318}, {0, 0, 986.5, 1318}, {156.4, 156.4, 0, 353.5}, {300, 300, -229.1, 0}};

    model MS
      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.UNIFAC(Ng = 4, nu_cg = nuG, R_g = RG, Q_g = QG, a_gg = aG);
    end MS;

    model Condenser
      extends Simulator.UnitOperations.DistillationColumn.Cond;
      extends Simulator.Files.ThermodynamicPackages.UNIFAC(Ng = 4, nu_cg = nuG, R_g = RG, Q_g = QG, a_gg = aG);
    end Condenser;

    model Tray
      extends Simulator.UnitOperations.DistillationColumn.DistTray;
      extends Simulator.Files.ThermodynamicPackages.UNIFAC(Ng = 4, nu_cg = nuG, R_g = RG, Q_g = QG, a_gg = aG);
    end Tray;

    model Reboiler
      extends Simulator.UnitOperations.DistillationColumn.Reb;
      extends Simulator.Files.ThermodynamicPackages.UNIFAC(Ng = 4, nu_cg = nuG, R_g = RG, Q_g = QG, a_gg = aG);
    end Reboiler;

    model DistColumn
      extends Simulator.UnitOperations.DistillationColumn.DistCol(
        redeclare Condenser condenser(Nc = Nc, C = C),
        redeclare Reboiler reboiler(Nc = Nc, C = C),
        redeclare Tray tray[Nt - 2](each Nc = Nc, each C = C));
    end DistColumn;
  end Pkg;

  model Gammas "Activity coefficients of binary mixtures and of a mixture of three components"
    import Simulator.Files.ThermodynamicFunctions.gammaUNIFAC;
    constant Real three[10, 5] = {{1, 1, 1, 0, 0}, {0, 0, 0, 1, 0}, {1, 0, 0, 0, 1}, {0.9011, 0.6744, 1.0, 0.92, 1.6724}, {0.848, 0.54, 1.2, 1.4, 1.488}, {0, 0, 986.5, 1318, 476.4}, {0, 0, 986.5, 1318, 476.4}, {156.4, 156.4, 0, 353.5, 84}, {300, 300, -229.1, 0, -195.4}, {26.76, 26.76, 164.5, 472.5, 0}} "Ethanol, water, acetone";
    Real binary[2] = gammaUNIFAC(2, cat(1, Pkg.nuG, {Pkg.RG}, {Pkg.QG}, Pkg.aG), {0.1, 0.9}, {0.5, 0.5}, 351);
    Real ternary[3] = gammaUNIFAC(3, three, {0.2, 0.3, 0.5}, {1 / 3, 1 / 3, 1 / 3}, 340);
  equation
    assert(max(abs(binary - {3.3919431221, 1.0356950798})) < 1e-8, "Ethanol/water: activity coefficients differ from the reference");
    assert(max(abs(ternary - {1.2722924821, 1.9911422449, 1.2996281049})) < 1e-8, "Ethanol/water/acetone: activity coefficients differ from the reference");
  end Gammas;

  model Feeds "Bubble point, half vaporised and dew point of ethanol/water at 1 atm"
    import data = Simulator.Files.ChemsepDatabase;
    import Spec = Simulator.Types.FlashSpec;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    Pkg.MS B(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0, F_feed = 100, z_feed = {0.5, 0.5});
    Pkg.MS H(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 0.5, F_feed = 100, z_feed = {0.5, 0.5});
    Pkg.MS D(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.PVF, P_feed = 101325, xvap_feed = 1, F_feed = 100, z_feed = {0.5, 0.5});
    Pkg.MS L(Nc = Nc, C = C, IsFeed = true, FlashSpec = Spec.TVF, T_feed = 350, xvap_feed = 0, F_feed = 100, z_feed = {0.5, 0.5});
  equation
    assert(abs(B.T - 353.2340571) < 1e-4, "Bubble point " + String(B.T) + " K");
    assert(abs(H.T - 354.1263281) < 1e-4 and abs(H.x_pc[2, 1] - 0.3945938) < 1e-5, "Half vaporised: " + String(H.T) + " K, x = " + String(H.x_pc[2, 1]));
    assert(abs(D.T - 357.223862) < 1e-4, "Dew point " + String(D.T) + " K");
    assert(abs(L.P - 89069.8806) < 0.1, "Bubble point at 350 K: " + String(L.P) + " Pa");
  end Feeds;

  model Column "Ethanol/water column, as Examples.Distillation.EthanolWater_NRTL but with UNIFAC in every stage"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    parameter Integer Nc = 2;
    parameter data.GeneralProperties C[Nc] = {eth, wat};
    Pkg.MS S1(Nc = Nc, C = C, IsFeed = true, P_feed = 101325, T_feed = 350, F_feed = 100, z_feed = {0.3, 0.7});
    Pkg.MS S2(Nc = Nc, C = C);
    Pkg.MS S3(Nc = Nc, C = C);
    Pkg.DistColumn B1(Nc = Nc, C = C, Nt = 15, Ni = 1, InT_s = {10});
  equation
    connect(S1.Out, B1.In_s[1]);
    connect(B1.Dist, S2.In);
    connect(B1.Bot, S3.In);
    B1.condenser.P = 101325;
    B1.reboiler.P = 101325;
    B1.RR = 3;
    S3.F_p[1] = 70;
    assert(S2.x_pc[1, 1] < 0.8861, "Distillate beyond the azeotrope of UNIFAC (88.6 mol% ethanol)");
    assert(abs(B1.tray[1].K_c[2] - B1.tray[1].gma_c[2] * B1.tray[1].Pvap_c[2] / B1.tray[1].P) < 1e-8, "K-value on a tray does not follow from its activity coefficient");
  end Column;

  model NoGroups "UNIFAC without the groups of the components: must be rejected"
    import data = Simulator.Files.ChemsepDatabase;
    parameter data.Ethanol eth;
    parameter data.Water wat;
    model MS
      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.UNIFAC;
    end MS;
    MS S1(Nc = 2, C = {eth, wat}, IsFeed = true, P_feed = 101325, T_feed = 350, F_feed = 100, z_feed = {0.5, 0.5});
  end NoGroups;
end UNIFACChecks;
