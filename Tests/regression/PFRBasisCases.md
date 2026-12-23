# PFR rate-basis test cases: OMChemSim and DWSIM

These are the cases in `Tests/regression/models/PFRBasisChecks.mo`. Each one runs the PFR in design
mode (conversion given, volume calculated) and checks the volume against two independent results: a
separate Simpson integration of the design equation and, for first-order rates, the closed-form
volume. They can also be rebuilt in DWSIM, where the PFR works the other way round (volume given,
conversion calculated): enter the volume from the table and compare the conversion of the base
compound with 0.5.

## Running them in OMChemSim

In OMEdit, load the library (`Simulator/package.mo`) and then `Tests/regression/models/PFRBasisChecks.mo`,
open a case (for example `PFRBasisChecks.LiquidMassFrac`) and simulate. The reactor volume is `B.V`;
`Vsimpson` and `Vclosed` hold the two checks, and the simulation stops with an assertion if either
differs from `B.V` by more than 1e-6 (relative). From the command line:
`python Tests/regression/regression.py --filter PFRBasisChecks`.

## The three systems

All feeds use Raoult's law (ideal liquid, ideal-gas vapour). The base compound is the first one listed;
all cases are isothermal with no pressure drop, and every rate is irreversible with E = 0, so k = A.

| System | Reaction | Feed | T, P | Phase |
|---|---|---|---|---|
| A | ethylene oxide + water → ethylene glycol | 100 mol/s: 20 % ethylene oxide, 80 % water | 300 K, 1 bar | liquid |
| B | n-butane → isobutane (no change in moles) | 10 mol/s: 50 % n-butane, 50 % nitrogen (inert) | 400 K, 1 bar | vapour |
| C | ethane → ethylene + hydrogen (moles increase) | 10 mol/s: 50 % ethane, 50 % nitrogen (inert) | 1000 K, 1 bar | vapour |

## The cases

The rate of the base compound is -r_A = k ∏ b_i^order_i in mol/(m3.s), where b_i is each component's
value in the basis: molar concentration in mol/m3, mass concentration in kg/m3, or mole or mass
fraction of the reacting phase. "Conversion expected in DWSIM" is what a correct calculation gives at
the OMChemSim volume (see the notes below); "if DWSIM works as its code reads" applies the factors in
DWSIM's `GetConvFactors` (`DWSIM.UnitOperations/Reactors/BaseReactor.vb`) as they are written.

| # | Case | System | Phase | Basis | Orders | k | OMChemSim volume for X = 0.5 (m3) | Conversion expected in DWSIM | If DWSIM works as its code reads |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `LiquidMolarConc` | A | Liquid | Molar concentration | 1 (base only) | 1e-3 1/s | 1.71625 | 0.516 | 0.516 |
| 2 | `LiquidMassConc` | A | Liquid | Mass concentration | 1 (base only) | 1e-2 mol/(kg.s) | 3.89591 | 0.516 | ≈ 1.000 |
| 3 | `LiquidMoleFrac` | A | Liquid | Mole fraction | 1 (base only) | 10 mol/(m3.s) | 6.54518 | 0.500 | 0.500 |
| 4 | `LiquidMassFrac` | A | Liquid | Mass fraction | 1 (base only) | 10 mol/(m3.s) | 3.65399 | 0.500 | ≈ 1.000 |
| 5 | `LiquidMolarConc2` | A | Liquid | Molar concentration | 1 (EO), 1 (water) | 1e-7 m3/(mol.s) | 0.571807 | 0.532 | 0.532 |
| 6 | `LiquidMassConc2` | A | Liquid | Mass concentration | 1 (EO), 1 (water) | 1e-4 m3.mol/(kg2.s) | 0.720504 | 0.532 | ≈ 1.000 |
| 7 | `LiquidMoleFrac2` | A | Liquid | Mole fraction | 1 (EO), 1 (water) | 10 mol/(m3.s) | 8.30455 | 0.500 | 0.500 |
| 8 | `LiquidMassFrac2` | A | Liquid | Mass fraction | 1 (EO), 1 (water) | 10 mol/(m3.s) | 6.33801 | 0.500 | ≈ 1.000 |
| 9 | `MixtureMassConc` | A | Mixture | Mass concentration | 1 (base only) | 1e-2 mol/(kg.s) | 3.89591 | 0.516 | ≈ 1.000 |
| 10 | `MixtureMoleFrac` | A | Mixture | Mole fraction | 1 (base only) | 10 mol/(m3.s) | 6.54518 | 0.500 | 0.500 |
| 11 | `MixtureMassFrac` | A | Mixture | Mass fraction | 1 (base only) | 10 mol/(m3.s) | 3.65399 | 0.500 | ≈ 1.000 |
| 12 | `VapourMolarConc` | B | Vapour | Molar concentration | 1 (base only) | 0.1 1/s | 2.30513 | 0.500 | 0.500 |
| 13 | `VapourMassConc` | B | Vapour | Mass concentration | 1 (base only) | 1 mol/(kg.s) | 3.96601 | 0.500 | ≈ 1.000 |
| 14 | `VapourMoleFrac` | B | Vapour | Mole fraction | 1 (base only) | 1 mol/(m3.s) | 6.93147 | 0.500 | 0.500 |
| 15 | `VapourMassFrac` | B | Vapour | Mass fraction | 1 (base only) | 1 mol/(m3.s) | 5.13613 | 0.500 | ≈ 1.000 |
| 16 | `CrackingMoleFrac` | C | Vapour | Mole fraction | 1 (base only) | 1 mol/(m3.s) | 7.89721 | 0.500 | 0.500 |
| 17 | `CrackingMassFrac` | C | Vapour | Mass fraction | 1 (base only) | 1 mol/(m3.s) | 6.69455 | 0.500 | ≈ 1.000 |

## Setting a case up in DWSIM

1. Compounds as in the system table; property package **Raoult's Law**.
2. Feed stream: temperature, pressure, molar flow and mole fractions as in the system table.
3. Reaction (kinetic): stoichiometry as in the system table (−1 for reactants, +1 for products,
   0 for nitrogen), **base compound** the first one, **direct orders** as in the case table
   (0 for every other compound), **reverse orders** 0 with A_reverse = 0, **A_forward = k**, **E_forward = 0**.
   Make sure the reaction's temperature range (Tmin to Tmax) contains the feed temperature: DWSIM sets
   the rate to zero outside it. **Reaction phase** as in the case table (Liquid, Vapor or Mixture),
   **basis** as below, **concentration unit mol/m3** and **rate unit mol/[m3.s]** in every case
   (k in the table is in SI for its basis).
4. PFR: **isothermal**, **volume** from the table, length 1 m, no catalyst (loading 0) and a
   **user-defined pressure drop of 0**. Without the last setting DWSIM computes a pipe-flow pressure
   drop (Beggs and Brill) from the length and diameter, which changes the vapour concentrations.
5. Read the conversion of the base compound.

| OMChemSim basis | DWSIM basis (its `ReactionBasis` enumeration; the reaction editor may label it a little differently) |
|---|---|
| MolarConcentration | MolarConc |
| MassConcentration | MassConc |
| MoleFraction | MolarFrac |
| MassFraction | MassFrac |

## Notes on the comparison

- **Fraction bases (mole and mass fraction)** need no density, and OMChemSim's design equation is exact
  for them, even when the number of moles changes (system C). DWSIM integrates along the volume, so
  it should give 0.500 as well, apart from the round-off of its volume steps.
- **Concentration bases in the liquid (cases 1, 2, 5, 6 and 9)** depend on the liquid density. OMChemSim's
  design equation uses the inlet volumetric flow all along the reactor (constant density), while DWSIM
  recalculates the density at each volume step. With OMChemSim's own component densities, that gives
  the 0.516 and 0.532 in the table, so expect a few percent more than 0.5. DWSIM's density model also
  differs from OMChemSim's: if DWSIM's inlet liquid volumetric flow Q is not 2.476e-3 m3/s, the
  first-order cases at constant density give X = 1 − exp(−k V / Q) for molar concentration and
  X = 1 − exp(−k V MW_A / (1000 Q)) for mass concentration (MW_A = 44.05 kg/kmol).
- **Vapour concentration bases (cases 12 and 13)** compare directly: the gas is ideal in both programs,
  and with no change in moles the volumetric flow stays at 0.3326 m3/s.
- **The mass bases in DWSIM** appear to be converted the wrong way: mass concentration uses a factor
  1000/MW of the phase, where C_i MW_i/1000 is needed, and mass fraction uses ρ 1000/MW (liquid) or
  R T/P 1000/MW (vapour), where x_i MW_i/MW of the phase is needed. Read as written, in these cases they make the rate
  from about 20 times (vapour, mass fraction) to about 10^9 times (liquid, mass fraction) too large, and the
  conversion reaches about 1. If DWSIM shows that,
  the cases above give a reproducible report for its developers.
- **A known limitation of OMChemSim's PFR, not covered by the tests:** with a concentration basis and a
  change in moles, the constant volumetric flow is only an approximation. For example, system C with
  molar concentrations and k = 0.1 1/s: OMChemSim gives 5.76283 m3 for X = 0.5, but with the gas
  expanding along the reactor (as DWSIM calculates it) the conversion at that volume is 0.4595. Solving
  the balances along the reactor (an axially discretised PFR) would remove this approximation.
