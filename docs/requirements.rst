****************************
Requirements & Installation
****************************

Requirements
============

+-----------------------------------+------------------------------------------------------------+
| Software                          | Version                                                    |
+===================================+============================================================+
| OpenModelica (with OMEdit)        | **1.27.2** (the version the regression tests are run with) |
+-----------------------------------+------------------------------------------------------------+
| Modelica Standard Library (MSL)   | **4.0.0**                                                  |
+-----------------------------------+------------------------------------------------------------+

Other OpenModelica versions usually work, but they can give slightly different numbers.
If you report a bug, please mention the OpenModelica version you used.

Installing OpenModelica
=======================

Download and install OpenModelica from the
`OpenModelica download page <https://openmodelica.org/download/>`_.
The installation includes **OMEdit**, the graphical editor used throughout this guide, and **omc**,
the OpenModelica compiler.

Installing the Modelica Standard Library 4.0.0
==============================================

OMChemSim uses the Modelica Standard Library (MSL) 4.0.0.
If it is not installed yet, install it in one of these ways:

- In OMEdit: **File → Manage Libraries → Install Library**, choose ``Modelica`` and version ``4.0.0``.
- From an OpenModelica script or the OMShell:

  .. code-block:: modelica

     installPackage(Modelica, "4.0.0");

Getting OMChemSim
=================

Clone the repository with Git:

.. code-block:: bash

   git clone https://github.com/FOSSEE/OMChemSim.git

or download it as a ZIP file from the `GitHub page <https://github.com/FOSSEE/OMChemSim>`_
(**Code → Download ZIP**) and extract it.

The library itself is the ``Simulator`` folder. Its entry point is ``Simulator/package.mo``.

Loading OMChemSim in OMEdit
===========================

1. Start OMEdit.
2. Make sure **Modelica 4.0.0** is loaded: it must appear in the **Libraries Browser**.
   If another version is loaded, unload it and load 4.0.0 with
   **File → Load Library** (or **File → System Libraries → Modelica**).
3. Open the library with **File → Open Model/Library File(s)** and select ``Simulator/package.mo``.
   OMChemSim now appears in the Libraries Browser as **Simulator**.

Running your first simulation
=============================

1. In the Libraries Browser, expand **Simulator → Examples → Flash** and double-click **FlashSimulation**.
2. Click **Simulate** in the toolbar.
3. When the simulation has finished, OMEdit switches to the **Plotting** perspective.
   Expand the result in the **Variables Browser** to see the values, for example the temperature
   ``T``, pressure ``P`` and phase flows ``F_p`` of each stream.

All examples in ``Simulator.Examples`` are steady-state simulations: read the values at the final time.
The **User Guide** explains each unit operation and how to build a flowsheet from scratch.

Running a simulation from a script
==================================

Simulations can also be run without OMEdit, with an OpenModelica script.
Save the following as ``run.mos`` in the folder that contains ``Simulator``:

.. code-block:: modelica

   loadModel(Modelica, {"4.0.0"}); getErrorString();
   loadFile("Simulator/package.mo"); getErrorString();
   simulate(Simulator.Examples.Flash.FlashSimulation, stopTime=1.0);
   getErrorString();

and run it from a terminal:

.. code-block:: bash

   omc run.mos

The results are written to ``Simulator.Examples.Flash.FlashSimulation_res.mat`` in the same folder.

Checking your installation
==========================

OMChemSim comes with a regression test suite that simulates every example and compares the results
with stored reference values. It needs Python 3.8 or newer and no other packages:

.. code-block:: bash

   python Tests/regression/regression.py

With OpenModelica 1.27.2 and MSL 4.0.0, every test should end as ``PASS`` or ``XFAIL`` (a known failure).
See the `regression suite README <https://github.com/FOSSEE/OMChemSim/blob/master/Tests/regression/README.md>`_
for the options.

Troubleshooting
===============

- **Errors about missing classes such as** ``Modelica.Units.SI``: the Modelica Standard Library 4.0.0 is
  not loaded. Load it before opening ``Simulator/package.mo``.
- **Results differ slightly from the documentation or the reference values**: check the
  OpenModelica and MSL versions; other versions can change results in the last digits.
- **Simulations fail without any message on Windows**: antivirus software scanning the newly built
  simulation executable is a common cause. Adding the working directory to the antivirus exclusions
  usually helps.
