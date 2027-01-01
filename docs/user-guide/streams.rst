.. _streams:

Streams
=======

The package ``Simulator.Streams`` contains two models:

- ``MaterialStream``: the material that enters, leaves or flows between the unit operations
- ``EnergyStream``: the heat or power that a unit operation needs or releases

Material Stream
---------------

A **Material Stream** calculates the phases of a mixture and the flow, composition and properties of each phase. A feed
stream needs three inputs:

- **Two conditions**, for example pressure and temperature (see :ref:`flash-specifications`)
- **The flow rate**
- **The composition**

A stream that leaves a unit operation gets all of this from the unit operation.

``MaterialStream`` is always combined with one of the property packages in ``Simulator.Files.ThermodynamicPackages``:

.. list-table::
   :header-rows: 1
   :widths: 40 60

   * - Type
     - Property packages
   * - Ideal mixture
     - ``RaoultsLaw``
   * - Activity coefficients
     - ``NRTL``, ``Wilson``, ``UNIQUAC``, ``UNIFAC``
   * - Cubic equation of state
     - ``PengRobinson``, ``PengRobinson1978``, ``SoaveRedlichKwong``
   * - Lee-Kesler
     - ``PengRobinsonLeeKesler``, ``LeeKeslerPlocker``
   * - Chao-Seader
     - ``GraysonStreed``

See :ref:`property-packages` for which one to use.

Simulating a Material Stream
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

This example simulates a stream of 100 mol/s of benzene and toluene in equal molar amounts, at 101325 Pa and 368 K, with
Raoult's law.

First, combine the stream with the property package in a model of its own. A flowsheet can then use this model for all its
streams:

1. Create a package named ``CompositeMS``.

2. Create a model named ``MS`` in this package, and extend ``MaterialStream`` and the property package in it:

   .. code-block:: modelica

      model MS
        extends Simulator.Streams.MaterialStream;
        extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

Next, create the model that is simulated:

3. Create another model named ``MatStreamSimulation`` in ``CompositeMS``.

4. In the text view, select the components as described in :ref:`chemsep`:

   .. code-block:: modelica

      import data = Simulator.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

5. Open the diagram view, drag and drop ``MS`` into it and name the instance ``S1``.

6. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

7. Enter the conditions, the flow and the composition of the stream, either in its dialog or as equations. Both ways are
   described below.

8. Click on **Simulate**, and see the results of ``S1`` in the **Plotting** perspective.

The complete example is ``Simulator.Examples.CompositeMS``.

Entering the Feed Conditions in the Dialog
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

This is the easiest way:

1. Double click on the stream, here ``S1``, and open the tab ``Feed``.

2. Tick ``IsFeed``. The fields are grey until then:

   .. image:: ../images/ms-feed-par.png
      :alt: Tab Feed in the parameter dialog of a material stream
      :width: 600px

3. Select in ``FlashSpec`` which two conditions are given, and enter them. The third one is calculated:

   - ``PT``: pressure ``P_feed`` in Pa and temperature ``T_feed`` in K
   - ``PVF``: pressure ``P_feed`` and vapour mole fraction ``xvap_feed``
   - ``TVF``: temperature ``T_feed`` and vapour mole fraction ``xvap_feed``

   A vapour fraction of 0 is a saturated liquid (bubble point), 1 a saturated vapour (dew point).

4. Select in ``FlowSpec`` how the flow is given, and enter it:

   - ``Molar``: total molar flow ``F_feed`` in mol/s
   - ``Mass``: total mass flow ``Fm_feed`` in g/s
   - ``ComponentMolar``: molar flow of each component, ``Fc_feed`` in mol/s
   - ``ComponentMass``: mass flow of each component, ``Fmc_feed`` in g/s

5. With a total flow, select mole or mass fractions in ``FractionSpec`` and enter one fraction for each component in
   ``z_feed``. They must add up to 1. The flows of the components already give the composition.

Components are always in the order of ``C``. For the example, the text view then shows:

.. code-block:: modelica

   CompositeMS.MS S1(Nc = Nc, C = C, IsFeed = true,
     T_feed = 368, P_feed = 101325,
     F_feed = 100, z_feed = {0.5, 0.5});

No equations are needed for ``S1``. The feed conditions also serve as its initial guesses, so ``Pg`` and the other guesses
need not be given.

.. note::

   Do not tick ``IsFeed`` for a stream whose inlet is connected to a unit operation, and do not give equations for the
   same stream as well: the model would have more equations than unknowns.

The examples ``FeedFromDialog`` and ``FeedVapourFraction`` in ``Simulator.Examples.MaterialStream`` show the different ways
to enter the flow and the conditions.

Entering the Feed Conditions as Equations
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Leave ``IsFeed`` unticked and write the inputs in the equation section:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 368;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;

To give the mass flow in g/s instead of the molar flow, replace the last line by an equation for ``S1.Fm_p[1]``.

The mole fractions must be between 0 and 1 and add up to 1, as in the dialog. Otherwise the simulation stops with a message.
Values rounded to four decimals, such as three times 0.3333, are accepted, but percentages are not.

If the stream is far from atmospheric pressure and the simulation does not converge, enter its approximate pressure as the
guess ``Pg`` in the tab ``Initialization`` of the stream.

.. _flash-specifications:

Flash Specifications
~~~~~~~~~~~~~~~~~~~~

Five pairs of conditions can be given. Two of them are only available as equations:

.. list-table::
   :header-rows: 1
   :widths: 38 16 46

   * - Conditions
     - Dialog
     - Equation section
   * - Pressure and temperature
     - ``PT``
     - ``S1.P = 101325; S1.T = 368;``
   * - Pressure and vapour fraction
     - ``PVF``
     - ``S1.P = 101325; S1.xvap = 0.5;``
   * - Temperature and vapour fraction
     - ``TVF``
     - ``S1.T = 368; S1.xvap = 0.5;``
   * - Pressure and enthalpy
     - –
     - ``S1.P = 101325; S1.H_p[1] = -12000;``
   * - Pressure and entropy
     - –
     - ``S1.P = 101325; S1.S_p[1] = -25;``

.. warning::

   In the equation section, ``S1.xvap = 0`` or ``S1.xvap = 1`` does not give the bubble or dew point: every subcooled liquid
   has a vapour fraction of 0 and every superheated vapour of 1. Write ``S1.P = S1.Pbubl`` or ``S1.P = S1.Pdew`` instead,
   or use ``FlashSpec`` in the dialog.

Some states cannot be given by a vapour fraction, or only by it:

- **Pure components** boil at one temperature. Wet steam, for example, can only be given by its vapour fraction, not with
  ``PT``.
- **Above the critical point** of the mixture there is no such state. With ``TVF`` the stream stops with a message. With
  ``PVF`` a warning appears at the start, and the search can take minutes before it fails.
- **Near the critical point** the calculation is slow, and two temperatures or pressures can have the same vapour fraction.
  Only one of them is found.
- **Mixtures with hydrogen** often have no bubble point, because only part of the hydrogen dissolves. Small vapour fractions
  then do not exist.

Results
~~~~~~~

Most variables have one value for each phase. The first index is **1 for the mixture, 2 for the liquid and 3 for the
vapour**. In arrays with two indices, the second one is the component, in the order of ``C``: ``x_pc[3, 1]`` is the mole
fraction of the first component in the vapour. The values of the example are:

.. list-table::
   :header-rows: 1
   :widths: 24 40 18 18

   * - Variable
     - Description
     - Unit
     - Example
   * - ``P``
     - Pressure
     - Pa
     - 101325
   * - ``T``
     - Temperature
     - K
     - 368
   * - ``Pbubl``
     - Bubble point pressure at ``T``
     - Pa
     - 109521
   * - ``Pdew``
     - Dew point pressure at ``T``
     - Pa
     - 89801
   * - ``xvap``
     - Vapour mole fraction
     - –
     - 0.397
   * - ``F_p[2]``
     - Molar flow of the liquid
     - mol/s
     - 60.31
   * - ``F_p[3]``
     - Molar flow of the vapour
     - mol/s
     - 39.69
   * - ``Fm_p[1]``
     - Total mass flow
     - g/s
     - 8512.5
   * - ``x_pc[2, :]``
     - Mole fractions in the liquid
     - –
     - 0.412, 0.588
   * - ``x_pc[3, :]``
     - Mole fractions in the vapour
     - –
     - 0.634, 0.366
   * - ``MW_p[1]``
     - Average molecular weight
     - kg/kmol
     - 85.13
   * - ``H_p[1]``
     - Molar enthalpy
     - kJ/kmol
     - -12186
   * - ``S_p[1]``
     - Molar entropy
     - kJ/(kmol·K)
     - -24.95
   * - ``Cp_p[1]``
     - Molar heat capacity
     - kJ/(kmol·K)
     - 146.2

``F_pc`` and ``Fm_pc`` are the molar and mass flows of each component, and ``xm_pc`` the mass fractions. The mole fractions
of a phase that is not present are 0.

Enthalpy and entropy are 0 for the pure components as ideal gases at 298.15 K and 101325 Pa. They do not include the heat of
formation.

A Single Stream in One Model
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To simulate only one stream, the stream and the property package can also be extended directly in the model that is
simulated. The variables then have no instance name in front of them. This example is a stream of 100 mol/s of methanol,
ethanol and water at 101325 Pa and 351 K:

.. code-block:: modelica

   model TPflash
     import data = Simulator.Files.ChemsepDatabase;
     parameter data.Methanol meth;
     parameter data.Ethanol eth;
     parameter data.Water wat;
     extends Simulator.Streams.MaterialStream(
       Nc = 3, C = {meth, eth, wat});
     extends Simulator.Files.ThermodynamicPackages.RaoultsLaw(
       Nc = 3, C = {meth, eth, wat});
   equation
     P = 101325;
     T = 351;
     x_pc[1, :] = {0.33, 0.33, 0.34};
     F_p[1] = 100;
   end TPflash;

The result is a vapour fraction ``xvap`` of 0.036 and an enthalpy ``H_p[1]`` of -34459 kJ/kmol. The package
``Simulator.Examples.MaterialStream`` contains this example, one for each of the other flash specifications (``PVFflash``,
``TVFflash``, ``PHflash``, ``PSflash``), and examples with other property packages.

Energy Stream
-------------

An **Energy Stream** shows the heat or power of a unit operation in its variable ``Q``, in W. Drag and drop
``EnergyStream`` into the diagram view and connect it to the energy port of the unit operation. It has no parameters:

.. code-block:: modelica

   Simulator.Streams.EnergyStream E1;

The meaning of a positive ``Q`` depends on the unit operation:

.. list-table::
   :header-rows: 1
   :widths: 45 55

   * - Unit operation
     - Positive ``Q``
   * - :ref:`Heater <exchangers>`
     - Heat added
   * - :ref:`Cooler <exchangers>`
     - Heat removed
   * - :ref:`Pump, compressor, expander <pressure-changers>`
     - Power required, so it is negative for the expander
   * - :ref:`Reactors <reactors>`
     - Heat added
   * - :ref:`Flash column, compound separator <tanks>`
     - Heat added
   * - :ref:`Shortcut column <columns>`
     - Heat removed in the condenser, heat added in the reboiler
   * - :ref:`Distillation column <columns>`
     - Heat removed, so the reboiler duty is negative
