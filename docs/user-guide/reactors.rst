.. _reactors:

Reactors
========

.. list-table::
   :header-rows: 1
   :widths: 34 24 42

   * - Unit operation
     - Model
     - Use
   * - `Conversion Reactor`_
     - ``ConversionReactor``
     - The conversion is known
   * - `Equilibrium Reactor`_
     - ``EquilibriumReactor``
     - The equilibrium constant is known
   * - `Continuous Stirred Tank Reactor (CSTR)`_
     - ``CSTR``
     - The kinetics are known
   * - `Plug Flow Reactor (PFR)`_
     - ``PFR``
     - Volume for a known conversion
   * - `Discretised PFR`_
     - ``DiscretisedPFR``
     - Profiles along the reactor

The first three are in ``OMChemSim.UnitOperations``, the last two in ``OMChemSim.UnitOperations.PFR``.

Specifications common to all reactors
-------------------------------------

Every reactor has two material streams, feed ``In`` and outlet ``Out``, and one energy stream with the heat added. The energy
stream only shows the heat, and can be left out. The heat is negative if the reactor must be cooled.

In the tab ``Reactor Specifications``, choose the ``OperatingMode``:

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - ``OperatingMode``
     - Meaning
   * - ``Isothermal`` (default)
     - The outlet has the temperature of the feed
   * - ``OutletTemperature``
     - The outlet has the temperature given in ``Tdef``
   * - ``Adiabatic``
     - No heat is added or removed
   * - ``HeatDuty``
     - The heat added is given

In the last two modes, the outlet temperature is calculated. For ``HeatDuty``, give the heat added in W by an equation for the
energy stream, such as ``E1.Q = -1e5;``.

``Pdel`` is the pressure drop in Pa (default 0).

In the tab ``Reactions``, enter the reactions:

- ``Nr``: the number of reactions
- ``Coef_cr``: the stoichiometric coefficients, negative for reactants, positive for products and 0 for all other components. The
  matrix has one row for each component, in the order of ``C``, and one column for each reaction.
- ``BC_r``: the base component of each reaction, as its position in ``C``. It must be a reactant. The equilibrium reactor does not
  need it.

For example, with ``C = {hyd, com, meth, wat, co2}``, the reactions 2 H\ :sub:`2` + CO → CH\ :sub:`3`\ OH and
CO + H\ :sub:`2`\ O → CO\ :sub:`2` + H\ :sub:`2` are:

.. code-block:: modelica

   Nr = 2,
   Coef_cr = {{-2,  1},
              {-1, -1},
              { 1,  0},
              { 0, -1},
              { 0,  1}}

If a reaction is not balanced, the simulation continues but gives a warning with the difference in mass.

.. note::

   In version 2.0.0 and earlier, the drop-down lists of the reactors are text or number options with the names ``CalcMode``,
   ``Mode``, ``Phase``, ``Basis`` and ``Rmode``. They still work in later 2.x versions, but they are deprecated and will be removed
   in version 3.0.

Conversion Reactor
------------------

The **Conversion Reactor** calculates the outlet from the conversion of the base component.

Besides the common specifications, enter the conversions ``X_r`` in the tab ``Reactions``, as fractions between 0 and 1. With
several reactions, every conversion refers to the flow of the base component in the feed, not to what the other reactions leave.

If the reactions would consume more of a component than the feed contains, the simulation stops with a message.

Simulating a Conversion Reactor
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Reaction:** acetic acid + ethanol → ethyl acetate + water
- **Property package:** NRTL
- **Feed:** 100 mol/s at 300 K and 101325 Pa, mole fractions 0.4 acetic acid and 0.6 ethanol
- **Reactor:** isothermal, 30 % conversion of acetic acid

1. Create a package named ``ConversionReactor``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.NRTL;
      end MS;

2. The reactor model is combined with the reaction model in the same way. Create a model named ``ConvReactor`` in the same package:

   .. code-block:: modelica

      model ConvReactor
        extends OMChemSim.UnitOperations.ConversionReactor;
        extends OMChemSim.Files.Models.ReactionManager.ConversionReaction;
      end ConvReactor;

3. Create another model named ``ConvReactSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Ethylacetate etac;
      parameter data.Water wat;
      parameter data.Aceticacid aa;
      parameter data.Ethanol eth;
      parameter Integer Nc = 4;
      parameter data.GeneralProperties C[Nc] = {etac, wat, aa, eth};

4. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``ConvReactor`` and name it ``B1``. Connect them as shown:

   .. image:: ../images/cr-connected.png
      :alt: Conversion reactor connected to its feed and outlet

5. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

6. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 300, ``F_feed`` = 100 and ``z_feed`` = {0, 0, 0.4, 0.6}.

7. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Reactor Specifications``, leave ``OperatingMode`` at ``Isothermal``:

   .. image:: ../images/cr-par.png
      :alt: Tab Reactor Specifications in the parameter dialog of the conversion reactor
      :width: 600px

8. In the tab ``Reactions``, enter ``X_r`` = {0.3}, ``Nr`` = 1, ``BC_r`` = {3} for acetic acid, and
   ``Coef_cr`` = {{1}, {1}, {-1}, {-1}}:

   .. image:: ../images/crx-par.png
      :alt: Tab Reactions in the parameter dialog of the conversion reactor
      :width: 600px

9. Check the text view. Apart from the annotations and a package name in front of ``MS`` and ``ConvReactor``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 300,
        F_feed = 100, z_feed = {0, 0, 0.4, 0.6});
      MS S2(Nc = Nc, C = C);
      ConvReactor B1(Nc = Nc, C = C, Nr = 1, BC_r = {3},
        Coef_cr = {{1}, {1}, {-1}, {-1}}, X_r = {0.3});
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);

10. Click on **Simulate**. OpenModelica warns that the database has no NRTL parameters for two of the pairs with acetic acid, which
    are then treated as ideal. The results in the **Plotting** perspective should be:

    .. list-table::
       :header-rows: 1
       :widths: 65 35

       * - Result
         - Value
       * - Molar flow ``S2.F_p[1]``
         - 100.00 mol/s
       * - Mole fraction of ethyl acetate ``S2.x_pc[1, 1]``
         - 0.120
       * - Mole fraction of water ``S2.x_pc[1, 2]``
         - 0.120
       * - Mole fraction of acetic acid ``S2.x_pc[1, 3]``
         - 0.280
       * - Mole fraction of ethanol ``S2.x_pc[1, 4]``
         - 0.480
       * - Heat added ``B1.energy.Q``
         - -392.7 kW

The library contains this case as ``OMChemSim.Examples.ConversionReactor.ConvReactSimulation``, with the feed conditions as
equations instead of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 300;
     S1.x_pc[1, :] = {0, 0, 0.4, 0.6};
     S1.F_p[1] = 100;

Equilibrium Reactor
-------------------

The **Equilibrium Reactor** calculates the outlet from the equilibrium constant of the reaction.

Besides the common specifications, enter in the tab ``Reactions``:

.. list-table::
   :header-rows: 1
   :widths: 24 76

   * - Parameter
     - Description
   * - ``ReactingPhase``
     - ``Vapour`` (default) or ``Liquid``
   * - ``KBasis``
     - What the equilibrium constant refers to: ``Activity`` (default), ``MoleFraction`` or ``PartialPressure`` in Pa
   * - ``KSpec``
     - ``Constant`` (default): given in ``Kg``; ``TemperatureFunction``: calculated from ``A`` and ``B``
   * - ``Kg``
     - Equilibrium constant of each reaction
   * - ``A``, ``B``
     - Coefficients of the temperature function, one row for each reaction

The gas and the liquid are taken as ideal: the activity of a component is its partial pressure divided by 101325 Pa in a vapour, and
its mole fraction in a liquid. The temperature function is

.. math::

   \ln K = \frac{A_1 + A_2 T + A_3 T^2 + A_4 \ln T}{B_1 + B_2 T + B_3 T^2 + B_4 \ln T}

with the outlet temperature :math:`T` in K.

The feed can also contain the products. If there is more of them than at equilibrium, the reaction runs backwards, and the
conversions are negative, or 0 for a reactant that is not in the feed.

Simulating an Equilibrium Reactor
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Reaction:** 2 H\ :sub:`2` + CO → CH\ :sub:`3`\ OH, in the vapour phase
- **Property package:** Raoult's law
- **Feed:** 27.7778 mol/s at 366.5 K and 101325 Pa, mole fractions 0.667 hydrogen and 0.333 carbon monoxide
- **Reactor:** isothermal, equilibrium constant 0.5 in activities

1. Create a package named ``EquilibriumReactor``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``EqReactorSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Hydrogen hyd;
      parameter data.Carbonmonoxide com;
      parameter data.Methanol meth;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {hyd, com, meth};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``EquilibriumReactor`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Connect them as shown:

   .. image:: ../images/eq-connected.png
      :alt: Equilibrium reactor connected to its feed and outlet

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 366.5, ``F_feed`` = 27.7778 and ``z_feed`` = {0.667, 0.333, 0}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Reactor Specifications``, leave ``OperatingMode`` at ``Isothermal``:

   .. image:: ../images/eq-par.png
      :alt: Tab Reactor Specifications in the parameter dialog of the equilibrium reactor
      :width: 600px

7. In the tab ``Reactions``, enter ``Coef_cr`` = {{-2}, {-1}, {1}} and ``Kg`` = {0.5}, and leave the other default values:

   .. image:: ../images/eqx-par.png
      :alt: Tab Reactions in the parameter dialog of the equilibrium reactor
      :width: 600px

8. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 366.5,
        F_feed = 27.7778, z_feed = {0.667, 0.333, 0});
      MS S2(Nc = Nc, C = C);
      OMChemSim.UnitOperations.EquilibriumReactor B1(
        Nc = Nc, C = C,
        Coef_cr = {{-2}, {-1}, {1}}, Kg = {0.5});
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 65 35

      * - Result
        - Value
      * - Molar flow ``S2.F_p[1]``
        - 24.75 mol/s
      * - Mole fraction of hydrogen ``S2.x_pc[1, 1]``
        - 0.626
      * - Mole fraction of carbon monoxide ``S2.x_pc[1, 2]``
        - 0.313
      * - Mole fraction of methanol ``S2.x_pc[1, 3]``
        - 0.061
      * - Conversion of carbon monoxide ``B1.X_r[1, 2]``
        - 0.164
      * - Heat added ``B1.Q``
        - -141.2 kW

The library contains this case as ``OMChemSim.Examples.EquilibriumReactor.EqReactorSimulation_Ex1``, with the feed conditions as
equations instead of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 366.5;
     S1.x_pc[1, :] = {0.667, 0.333, 0};
     S1.F_p[1] = 27.7778;

``EqReactorSimulation_Ex2`` in the same package is an adiabatic reactor with the equilibrium constant in partial pressures.

.. _kinetics:

Kinetics of the CSTR and the PFR
--------------------------------

The next three reactors calculate the reaction rate from the kinetics. The rate of a reaction, in moles of its base component per
second and m\ :sup:`3` of the reacting phase, is

.. math::

   r = A_f \, e^{-E_f/(RT)} \prod_i c_i^{n_i} - A_b \, e^{-E_b/(RT)} \prod_i c_i^{m_i}

Enter in the tab ``Reactions``, besides the common specifications:

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Parameter
     - Description
   * - ``ReactingPhase``
     - ``Mixture`` (default): the reaction takes place in the whole stream; ``Liquid`` or ``Vapour``: only in that phase
   * - ``Af_r``, ``Ef_r``
     - Pre-exponential factor :math:`A_f` and activation energy :math:`E_f` in J/mol
   * - ``DO_cr``
     - Orders :math:`n_i`, with rows and columns like ``Coef_cr``
   * - ``Ab_r``, ``Eb_r``, ``RO_cr``
     - The same for the reverse reaction (default 0: irreversible). Not for ``PFR``
   * - ``Zv``
     - Only for ``PFR``: compressibility factor of the vapour (default 1)

:math:`c_i` are molar concentrations in mol/m\ :sup:`3`. In the two PFR models, you can choose other quantities in ``RateBasis``:
``MassConcentration`` in kg/m\ :sup:`3`, ``MoleFraction`` or ``MassFraction``. The rate itself stays in mol/(m\ :sup:`3`\ ·s), so
the unit of :math:`A_f` follows from this choice.

Continuous Stirred Tank Reactor (CSTR)
--------------------------------------

The **CSTR** calculates the outlet from the kinetics and the reactor volume. The whole reactor has the composition and the
temperature of the outlet.

Besides the common specifications and the :ref:`kinetics <kinetics>`, enter the volume ``V`` in m\ :sup:`3` in the tab
``Reactor Specifications``.

The same tab has guesses that help the solver. If the simulation fails, set ``Tguess`` near the expected outlet temperature and
``Xguess`` near the expected conversion. A CSTR can also have several steady states; ``Xguess`` then usually decides which one is
found.

``CSTR`` uses Raoult's law. For another property package, create your own reactor model:

.. code-block:: modelica

   model CSTR_NRTL
     extends OMChemSim.UnitOperations.CSTRBase;
     extends OMChemSim.Files.ThermodynamicPackages.NRTL;
   end CSTR_NRTL;

Simulating a CSTR
~~~~~~~~~~~~~~~~~

Problem statement:

- **Reaction:** acetic acid + methanol → methyl acetate + water, in the vapour phase
- **Kinetics:** first order in acetic acid, rate constant 0.2 1/s
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 360 K and 101325 Pa, mole fractions 0.5 acetic acid and 0.5 methanol
- **Reactor:** 10 m\ :sup:`3`, outlet at 360 K

1. Create a package named ``CSTR``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``CSTRSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Aceticacid aca;
      parameter data.Methanol meth;
      parameter data.Methylacetate mea;
      parameter data.Water wat;
      parameter Integer Nc = 4;
      parameter data.GeneralProperties C[Nc] = {aca, meth, mea, wat};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``CSTR`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Connect them as shown:

   .. image:: ../images/cstr-connected.png
      :alt: CSTR connected to its feed and outlet

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 360, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5, 0, 0}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Reactor Specifications``, choose ``OutletTemperature`` in ``OperatingMode``, and enter ``Tdef`` = 360 and ``V`` = 10:

   .. image:: ../images/cstr-par.png
      :alt: Tab Reactor Specifications in the parameter dialog of the CSTR
      :width: 600px

7. In the tab ``Reactions``, choose ``Vapour`` in ``ReactingPhase``, and enter ``Nr`` = 1, ``BC_r`` = {1} for acetic acid,
   ``Coef_cr`` = {{-1}, {-1}, {1}, {1}}, ``DO_cr`` = {{1}, {0}, {0}, {0}}, ``Af_r`` = {0.2} and ``Ef_r`` = {0}:

   .. image:: ../images/cstrx-par.png
      :alt: Tab Reactions in the parameter dialog of the CSTR
      :width: 600px

8. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 360,
        F_feed = 100, z_feed = {0.5, 0.5, 0, 0});
      MS S2(Nc = Nc, C = C);
      OMChemSim.UnitOperations.CSTR B1(
        Nc = Nc, C = C,
        OperatingMode = OMChemSim.Types.ReactorMode.OutletTemperature,
        Tdef = 360, V = 10,
        ReactingPhase = OMChemSim.Types.ReactionPhase.Vapour,
        Nr = 1, BC_r = {1},
        Coef_cr = {{-1}, {-1}, {1}, {1}},
        DO_cr = {{1}, {0}, {0}, {0}},
        Af_r = {0.2}, Ef_r = {0});
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 65 35

      * - Result
        - Value
      * - Conversion of acetic acid ``B1.X``
        - 0.255
      * - Molar flow ``S2.F_p[1]``
        - 100.00 mol/s
      * - Mole fraction of acetic acid ``S2.x_pc[1, 1]``
        - 0.372
      * - Mole fraction of methanol ``S2.x_pc[1, 2]``
        - 0.372
      * - Mole fraction of methyl acetate ``S2.x_pc[1, 3]``
        - 0.128
      * - Mole fraction of water ``S2.x_pc[1, 4]``
        - 0.128
      * - Heat added ``B1.Q``
        - -89.4 kW

The library contains this case as ``OMChemSim.Examples.CSTR.CSTRSimulation_Ex2``, with the feed conditions as equations instead of
in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 360;
     S1.x_pc[1, :] = {0.5, 0.5, 0, 0};
     S1.F_p[1] = 100;

``CSTRSimulation_Ex1`` in the same package has several steady states, and ``CSTRSimulation_Ex3`` has two reactions, one of them
reversible.

Plug Flow Reactor (PFR)
-----------------------

The **PFR** calculates the volume of a tubular reactor, and the residence time, for a given conversion of the base component.

Enter the common specifications and the :ref:`kinetics <kinetics>`. The conversion is given in the equation section, as
``X_r[1]`` if the base component is the first one in ``C``. It must be less than 1.

This model is limited to one irreversible reaction. It uses the rate constant at the feed temperature, and applies the pressure drop
at the outlet. If the temperature changes along the reactor or the pressure drop is large, use the `Discretised PFR`_.

Simulating a PFR
~~~~~~~~~~~~~~~~

Problem statement:

- **Reaction:** ethylene oxide + water → ethylene glycol
- **Kinetics:** first order in ethylene oxide, rate constant 0.005 1/s
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 360 K and 100000 Pa, mole fractions 0.2 ethylene oxide and 0.8 water
- **Reactor:** isothermal, pressure drop 90.56 Pa, 9.91 % conversion of ethylene oxide

1. Create a package named ``PFR``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``PFRSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Ethyleneoxide eth;
      parameter data.Water wat;
      parameter data.Ethyleneglycol eg;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {eth, wat, eg};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop ``PFR``
   from ``OMChemSim.UnitOperations.PFR`` and name it ``B1``. Drag and drop ``EnergyStream`` from ``OMChemSim.Streams`` and name it
   ``Energy``. Connect them as shown:

   .. image:: ../images/pfr-connected.png
      :alt: PFR connected to its feed, outlet and energy stream

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 100000,
   ``T_feed`` = 360, ``F_feed`` = 100 and ``z_feed`` = {0.2, 0.8, 0}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Reactor Specifications``, enter ``Pdel`` = 90.56:

   .. image:: ../images/pfr-par.png
      :alt: Tab Reactor Specifications in the parameter dialog of the PFR
      :width: 600px

7. In the tab ``Reactions``, the default values already are those of this reaction:

   .. image:: ../images/pfrx-par.png
      :alt: Tab Reactions in the parameter dialog of the PFR
      :width: 600px

8. In the text view, add the conversion to the equation section:

   .. code-block:: modelica

      B1.X_r[1] = 0.0991;

   Apart from the annotations and a package name in front of ``MS``, the model should now contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 100000, T_feed = 360,
        F_feed = 100, z_feed = {0.2, 0.8, 0});
      MS S2(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream Energy;
      OMChemSim.UnitOperations.PFR.PFR B1(
        Nc = Nc, C = C, Pdel = 90.56);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);
        connect(Energy.Out, B1.En);
        B1.X_r[1] = 0.0991;

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 65 35

      * - Result
        - Value
      * - Reactor volume ``B1.V``
        - 27.69 m\ :sup:`3`
      * - Residence time ``B1.tr``
        - 20.87 s
      * - Molar flow ``S2.F_p[1]``
        - 98.02 mol/s
      * - Mole fraction of ethylene oxide ``S2.x_pc[1, 1]``
        - 0.184
      * - Mole fraction of water ``S2.x_pc[1, 2]``
        - 0.796
      * - Mole fraction of ethylene glycol ``S2.x_pc[1, 3]``
        - 0.020
      * - Heat added ``B1.Q``
        - -461.5 kW

The library contains this case as ``OMChemSim.Examples.PFR.PFRSimulation``, with the feed conditions as equations instead of in the
dialog:

.. code-block:: modelica

   equation
     S1.P = 100000;
     S1.T = 360;
     S1.x_pc[1, :] = {0.2, 0.8, 0};
     S1.F_p[1] = 100;
     B1.X_r[1] = 0.0991;

Discretised PFR
---------------

The **Discretised PFR** divides the reactor into cells along its length, and calculates the phase equilibrium, the temperature and
the rates in each of them. Use it for reactors that are not isothermal, for several or reversible reactions, for a large pressure
drop, or if you need the profiles along the reactor.

Enter the common specifications, the :ref:`kinetics <kinetics>` and the number of cells ``N`` (default 20). Then give one more value
in the equation section, either the volume or the conversion of the first reaction's base component:

.. code-block:: modelica

   B1.V = 0.3;

.. code-block:: modelica

   B1.X = 0.5;

The profiles are ``T_z`` (temperature) and ``X_z`` (conversion), from the inlet to the outlet.

The library has two examples in ``OMChemSim.Examples.PFR``: ``DiscretisedPFRSimulation``, an adiabatic liquid-phase reactor, and
``DiscretisedPFRBoiling``, in which the liquid starts to boil along the reactor.
