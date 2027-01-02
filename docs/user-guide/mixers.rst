.. _mixers:

Mixers and Splitters
====================

.. list-table::
   :header-rows: 1
   :widths: 25 25 50

   * - Unit operation
     - Model
     - Use
   * - `Mixer`_
     - ``Mixer``
     - Mixes any number of streams into one
   * - `Splitter`_
     - ``Splitter``
     - Splits one stream into any number of streams

Both are in ``OMChemSim.UnitOperations``.

Mixer
-----

A **Mixer** mixes several material streams into one. No heat is added or lost: the enthalpy of the outlet is that of all inlets
together, and the outlet stream calculates its temperature and phases from it.

It has ``NI`` inlets, ``In[1]`` to ``In[NI]``, and one outlet ``Out``. ``NI`` is 6 if it is not changed.

The inlets can have different pressures. Select in ``PressureCalc`` (tab ``Mixer Specifications``) how the outlet pressure is
calculated:

.. list-table::
   :header-rows: 1
   :widths: 35 65

   * - ``PressureCalc``
     - Outlet pressure
   * - ``InletMinimum`` (default)
     - Lowest inlet pressure
   * - ``InletAverage``
     - Average of the inlet pressures. It does not depend on the flows
   * - ``InletMaximum``
     - Highest inlet pressure

.. note::

   In version 2.0.0 and earlier, this is the text option ``outPress`` (``"Inlet_Minimum"``, ``"Inlet_Average"`` or
   ``"Inlet_Maximum"``). It still works in later 2.x versions, but it is deprecated and will be removed in version 3.0.

Simulating a Mixer
~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** methanol, ethanol, water
- **Property package:** Raoult's law
- **Specification:** the outlet pressure is the average of the inlet pressures
- **Feeds:** six streams. The fractions are in the order of the components:

.. list-table::
   :header-rows: 1
   :widths: 14 20 18 20 28

   * - Stream
     - ``P_feed`` (Pa)
     - ``T_feed`` (K)
     - ``F_feed`` (mol/s)
     - ``z_feed``
   * - ``S1``
     - 101325
     - 353
     - 100
     - {0.25, 0.25, 0.5}
   * - ``S2``
     - 202650
     - 353
     - 100
     - {0, 0, 1}
   * - ``S3``
     - 126523
     - 353
     - 300
     - {0.3, 0.3, 0.4}
   * - ``S4``
     - 215365
     - 353
     - 500
     - {0.25, 0.25, 0.5}
   * - ``S5``
     - 152365
     - 353
     - 400
     - {0.2, 0.4, 0.4}
   * - ``S6``
     - 152568
     - 353
     - 200
     - {0, 1, 0}

1. Create a package named ``Mixer``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``MixerSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Methanol meth;
      parameter data.Ethanol eth;
      parameter data.Water wat;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {meth, eth, wat};

3. Open the diagram view. Drag and drop ``MS`` seven times, and name the instances ``S1`` to ``S6`` (feeds) and ``S7``
   (outlet). Drag and drop ``Mixer`` from ``OMChemSim.UnitOperations`` and name it ``B1``.

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for all other
   streams.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the values of the table above (see :ref:`streams`). Do the same
   for ``S2`` to ``S6``.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Mixer Specifications``, enter ``6`` in ``NI`` and select ``InletAverage`` in ``PressureCalc``:

   .. image:: ../images/mixer-par.png
      :alt: Tab Mixer Specifications in the parameter dialog of the mixer
      :width: 600px

7. Connect the streams as shown. All feeds go to the same port of the mixer. When OMEdit asks for the index of the port, give
   each feed its own number from 1 to 6:

   .. image:: ../images/mixer-connected.png
      :alt: Mixer connected to six feeds and its outlet

8. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 353,
        F_feed = 100, z_feed = {0.25, 0.25, 0.5});
      MS S2(Nc = Nc, C = C, IsFeed = true,
        P_feed = 202650, T_feed = 353,
        F_feed = 100, z_feed = {0, 0, 1});
      MS S3(Nc = Nc, C = C, IsFeed = true,
        P_feed = 126523, T_feed = 353,
        F_feed = 300, z_feed = {0.3, 0.3, 0.4});
      MS S4(Nc = Nc, C = C, IsFeed = true,
        P_feed = 215365, T_feed = 353,
        F_feed = 500, z_feed = {0.25, 0.25, 0.5});
      MS S5(Nc = Nc, C = C, IsFeed = true,
        P_feed = 152365, T_feed = 353,
        F_feed = 400, z_feed = {0.2, 0.4, 0.4});
      MS S6(Nc = Nc, C = C, IsFeed = true,
        P_feed = 152568, T_feed = 353,
        F_feed = 200, z_feed = {0, 1, 0});
      MS S7(Nc = Nc, C = C);
      OMChemSim.UnitOperations.Mixer B1(Nc = Nc, C = C, NI = 6,
        PressureCalc = OMChemSim.Types.OutletPressure.InletAverage);
      equation
        connect(S1.Out, B1.In[1]);
        connect(S2.Out, B1.In[2]);
        connect(S3.Out, B1.In[3]);
        connect(S4.Out, B1.In[4]);
        connect(S5.Out, B1.In[5]);
        connect(S6.Out, B1.In[6]);
        connect(B1.Out, S7.In);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 40 28 32

      * - Result
        - Variable
        - Value
      * - Outlet pressure
        - ``S7.P``
        - 158466 Pa
      * - Outlet temperature
        - ``S7.T``
        - 353.0 K
      * - Outlet molar flow
        - ``S7.F_p[1]``
        - 1600 mol/s
      * - Outlet mole fractions
        - ``S7.x_pc[1, :]``
        - 0.2, 0.375, 0.425
      * - Outlet vapour fraction
        - ``S7.xvap``
        - 0

The library contains this case as ``OMChemSim.Examples.Mixer.MixerSimulation``, with the feed conditions as equations instead of
in the dialog. For ``S1``:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 353;
     S1.F_p[1] = 100;
     S1.x_pc[1, :] = {0.25, 0.25, 0.5};

Leave ``IsFeed`` unticked for the streams with equations.

Splitter
--------

A **Splitter** splits one material stream into several. All outlets have the composition, temperature and pressure of the inlet;
only their flows differ.

It has one inlet ``In`` and ``No`` outlets, ``Out[1]`` to ``Out[No]``.

Select in ``SplitCalc`` (tab ``Splitter Specifications``) how the flows of the outlets are given. The values themselves are
given in the equation section, in the variable ``SpecVal_s`` with one value for each outlet:

.. list-table::
   :header-rows: 1
   :widths: 26 26 10 38

   * - ``SplitCalc``
     - Values in ``SpecVal_s``
     - Unit
     - Example for a feed of 100 mol/s
   * - ``SplitRatio`` (default)
     - Fraction of the inlet flow
     - –
     - ``B1.SpecVal_s = {0.2, 0.8};``
   * - ``MolarFlow``
     - Molar flow
     - mol/s
     - ``B1.SpecVal_s = {20, 80};``
   * - ``MassFlow``
     - Mass flow
     - g/s
     - ``B1.SpecVal_s = {1702.5, 6810};``

The split ratios must add up to 1, and the molar or mass flows to the inlet flow. Otherwise the simulation stops with a message.

If the inlet flow is not known beforehand, give the values of all outlets except one, and an equation for the total. The splitter
then calculates the last outlet:

.. code-block:: modelica

   equation
     B1.SpecVal_s[1] = 20;
     sum(B1.Fout_c) = B1.Fin;

.. note::

   In version 2.0.0 and earlier, ``SplitCalc`` is the text option ``CalcType`` (``"Split_Ratio"``, ``"Molar_Flow"`` or
   ``"Mass_Flow"``). It still works in later 2.x versions, but it is deprecated and will be removed in version 3.0.

Simulating a Splitter
~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 300 K and 101325 Pa, mole fractions 0.5, 0.5
- **Specification:** two outlets with 20 and 80 mol/s

1. Create a package named ``Splitter``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``SplitterSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

3. Open the diagram view. Drag and drop ``MS`` three times, and name the instances ``S1`` (feed), ``S2`` and ``S3`` (outlets).
   Drag and drop ``Splitter`` from ``OMChemSim.UnitOperations`` and name it ``B1``.

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for all other
   streams.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 300, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Splitter Specifications``, enter ``2`` in ``No`` and select ``MolarFlow`` in ``SplitCalc``:

   .. image:: ../images/splitter-par.png
      :alt: Tab Splitter Specifications in the parameter dialog of the splitter
      :width: 600px

7. Connect the streams as shown. When OMEdit asks for the index of the outlet port, enter 1 for ``S2`` and 2 for ``S3``:

   .. image:: ../images/splitter-connected.png
      :alt: Splitter connected to its feed and two outlets

8. In the text view, add the outlet flows to the equation section:

   .. code-block:: modelica

      B1.SpecVal_s = {20, 80};

   Apart from the annotations and a package name in front of ``MS``, the model should now contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 300,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      MS S3(Nc = Nc, C = C);
      OMChemSim.UnitOperations.Splitter B1(Nc = Nc, C = C, No = 2,
        SplitCalc = OMChemSim.Types.SplitSpec.MolarFlow);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out[1], S2.In);
        connect(B1.Out[2], S3.In);
        B1.SpecVal_s = {20, 80};

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 40 30 30

      * - Result
        - ``S2``
        - ``S3``
      * - Molar flow ``F_p[1]``
        - 20 mol/s
        - 80 mol/s
      * - Mass flow ``Fm_p[1]``
        - 1702.5 g/s
        - 6810.0 g/s
      * - Temperature ``T``
        - 300 K
        - 300 K

The library contains this case as ``OMChemSim.Examples.Splitter.SplitterSimulation``, with the feed conditions as equations
instead of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 300;
     S1.F_p[1] = 100;
     S1.x_pc[1, :] = {0.5, 0.5};
     B1.SpecVal_s = {20, 80};
