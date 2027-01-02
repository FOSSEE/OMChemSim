.. _developer-guide:

Developer Guide
===============

This guide is for everyone who wants to change OMChemSim or add to it. See :ref:`contributing` for how to send your changes to the
project.

Structure of the library
------------------------

.. list-table::
   :header-rows: 1
   :widths: 38 62

   * - Package in ``OMChemSim``
     - Contents
   * - ``Files.ChemsepDatabase``
     - Pure components
   * - ``Files.ThermodynamicPackages``
     - Property packages
   * - ``Files.ThermodynamicFunctions``
     - Functions for vapour pressure, enthalpy and others
   * - ``Files.Models``
     - Models shared by several units, such as the reactions
   * - ``Files.Interfaces``
     - Connectors
   * - ``Files.Icons``
     - Icons
   * - ``Streams``
     - Material and energy stream
   * - ``UnitOperations``
     - Unit operations
   * - ``Types``
     - Enumerations for the drop-down lists
   * - ``GuessModels``
     - Calculation of the initial guesses
   * - ``BinaryPhaseEnvelope``
     - Binary phase envelopes
   * - ``Examples``
     - One package of examples for each unit operation

Outside the library, ``Tests/regression`` contains the tests, ``Sample_Flowsheets`` the complete flowsheets and ``docs`` this
documentation.

Naming conventions
------------------

Names of models and packages are in upper camel case, such as ``HeatExchanger``.

The name of a variable has up to four parts: **quantity**, **phase**, **place** and **index**. For example, ``xliqout_c`` is the
mole fraction in the liquid at the outlet, for each component.

**Quantity**

.. list-table::
   :header-rows: 1
   :widths: 20 45 35

   * - Symbol
     - Quantity
     - Unit
   * - ``P``
     - Pressure
     - Pa
   * - ``T``
     - Temperature
     - K
   * - ``F``
     - Molar flow
     - mol/s
   * - ``Fm``
     - Mass flow
     - g/s
   * - ``Fv``
     - Volumetric flow
     - m\ :sup:`3`/s
   * - ``x``
     - Mole fraction
     - –
   * - ``xm``
     - Mass fraction
     - –
   * - ``H``
     - Molar enthalpy
     - kJ/kmol
   * - ``S``
     - Molar entropy
     - kJ/(kmol K)
   * - ``Cp``
     - Molar heat capacity
     - kJ/(kmol K)
   * - ``MW``
     - Molecular weight
     - kg/kmol
   * - ``Q``
     - Heat or power
     - W
   * - ``Eff``
     - Efficiency, from 0 to 1
     - –

**Phase:** ``liq`` for the liquid and ``vap`` for the vapour, such as ``xvap`` for the vapour fraction.

**Place:** ``in`` for the inlet and ``out`` for the outlet, such as ``Tin`` and ``Tout``. A difference is ``del``, such as ``Pdel``.

**Index:** for an array, an underscore and one letter for each dimension:

.. list-table::
   :header-rows: 1
   :widths: 16 50 34

   * - Letter
     - Dimension
     - Example
   * - ``p``
     - Phase: 1 mixture, 2 liquid, 3 vapour
     - ``F_p[3]``
   * - ``c``
     - Component, in the order of ``C``
     - ``x_pc[3, Nc]``
   * - ``r``
     - Reaction
     - ``Coef_cr[Nc, Nr]``
   * - ``s``
     - Stream or stage
     - ``Fin_s[NI]``

A value that is entered in the dialog has the ending ``_spec``, such as ``Tout_spec``, and ``_feed`` for a feed stream. Use British
spelling in new texts, such as "vapour".

Adding a unit operation
-----------------------

A unit operation gets the values of its inlet stream through the connector ``In``, and gives those of the outlet to the connector
``Out``. This is a complete unit, a pipe with a pressure drop:

.. code-block:: modelica

   model Pipe "Pipe with a given pressure drop, without heat loss"
     extends OMChemSim.Files.Icons.Valve;
     parameter Integer Nc(start = 2) "Number of components";
     parameter OMChemSim.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component instances array";
     parameter Real Pdel(unit = "Pa") = 0 "Pressure drop" annotation(
       Dialog(tab = "Pipe Specifications", group = "Calculation Parameters"));
     OMChemSim.Files.Interfaces.matConn In(Nc = Nc) annotation(
       Placement(transformation(origin = {-100, 0}, extent = {{-10, -10}, {10, 10}})));
     OMChemSim.Files.Interfaces.matConn Out(Nc = Nc) annotation(
       Placement(transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}})));
   equation
     assert(Pdel < In.P, "Pipe: the pressure drop Pdel = " + String(Pdel)
       + " Pa must be smaller than the inlet pressure " + String(In.P) + " Pa.");
     Out.F = In.F;
     Out.x_pc[1, :] = In.x_pc[1, :];
     //After a wrong entry, continue with the inlet pressure:
     //otherwise the property package stops first, with an unclear message
     Out.P = if Pdel < In.P then In.P - Pdel else In.P;
     Out.H = In.H;
   end Pipe;

Do not give ``Nc`` and ``C`` a tab. They are in the tab ``General`` in all streams, units and property packages. The start value of
``Nc`` lets OpenModelica check the unit on its own; in a flowsheet, ``Nc`` is always entered. The other parameters go in a tab with
the name of the unit, here ``Pipe Specifications``.

For every outlet, a unit must give:

- the molar flow ``F``
- the mole fractions of the mixture, ``x_pc[1, :]``
- the pressure ``P``
- the molar enthalpy ``H`` **or** the temperature ``T``

The material stream at the outlet calculates everything else, such as its phases and its other properties. Use the enthalpy if the
unit has an energy balance, and the temperature if it is known.

To add your unit to the library:

1. Save it in ``OMChemSim/UnitOperations``, with ``within OMChemSim.UnitOperations;`` as its first line, and add its name to
   ``package.order`` in the same folder.
2. Give every parameter a description, a unit and a place in the dialog (``Dialog`` with ``tab`` and ``group``).
3. Reject input that makes no sense with an ``assert``. Its message should name the unit, the wrong value and what to do instead.
4. Describe the unit in its ``Documentation`` annotation.
5. Add an example to ``OMChemSim/Examples``, and a test for it (see below). Give the example the annotation
   ``experiment(StartTime = 0, StopTime = 1, Tolerance = 1e-06, Interval = 0.5)``. OpenModelica's library tests run only models that
   have an ``experiment`` annotation.
6. Add the unit to the :doc:`User Guide <../user-guide/unit-ops>`.

If your unit needs properties of a mixture inside it, look at ``Flash`` or ``AdiabaticCompressor``. They extend
``OMChemSim.Files.Models.PhaseEquilibrium`` or ``PhaseProperties``, and the user combines them with a property package. For values that
help the solver, extend ``OMChemSim.GuessModels.InitialGuess``, as most units do.

Options and compatibility
-------------------------

- An option with several choices is an **enumeration** in ``OMChemSim.Types``, not a text. OMEdit then shows a drop-down list, and a
  spelling mistake is not possible. Add a new enumeration to ``package.order`` in ``OMChemSim/Types`` as well.
- Models of users must keep working within the versions 2.x. If you rename or replace a parameter, keep the old one until version
  3.0: move it to the tab ``Deprecated``, group ``Removed in version 3.0``, and say in its description what to use instead.
- New parameters need a default value that gives the same result as before.

Running the tests
-----------------

The regression suite simulates the examples and many special cases, and compares every variable with stored values. It needs only
Python 3.8 or newer. Run it in the main folder of OMChemSim:

.. code-block:: bash

   # all tests (this can take more than an hour)
   python Tests/regression/regression.py

   # only the tests with these words in their name
   python Tests/regression/regression.py --filter "Valve|Pump"

To add a test for an example:

1. Add an entry to ``Tests/regression/tests.json``:

   .. code-block:: json

      {"name": "Examples.Pipe.PipeSimulation",
       "model": "OMChemSim.Examples.Pipe.PipeSimulation"}

2. Check the results of the example, for example by hand or with DWSIM. Then store them as the reference:

   .. code-block:: bash

      python Tests/regression/regression.py --update --filter PipeSimulation

If your change alters results on purpose, update the references of these tests in the same way, and explain the change in your pull
request. Create references with the OpenModelica version given in :doc:`Requirements & Installation <../requirements>`.

The `README of the test suite <https://github.com/FOSSEE/OMChemSim/blob/master/Tests/regression/README.md>`_ explains all options. GitHub
runs the whole suite for every pull request that changes more than the documentation.

Building the documentation
--------------------------

The documentation is written in reStructuredText, in the folder ``docs``. To build it on your computer:

.. code-block:: bash

   pip install -r docs/requirements.txt
   sphinx-build -W -b html docs docs/_build/html

Then open ``docs/_build/html/index.html`` in a browser. The option ``-W`` turns warnings, such as a missing picture, into errors. GitHub
uses it as well when it checks a pull request.
