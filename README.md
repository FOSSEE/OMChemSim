<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo/omchemsim-logo-dark.svg">
    <img src="docs/images/logo/omchemsim-logo-light.svg" alt="OMChemSim" width="480">
  </picture>
</p>

[![Tests](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FFOSSEE%2FOMChemSim%2Fbadges%2Ftests.json)](https://github.com/FOSSEE/OMChemSim/actions/workflows/regression.yml)
[![Model coverage](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FFOSSEE%2FOMChemSim%2Fbadges%2Fcoverage.json)](Tests/regression/README.md)
[![OpenModelica](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FFOSSEE%2FOMChemSim%2Fbadges%2Fopenmodelica.json)](https://openmodelica.org/)
[![MSL](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FFOSSEE%2FOMChemSim%2Fbadges%2Fmsl.json)](https://github.com/modelica/ModelicaStandardLibrary/releases/tag/v4.0.0)
[![Documentation Status](https://readthedocs.org/projects/simulator-documentation/badge/?version=latest)](https://omchemsim.readthedocs.io/en/latest/)
[![License: BSD-3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](LICENSE)

# OMChemSim: OpenModelica Chemical Simulator

OMChemSim is an open-source library of chemical process models written in Modelica. You can use it to build and simulate steady-state process flowsheets, and to generate binary phase envelopes, in [OpenModelica](https://openmodelica.org/).

It is developed and maintained by Prof. Kannan M. Moudgalya's research group at [FOSSEE](https://fossee.in/), IIT Bombay.

## Features

- **Compound database:** pure-component properties for over 600 compounds, from the ChemSep database
- **Thermodynamic packages:** Raoult's Law, Peng-Robinson (1976 and 1978), Soave-Redlich-Kwong, Peng-Robinson/Lee-Kesler, Lee-Kesler-Plocker, NRTL, Wilson, UNIQUAC, UNIFAC, Grayson-Streed
- **Unit operations:** Mixer, Splitter, Heater, Cooler, Heat Exchanger, Valve, Orifice Plate, Centrifugal Pump, Adiabatic Compressor and Expander, Flash, Compound Separator, Shortcut Column, Distillation Column, Absorption Column, Conversion, Equilibrium, CSTR and PFR reactors
- **Binary phase envelopes** with Peng-Robinson, Soave-Redlich-Kwong, Lee-Kesler-Plocker, NRTL, Wilson, UNIQUAC and UNIFAC
- **Worked examples** for every unit operation, plus sample flowsheets; flash, valve, compressor, cooler and distillation also have examples with non-ideal thermodynamics (PR, SRK, PR 1978, PR/LK, LKP, NRTL, Wilson, UNIQUAC)

## Requirements

- [OpenModelica](https://openmodelica.org/download/) (tested with **1.27.2**)
- Modelica Standard Library **4.0.0**

## Getting started

1. Clone the repository:
   ```bash
   git clone https://github.com/FOSSEE/OMChemSim.git
   ```
2. Open OMEdit and load the library: **File → Open Model/Library File(s)** → `OMChemSim/package.mo`.
3. In the Libraries Browser, open an example, for example `OMChemSim.Examples.Flash.FlashSimulation`, and click **Simulate**.

Up to version 2.1 the library was called `Simulator`. To update an older model, replace `Simulator.` with `OMChemSim.` in it. To use it unchanged, load `OMChemSim/package.mo` and then `Simulator.mo`. The old name will be removed in version 3.0.

To build your own flowsheet, start from one of the models in `OMChemSim/Examples` and follow the [User Guide](https://omchemsim.readthedocs.io/en/latest/).

## Repository layout

| Folder | Contents |
|---|---|
| `OMChemSim/` | The Modelica library (open `package.mo`) |
| `OMChemSim/Examples/` | One example simulation per unit operation |
| `Simulator.mo` | The old name of the library, for models made with version 2.1 or earlier (deprecated) |
| `Sample_Flowsheets/` | Complete process flowsheets |
| `Tests/regression/` | Regression test suite |
| `docs/` | Source of the documentation on Read the Docs |

## Testing

Every push to `master` and every pull request runs the regression suite. The suite simulates all examples and checks every variable against stored reference results. To run it locally:

```bash
python Tests/regression/regression.py
```

For options, tolerances, adding tests and updating references, see [`Tests/regression/README.md`](Tests/regression/README.md).

## Documentation

The full documentation, including the user guide and the developer guide, is at **https://omchemsim.readthedocs.io**.

## Contributing

Bug reports and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md). Run the regression suite before and after your change. If a pull request changes results on purpose, it must include updated references.

## Citing OMChemSim

If you use OMChemSim in your work, please cite:

> P. Nayak, P. Dalve, R. A. Sai, R. Jain, K. M. Moudgalya, P. R. Naren, P. Fritzson, D. Wagner. *Chemical Process Simulation Using OpenModelica.* Industrial & Engineering Chemistry Research, 2019, 58 (26), 11164–11174. https://doi.org/10.1021/acs.iecr.9b00104

> R. Jain, P. Nayak, R. A. S, P. Dalve, K. M. Moudgalya, P. R. Naren, D. Wagner, P. Fritzson. *Implementation of a Property Database and Thermodynamic Calculations in OpenModelica for Chemical Process Simulation.* Industrial & Engineering Chemistry Research, 2019, 58 (18), 7551–7560. https://doi.org/10.1021/acs.iecr.8b05147

More publications are listed in the [documentation](https://omchemsim.readthedocs.io/en/latest/publications.html).

## License

OMChemSim is released under the [BSD 3-Clause License](LICENSE).

## Acknowledgement

OMChemSim is developed by the FOSSEE project at IIT Bombay, which is funded by the Ministry of Education, Government of India.
