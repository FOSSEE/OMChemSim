.. _tanks:

Separators/Tanks
================

.. list-table::
   :header-rows: 1
   :widths: 26 26 48

   * - Unit operation
     - Model
     - Use
   * - `Flash Column`_
     - ``Flash``
     - Separates vapour and liquid in equilibrium
   * - `Compound Separator`_
     - ``CompoundSeparator``
     - Splits a stream as specified for each component

Both are in ``OMChemSim.UnitOperations``.

Flash Column
------------

A **Flash Column** separates a stream into its vapour and its liquid. The two phases leave in equilibrium with each other.

It has three material streams, feed ``In``, vapour outlet ``Out1`` and liquid outlet ``Out2``, and one energy stream ``En`` with the heat
added. The energy stream only shows the heat, and can be left out.

The flash normally works at the temperature and pressure of the feed. To use other conditions, enter them in the tab
``Flash Specifications``. The temperature and the pressure can be given independently of each other:

.. list-table::
   :header-rows: 1
   :widths: 20 60 20

   * - Parameter
     - Description
     - Default
   * - ``BTdef``
     - ``true``: the separation temperature is given in ``Tdef``
     - ``false``
   * - ``Tdef``
     - Separation temperature, K
     - 298.15
   * - ``BPdef``
     - ``true``: the separation pressure is given in ``Pdef``
     - ``false``
   * - ``Pdef``
     - Separation pressure, Pa
     - 101325

If the mixture is all liquid or all vapour at these conditions, everything leaves through that outlet. The other outlet then has a
flow of 0 and shows the composition of the feed.

The heat ``Q``, in W, is the enthalpy of both outlets minus that of the feed. It is negative if heat is removed, and 0 if the flash
works at the temperature and pressure of the feed.

.. note::

   Version 2.1.0 and earlier have no ``En`` and ``Q``. If you added them to a flash of your own, remove them there: they are now
   in the library.

Simulating a Flash Column
~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 368 K and 101325 Pa, mole fractions 0.5, 0.5
- **Flash:** at the temperature and pressure of the feed

1. Create a package named ``Flash``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. The flash calculates the phase equilibrium itself, so it needs the property package too. Create a model named ``FlashSep`` in
   the same package:

   .. code-block:: modelica

      model FlashSep
        extends OMChemSim.UnitOperations.Flash;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end FlashSep;

3. Create another model named ``FlashSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

4. Open the diagram view. Drag and drop ``MS`` three times, and name the instances ``S1`` (feed), ``S2`` (liquid) and ``S3``
   (vapour). Drag and drop ``FlashSep`` and name it ``B1``. The upper outlet is the vapour, the lower one the liquid. Connect them
   as shown:

   .. image:: ../images/flash-connected.png
      :alt: Flash column connected to its feed and two outlets

   The red port at the bottom is for an energy stream. It can stay free.

5. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2`` and ``S3``.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

6. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 368, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

7. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Flash Specifications``, leave the default values:

   .. image:: ../images/flash-par.png
      :alt: Tab Flash Specifications in the parameter dialog of the flash column
      :width: 600px

8. Check the text view. Apart from the annotations and a package name in front of ``MS`` and ``FlashSep``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 368,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      MS S3(Nc = Nc, C = C);
      FlashSep B1(Nc = Nc, C = C);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out1, S3.In);
        connect(B1.Out2, S2.In);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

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
      * - Mole fraction of toluene ``x_pc[1, 2]``
        - 0.366
        - 0.588

   Both outlets are at 368 K and 101325 Pa.

To operate the same flash at 370 K, select ``true`` in ``BTdef`` and enter 370 in ``Tdef``:

.. code-block:: modelica

   FlashSep B1(Nc = Nc, C = C, BTdef = true, Tdef = 370);

The vapour flow then rises to 68.74 mol/s. The feed is still at 368 K, so heat is needed: ``B1.Q`` is 959895 W. To see it in a
stream, drag and drop ``EnergyStream`` from ``OMChemSim.Streams``, name it ``E1`` and connect it to the lower port of the flash:

.. code-block:: modelica

   OMChemSim.Streams.EnergyStream E1;
   equation
     connect(B1.En, E1.In);

The library contains the first case as ``OMChemSim.Examples.Flash.FlashSimulation``, with the feed conditions as equations instead
of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 368;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;

The package ``OMChemSim.Examples.Flash`` also has examples with the Peng-Robinson, Lee-Kesler-Plöcker and UNIQUAC packages.

Compound Separator
------------------

A **Compound Separator** splits a stream into two by a material balance. For each component, you specify how much goes to one of the
outlets; the rest goes to the other one. It does not calculate phase equilibrium, so it is useful when the result of a separation
is known but not its details.

It has three material streams, feed ``In`` and outlets ``Out1`` and ``Out2``, and one energy stream ``En`` with the heat added. The
energy stream only shows the heat, and can be left out. Both outlets have the temperature and pressure of the feed.

Enter in the tab ``Separator Specifications``:

- ``SepStrm``: the outlet that the values refer to, ``1`` for ``Out1`` or ``2`` for ``Out2``
- ``SepSpec_c``: how the value of each component is given, with one entry for each component in the order of ``C``

The values themselves are given in the equation section, in the variable ``SepVal_c``:

.. list-table::
   :header-rows: 1
   :widths: 30 58 12

   * - ``SepSpec_c``
     - Value in ``SepVal_c``
     - Unit
   * - ``MolarFlow`` (default)
     - Molar flow in the specified outlet
     - mol/s
   * - ``MassFlow``
     - Mass flow in the specified outlet
     - g/s
   * - ``InletMolarPercent``
     - Part of the inlet flow of the component
     - %
   * - ``InletMassPercent``
     - The same: both percentages are equal
     - %

Each value must lie between 0 and the flow of the component in the feed, or 100 for a percentage. Otherwise the simulation stops
with a message. A component can go completely to one outlet. If everything goes to one outlet, choose that one in ``SepStrm``.

.. note::

   In version 2.0.0 and earlier, ``SepSpec_c`` is the text option ``SepFact_c`` (``"Molar_Flow"``, ``"Mass_Flow"``,
   ``"Inlet_Molar_Flow_Percent"`` or ``"Inlet_Mass_Flow_Percent"``). It still works in later 2.x versions, but it is deprecated
   and will be removed in version 3.0.

Simulating a Compound Separator
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 298.15 K and 101325 Pa, mole fractions 0.5, 0.5
- **Specification:** 20 mol/s of benzene and 1500 g/s of toluene in the first outlet

1. Create a package named ``CompoundSeparator``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``CompSepSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

3. Open the diagram view. Drag and drop ``MS`` three times, and name the instances ``S1`` (feed), ``S2`` (first outlet) and ``S3``
   (second outlet). Drag and drop ``CompoundSeparator`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Drag and drop
   ``EnergyStream`` from ``OMChemSim.Streams`` and name it ``E1``. The upper outlet is ``Out1``, the lower one ``Out2``. Connect
   them as shown:

   .. image:: ../images/cs-connected.png
      :alt: Compound separator connected to its streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2`` and ``S3``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 298.15, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Separator Specifications``, enter ``1`` in ``SepStrm``, and enter
   ``{OMChemSim.Types.SeparationSpec.MolarFlow, OMChemSim.Types.SeparationSpec.MassFlow}`` in ``SepSpec_c``:

   .. image:: ../images/cs-par.png
      :alt: Tab Separator Specifications in the parameter dialog of the compound separator
      :width: 600px

7. In the text view, add the values to the equation section, in the order of ``C``:

   .. code-block:: modelica

      B1.SepVal_c = {20, 1500};

   Apart from the annotations and a package name in front of ``MS``, the model should now contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 298.15,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      MS S3(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      OMChemSim.UnitOperations.CompoundSeparator B1(
        Nc = Nc, C = C, SepStrm = 1,
        SepSpec_c = {OMChemSim.Types.SeparationSpec.MolarFlow,
                     OMChemSim.Types.SeparationSpec.MassFlow});
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out1, S2.In);
        connect(B1.Out2, S3.In);
        connect(E1.Out, B1.En);
        B1.SepVal_c = {20, 1500};

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 25 25

      * - Result
        - ``S2``
        - ``S3``
      * - Molar flow ``F_p[1]``
        - 36.28 mol/s
        - 63.72 mol/s
      * - Molar flow of benzene ``F_pc[1, 1]``
        - 20.00 mol/s
        - 30.00 mol/s
      * - Molar flow of toluene ``F_pc[1, 2]``
        - 16.28 mol/s
        - 33.72 mol/s
      * - Mole fraction of benzene ``x_pc[1, 1]``
        - 0.551
        - 0.471

   The heat added, ``B1.Q``, is practically zero, because all three streams are ideal liquids at the same temperature.

The library contains this case as ``OMChemSim.Examples.CompoundSeparator.CompSepSimulation``, with the feed conditions as equations
instead of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 298.15;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;
     B1.SepVal_c = {20, 1500};
