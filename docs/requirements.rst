Requirements & Installation
===========================

Requirements
------------

.. list-table::
   :header-rows: 1
   :widths: 45 55

   * - Software
     - Version
   * - OpenModelica, with the editor OMEdit
     - **1.27.2**, the version OMChemSim is tested with
   * - Modelica Standard Library (MSL)
     - **4.0.0**

Other OpenModelica versions usually work, but they can give slightly different numbers. If you report a bug, please mention the
version you used.

Installing OpenModelica
-----------------------

Install OpenModelica from its `download page <https://openmodelica.org/download/>`_. The installation includes **OMEdit**, the
graphical editor used throughout this guide, and **omc**, the compiler.

OMChemSim also needs the Modelica Standard Library 4.0.0. If it is not installed yet, install it in one of these ways:

- In OMEdit: **File → Manage Libraries → Install Library**, choose ``Modelica`` and version ``4.0.0``.
- In OMShell or a script:

  .. code-block:: modelica

     installPackage(Modelica, "4.0.0");

Getting OMChemSim
-----------------

Clone the repository with Git:

.. code-block:: bash

   git clone https://github.com/FOSSEE/OMChemSim.git

or download it as a ZIP file from `GitHub <https://github.com/FOSSEE/OMChemSim>`_ (**Code → Download ZIP**) and extract it. The library
is the folder ``OMChemSim`` in it.

Loading OMChemSim in OMEdit
---------------------------

1. Start OMEdit.
2. Choose **File → Open Model/Library File(s)** and select ``OMChemSim/package.mo``.

**OMChemSim** now appears in the **Libraries Browser**. The Modelica Standard Library 4.0.0 is loaded with it.

If another version of ``Modelica`` was loaded before, OMEdit gives a warning. Then unload both libraries and open OMChemSim again.

Models made with version 2.1 or earlier
---------------------------------------

Up to version 2.1 the library was called ``Simulator``. To update a model, replace ``Simulator.`` by ``OMChemSim.`` in its text:
``Simulator.Streams.MaterialStream``, for example, is now ``OMChemSim.Streams.MaterialStream``.

To use a model without changing it, open ``OMChemSim/package.mo`` first and then ``Simulator.mo``, which is in the same folder as
``OMChemSim``. This file makes the old name work. It is deprecated and will be removed in version 3.0. Models that were stored inside
the library, with ``within Simulator;`` as their first line, must be changed to ``within OMChemSim;``.

Running your first simulation
-----------------------------

1. In the Libraries Browser, expand **OMChemSim → Examples → Flash** and double click on **FlashSimulation**.
2. Click on **Simulate**.
3. When the simulation has finished, OMEdit switches to the **Plotting** perspective. Expand the streams in the **Variables Browser**.
   You should find:

   .. list-table::
      :header-rows: 1
      :widths: 50 25 25

      * - Result
        - Vapour ``S3``
        - Liquid ``S2``
      * - Molar flow ``F_p[1]``
        - 39.69 mol/s
        - 60.31 mol/s
      * - Mole fraction of benzene ``x_pc[1, 1]``
        - 0.634
        - 0.412

The page :ref:`tanks` shows how this example is built.

Messages you can ignore
-----------------------

These warnings appear in most simulations. They are harmless:

- ``Connector In is not balanced``: OpenModelica expects every connector to have flow variables, as in an electrical circuit. The
  connectors of OMChemSim pass the values of a stream from one unit to the next, and do not need them.
- ``The model contains alias variables with redundant start and/or conflicting nominal values``: two connected units give a different
  initial guess for the same variable. OpenModelica chooses one of them.

A simulation was successful if its messages include ``The simulation finished successfully``.

Running a simulation from a script
----------------------------------

Simulations can also be run without OMEdit. Save the following as ``run.mos`` in the folder that contains ``OMChemSim``:

.. code-block:: modelica

   loadFile("OMChemSim/package.mo"); getErrorString();
   simulate(OMChemSim.Examples.Flash.FlashSimulation, stopTime = 1);
   getErrorString();

and run it in a terminal in the same folder:

.. code-block:: bash

   omc run.mos

On Windows, ``omc`` is usually not found by its name alone. In PowerShell, give its full path, for example:

.. code-block:: powershell

   & "C:\Program Files\OpenModelica1.27.2-64bit\bin\omc.exe" run.mos

The results are written to ``OMChemSim.Examples.Flash.FlashSimulation_res.mat``, among the files of the compiled model.

Checking your installation
--------------------------

OMChemSim has a test suite that simulates its examples and compares the results with stored values. It needs Python 3.8 or newer.
For a quick check, run a single test in the main folder of OMChemSim:

.. code-block:: bash

   python Tests/regression/regression.py --filter FlashSimulation

It should end with ``Summary: PASS 1``. Without ``--filter``, it runs all tests, which can take more than an hour. Each of them should
end as ``PASS`` or ``XFAIL``. The tests with ``XFAIL`` contain a deliberate mistake, which the library must reject.

See the `README of the test suite <https://github.com/FOSSEE/OMChemSim/blob/master/Tests/regression/README.md>`_ for all options.

Troubleshooting
---------------

- **"Requested package Modelica of version 4.0.0, but this package was already loaded with version ..."**: another version of the Modelica
  Standard Library is loaded. Unload it and open OMChemSim again.
- **"Skipped loading package Modelica (4.0.0)"**, or a class such as ``Modelica.Units.SI`` is not found: the Modelica Standard Library
  4.0.0 is not installed. Install it as described above.
- **The changes of a new version do not appear in OMEdit**: restart OMEdit after you update the files of the library.
- **The results differ slightly from this documentation**: check the versions of OpenModelica and the Modelica Standard Library.
- **Simulations fail without any message on Windows**: the antivirus software may block the new simulation program. Exclude the
  working folder of OMEdit from its scans.
