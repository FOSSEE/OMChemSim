.. _columns:

Columns
=======

.. list-table::
   :header-rows: 1
   :widths: 24 34 42

   * - Unit operation
     - Model
     - Use
   * - `Shortcut Column`_
     - ``ShortcutColumn``
     - Quick estimate of a distillation
   * - `Distillation Column`_
     - ``DistillationColumn.DistCol``
     - Distillation, stage by stage
   * - `Absorption Column`_
     - ``AbsorptionColumn.AbsCol``
     - Absorption, stage by stage

All three are in ``OMChemSim.UnitOperations``.

Shortcut Column
---------------

The **Shortcut Column** estimates the size of a distillation column with the Fenske-Underwood-Gilliland method. Use it to find
the number of stages and the feed stage before you simulate a `Distillation Column`_.

It has three material streams, feed ``In``, distillate ``Out1`` and bottoms ``Out2``, and two energy streams, condenser ``En1`` and
reboiler ``En2``. The energy streams only show the heat, and can be left out.

Enter in the tab ``Column Specifications``:

- ``LKey``: the light key, as its position in ``C``. It is the heaviest component that should go to the distillate.
- ``HKey``: the heavy key. It is the lightest component that should go to the bottoms.
- ``CondType``: ``Total`` (default) for a liquid distillate, or ``Partial`` for a vapour distillate

The other specifications are given in the equation section:

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Variable
     - Meaning
   * - ``x_pc[2, LKey]``
     - Mole fraction of the light key in the bottoms
   * - ``x_pc[3, HKey]``
     - Mole fraction of the heavy key in the distillate
   * - ``RR``
     - Reflux ratio
   * - ``Pcond``, ``Preb``
     - Pressure of the condenser and the reboiler, Pa

Both mole fractions must be smaller than in the feed. ``RR`` must be larger than the minimum reflux ratio ``RRmin``, which the column
calculates. You can also give it relative to the minimum:

.. code-block:: modelica

   B1.RR = 1.3 * B1.RRmin;

The results are:

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Variable
     - Meaning
   * - ``RRmin``
     - Minimum reflux ratio
   * - ``Ntmin``
     - Minimum number of stages, at total reflux
   * - ``Nt``
     - Number of stages at the reflux ratio ``RR``
   * - ``Intray``
     - Feed stage, counted from the bottom
   * - ``Tcond``, ``Treb``
     - Temperature of the condenser and the reboiler, K
   * - ``Qc``
     - Heat removed in the condenser, W
   * - ``Qr``
     - Heat added in the reboiler, W

.. note::

   ``Ntmin``, ``Nt`` and ``Intray`` include the reboiler but not the condenser. The `Distillation Column`_ includes both, and counts
   its stages from the top. There, use ``Nt + 1`` stages and the feed stage ``Nt + 1 - Intray``, both rounded.

The relative volatilities are those at the feed, and are taken as constant. The result is therefore rough for strongly non-ideal
mixtures, and the method cannot describe an azeotrope.

.. note::

   In version 2.0.0 and earlier, the condenser type of both distillation models is the text option ``Ctype`` (``"Total"`` or
   ``"Partial"``). It still works in later 2.x versions, but it is deprecated and will be removed in version 3.0.

Simulating a Shortcut Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 370 K and 101325 Pa, mole fractions 0.5, 0.5
- **Column:** total condenser, 101325 Pa, reflux ratio 2
- **Products:** 1 mol% toluene in the distillate, 1 mol% benzene in the bottoms

1. Create a package named ``ShortcutColumn``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. The column needs the property package too. Create a model named ``Shortcut`` in the same package:

   .. code-block:: modelica

      model Shortcut
        extends OMChemSim.UnitOperations.ShortcutColumn;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end Shortcut;

3. Create another model named ``ShortcutSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

4. Open the diagram view. Drag and drop ``MS`` three times, and name the instances ``S1`` (feed), ``S2`` (distillate) and ``S3``
   (bottoms). Drag and drop ``Shortcut`` and name it ``B1``. Drag and drop ``EnergyStream`` from ``OMChemSim.Streams`` twice, and
   name the instances ``E1`` (condenser) and ``E2`` (reboiler). Connect them as shown:

   .. image:: ../images/sc-connected.png
      :alt: Shortcut column connected to its feed, products and energy streams

5. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2`` and ``S3``.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

6. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 370, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

7. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab ``Column Specifications``,
   enter ``HKey`` = 2 for toluene and ``LKey`` = 1 for benzene:

   .. image:: ../images/sc-par.png
      :alt: Tab Column Specifications in the parameter dialog of the shortcut column
      :width: 600px

8. In the text view, add the other specifications to the equation section:

   .. code-block:: modelica

      B1.Pcond = 101325;
      B1.Preb = 101325;
      B1.x_pc[2, B1.LKey] = 0.01;
      B1.x_pc[3, B1.HKey] = 0.01;
      B1.RR = 2;

   Apart from the annotations and a package name in front of ``MS`` and ``Shortcut``, the model should now contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 370,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      MS S3(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      OMChemSim.Streams.EnergyStream E2;
      Shortcut B1(Nc = Nc, C = C, HKey = 2, LKey = 1);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out1, S2.In);
        connect(B1.Out2, S3.In);
        connect(B1.En1, E1.In);
        connect(E2.Out, B1.En2);
        B1.Pcond = 101325;
        B1.Preb = 101325;
        B1.x_pc[2, B1.LKey] = 0.01;
        B1.x_pc[3, B1.HKey] = 0.01;
        B1.RR = 2;

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 65 35

      * - Result
        - Value
      * - Minimum reflux ratio ``B1.RRmin``
        - 1.92
      * - Minimum number of stages ``B1.Ntmin``
        - 10.2
      * - Number of stages ``B1.Nt``
        - 31.6
      * - Feed stage from the bottom ``B1.Intray``
        - 15.8
      * - Molar flow of the distillate ``S2.F_p[1]``
        - 50.00 mol/s
      * - Temperature of the condenser ``B1.Tcond``
        - 353.5 K
      * - Temperature of the reboiler ``B1.Treb``
        - 383.1 K
      * - Heat removed in the condenser ``B1.Qc``
        - 4617.9 kW
      * - Heat added in the reboiler ``B1.Qr``
        - 2437.7 kW

The library contains this case as ``OMChemSim.Examples.ShortcutColumn.ShortcutSimulation``, with the feed conditions as equations
instead of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 370;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;

Other property packages
~~~~~~~~~~~~~~~~~~~~~~~

With another package than Raoult's law, the shortcut column also needs a state model with the same package, for example:

.. code-block:: modelica

   model StateWilson
     extends OMChemSim.Files.Models.MixtureState;
     extends OMChemSim.Files.ThermodynamicPackages.Wilson;
   end StateWilson;

   model ShortcutWilson
     extends OMChemSim.UnitOperations.ShortcutColumn(
       redeclare model State = StateWilson);
     extends OMChemSim.Files.ThermodynamicPackages.Wilson;
   end ShortcutWilson;

``OMChemSim.Examples.ShortcutColumn.MethanolWater_Wilson`` is an example of this.

Distillation Column
-------------------

The **Distillation Column** calculates the equilibrium, the material balance and the energy balance of every stage.

It has one or more feeds ``In_s``, the distillate ``Dist`` and the bottoms ``Bot``, and two energy streams, condenser ``Cduty`` and
reboiler ``Rduty``. The energy streams only show the heat, and can be left out. The column can also have
`side draws <#side-draws>`_ ``Out_s``.

Enter in the tab ``Column Specifications``:

.. list-table::
   :header-rows: 1
   :widths: 24 76

   * - Parameter
     - Description
   * - ``Nt``
     - Number of stages, at least 3. Stage 1 is the condenser, stage ``Nt`` is the reboiler
   * - ``Ni``
     - Number of feeds (default 1)
   * - ``InT_s``
     - Stage of each feed, for example {3}, or {3, 4} for two feeds
   * - ``CondType``
     - ``Total`` (default) for a liquid distillate, ``Partial`` for a vapour distillate

A stage can have one feed only. If two streams enter at the same stage, combine them in a :ref:`mixer <mixers>` first.

The other specifications are given in the equation section:

- The pressures of the condenser, ``condenser.P``, and the reboiler, ``reboiler.P``. The pressure of the trays lies linearly between
  them.
- Two more values. The usual ones are the reflux ratio ``RR`` and the molar flow of the bottoms or the distillate. Instead of one of
  them, you can give a mole fraction in a product. Do not give the flows of both products, because each follows from the other.

.. note::

   The energy stream of the reboiler shows the heat *removed*, so its value is negative. In the shortcut column it is positive.

Simulating a Distillation Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s at 298.15 K and 101325 Pa, mole fractions 0.5, 0.5
- **Column:** 4 stages, feed on stage 3, partial condenser, 101325 Pa
- **Specifications:** reflux ratio 2, bottoms 50 mol/s

1. Create a package named ``Distillation``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. The condenser, the trays and the reboiler need the property package too. Create three more models in the same package:

   .. code-block:: modelica

      model Condenser
        extends OMChemSim.UnitOperations.DistillationColumn.Cond;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end Condenser;

      model Tray
        extends OMChemSim.UnitOperations.DistillationColumn.DistTray;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end Tray;

      model Reboiler
        extends OMChemSim.UnitOperations.DistillationColumn.Reb;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end Reboiler;

3. Create a model named ``DistColumn`` in the same package. It is the column with these three models in it:

   .. code-block:: modelica

      model DistColumn
        extends OMChemSim.UnitOperations.DistillationColumn.DistCol(
          redeclare Condenser condenser(Nc = Nc, C = C),
          redeclare Reboiler reboiler(Nc = Nc, C = C),
          redeclare Tray tray[Nt - 2](each Nc = Nc, each C = C));
      end DistColumn;

4. Create another model named ``DistillationSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

5. Open the diagram view. Drag and drop ``MS`` three times, and name the instances ``S1`` (feed), ``S2`` (distillate) and ``S3``
   (bottoms). Drag and drop ``DistColumn`` and name it ``B1``. Drag and drop ``EnergyStream`` from ``OMChemSim.Streams`` twice, and
   name the instances ``E1`` (condenser) and ``E2`` (reboiler).

6. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2`` and ``S3``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

7. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 298.15, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

8. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Column Specifications``, enter ``Nt`` = 4, ``Ni`` = 1 and ``InT_s`` = {3}, and choose ``Partial`` in ``CondType``:

   .. image:: ../images/dist-par.png
      :alt: Tab Column Specifications in the parameter dialog of the distillation column
      :width: 600px

   Leave the group ``Side Draws`` below these fields as it is.

9. Connect the streams as shown. When OMEdit asks for the index of the feed port, enter 1:

   .. image:: ../images/dist-connected.png
      :alt: Distillation column connected to its feed, products and energy streams

10. In the text view, add the other specifications to the equation section:

    .. code-block:: modelica

       B1.condenser.P = 101325;
       B1.reboiler.P = 101325;
       B1.RR = 2;
       S3.F_p[1] = 50;

    Apart from the annotations and a package name in front of ``MS`` and ``DistColumn``, the model should now contain:

    .. code-block:: modelica

       MS S1(Nc = Nc, C = C, IsFeed = true,
         P_feed = 101325, T_feed = 298.15,
         F_feed = 100, z_feed = {0.5, 0.5});
       MS S2(Nc = Nc, C = C);
       MS S3(Nc = Nc, C = C);
       OMChemSim.Streams.EnergyStream E1;
       OMChemSim.Streams.EnergyStream E2;
       DistColumn B1(Nc = Nc, C = C, Nt = 4, Ni = 1, InT_s = {3},
         CondType = OMChemSim.Types.CondenserType.Partial);
       equation
         connect(S1.Out, B1.In_s[1]);
         connect(B1.Dist, S2.In);
         connect(B1.Bot, S3.In);
         connect(B1.Cduty, E1.In);
         connect(B1.Rduty, E2.In);
         B1.condenser.P = 101325;
         B1.reboiler.P = 101325;
         B1.RR = 2;
         S3.F_p[1] = 50;

11. Click on **Simulate**. The results in the **Plotting** perspective should be:

    .. list-table::
       :header-rows: 1
       :widths: 50 25 25

       * - Result
         - Distillate ``S2``
         - Bottoms ``S3``
       * - Molar flow ``F_p[1]``
         - 50.00 mol/s
         - 50.00 mol/s
       * - Mole fraction of benzene ``x_pc[1, 1]``
         - 0.794
         - 0.206
       * - Mole fraction of toluene ``x_pc[1, 2]``
         - 0.206
         - 0.794
       * - Temperature ``T``
         - 362.5 K
         - 375.0 K

    The heat removed in the condenser, ``E1.Q``, is 3264.8 kW. The value of the reboiler, ``E2.Q``, is -5966.3 kW, so 5966.3 kW are
    added.

To see the profile of the column, look at these variables of ``B1``:

.. list-table::
   :header-rows: 1
   :widths: 25 22 28 25

   * - Stage
     - Temperature
     - Liquid leaving
     - Vapour leaving
   * - Condenser
     - ``condenser.T``
     - ``condenser.Fliqout``
     - ``condenser.Fout`` if partial
   * - Stage *i*, tray *i* - 1
     - ``tray[i-1].T``
     - ``tray[i-1].Fliq_s[2]``
     - ``tray[i-1].Fvap_s[2]``
   * - Reboiler
     - ``reboiler.T``
     - ``reboiler.Fout``
     - ``reboiler.Fvapout``

The library contains this case as ``OMChemSim.Examples.Distillation.DistillationSimulation_Ex1``, with the feed conditions as
equations instead of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 298.15;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;

The same package has examples with a total condenser, more stages, two feeds, a side draw, and with the Wilson, NRTL and
Peng-Robinson packages.

Side draws
~~~~~~~~~~

A side draw takes a part of the liquid or the vapour of a stage out of the column as another product. This way, one column can give
more than two products. Enter in the group ``Side Draws`` of the tab ``Column Specifications``:

.. list-table::
   :header-rows: 1
   :widths: 24 76

   * - Parameter
     - Description
   * - ``Nout``
     - Number of side draws (default 0)
   * - ``OutT_s``
     - Stage of each side draw, for example {13}, or {5, 13} for two side draws
   * - ``OutPhase``
     - Phase of the side draws: ``Liquid`` (default) or ``Vapour``
   * - ``OutPhase_s``
     - Only if the side draws have different phases: a list with the phase of each one

For one vapour side draw from stage 13, the tab looks like this:

.. image:: ../images/dist-side-draw-par.png
   :alt: Tab Column Specifications of a distillation column with one vapour side draw from stage 13
   :width: 600px

.. note::

   When the phases differ, type the whole list ``OutPhase_s`` with its braces, for example
   ``{OMChemSim.Types.SideDrawPhase.Liquid, OMChemSim.Types.SideDrawPhase.Vapour}``. If you choose an entry from the drop-down of this
   field, OMEdit enters one phase without braces, and OpenModelica reports a *non-array modification*.

A side draw can leave any stage except the condenser and the reboiler. Each stage can have one. To divide it further, connect it to a
:ref:`splitter <mixers>`.

Connect each side draw to a material stream, and give one more value for it in the equation section. This is usually its molar flow.
Instead, you can give a mole fraction in one of the products.

In this example, a column separates benzene, toluene and o-xylene. Benzene is the distillate, o-xylene the bottoms, and toluene leaves
as a vapour below the feed:

.. image:: ../images/dist-side-draw.png
   :alt: Distillation column with the side draw S4, which leaves at the column wall

The port of the side draws is on the right wall of the column, always at the same height. When OMEdit asks for its index, enter 1 for
the first side draw in ``OutT_s``. The complete model is:

.. code-block:: modelica

   import data = OMChemSim.Files.ChemsepDatabase;
   parameter data.Benzene benz;
   parameter data.Toluene tol;
   parameter data.Oxylene xyl;
   parameter Integer Nc = 3;
   parameter data.GeneralProperties C[Nc] = {benz, tol, xyl};
   MS S1(Nc = Nc, C = C, IsFeed = true,
     P_feed = 101325, T_feed = 298.15,
     F_feed = 100, z_feed = {0.33, 0.34, 0.33});
   MS S2(Nc = Nc, C = C);
   MS S3(Nc = Nc, C = C);
   MS S4(Nc = Nc, C = C);
   DistColumn B1(Nc = Nc, C = C, Nt = 20, Ni = 1, InT_s = {8},
     Nout = 1, OutT_s = {13},
     OutPhase = OMChemSim.Types.SideDrawPhase.Vapour);
   equation
     connect(S1.Out, B1.In_s[1]);
     connect(B1.Dist, S2.In);
     connect(B1.Bot, S3.In);
     connect(B1.Out_s[1], S4.In);
     B1.condenser.P = 101325;
     B1.reboiler.P = 101325;
     B1.RR = 4;
     S3.F_p[1] = 34;
     S4.F_p[1] = 33;

The results are:

.. list-table::
   :header-rows: 1
   :widths: 40 20 20 20

   * - Result
     - Distillate ``S2``
     - Side draw ``S4``
     - Bottoms ``S3``
   * - Molar flow ``F_p[1]``
     - 33.00 mol/s
     - 33.00 mol/s
     - 34.00 mol/s
   * - Mole fraction of benzene ``x_pc[1, 1]``
     - 0.974
     - 0.026
     - 0.000
   * - Mole fraction of toluene ``x_pc[1, 2]``
     - 0.026
     - 0.892
     - 0.110
   * - Mole fraction of o-xylene ``x_pc[1, 3]``
     - 0.000
     - 0.083
     - 0.890
   * - Temperature ``T``
     - 353.8 K
     - 387.6 K
     - 411.9 K

A side draw is usually less pure than the product of a second column: above the feed it contains light components, and below it heavy
ones. Below the feed, a vapour draw is purer than a liquid draw from the same stage, because the heavy components prefer the liquid.
Above the feed, a liquid draw is purer.

The flow to the next stage, ``tray[i-1].Fliq_s[2]`` or ``tray[i-1].Fvap_s[2]``, does not include the side draw. If more is drawn than
the stage has, this flow becomes negative and the simulation stops with a message. A higher reflux ratio then helps.

The library contains this case as ``OMChemSim.Examples.Distillation.DistillationSimulation_Ex6``.

If the column does not solve
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

The solver starts from an approximate profile, which the column calculates from the guesses in the tab ``Initialization``. The guesses
do not change the result.

.. list-table::
   :header-rows: 1
   :widths: 24 46 30

   * - Guess
     - Meaning
     - Default
   * - ``Pg``
     - Pressure, Pa
     - 101325
   * - ``Fg``
     - Feed flow, mol/s
     - 60
   * - ``zguess``
     - Mole fractions of the feed
     - Equal for all components
   * - ``RRguess``
     - Reflux ratio
     - 2
   * - ``DFguess``
     - Distillate flow divided by the feed flow
     - 0.5
   * - ``SFguess_s``
     - Flow of each side draw divided by the feed flow
     - 0.1 for each

- If the column is not at atmospheric pressure, always set ``Pg`` to about its pressure.
- If you specify a mole fraction, set ``RRguess`` and ``DFguess`` near the expected values.
- If it still fails, start with specifications that are easy to meet, such as the reflux ratio and the bottoms flow.

Absorption Column
-----------------

The **Absorption Column** brings a gas into contact with a liquid that flows down the column. It has no condenser and no reboiler. It
can also be used as a stripper, in which a gas removes a component from the liquid.

It has four material streams: the liquid enters at the top, ``In_Top``, and the gas at the bottom, ``In_Bot``. The gas leaves at the
top, ``Out_Top``, and the liquid at the bottom, ``Out_Bot``.

The only specification is the number of stages ``Nt`` in the tab ``Column Specifications``. It must be at least 2, and stage 1 is at the
top. The pressure at the top is that of the liquid feed, the pressure at the bottom that of the gas feed. In between, it changes
linearly. No heat is added or removed.

Simulating an Absorption Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** acetone, air, water
- **Property package:** Raoult's law
- **Liquid feed:** 30 mol/s of water at 325 K and 101325 Pa
- **Gas feed:** 30 mol/s at 335 K and 101325 Pa, mole fractions 0.5 acetone and 0.5 air
- **Column:** 10 stages

1. Create a package named ``Absorption``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. The trays need the property package too. Create a model named ``Tray`` in the same package, and a model named ``AbsColumn`` that is
   the column with these trays:

   .. code-block:: modelica

      model Tray
        extends OMChemSim.UnitOperations.AbsorptionColumn.AbsTray;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end Tray;

      model AbsColumn
        extends OMChemSim.UnitOperations.AbsorptionColumn.AbsCol(
          redeclare Tray tray[Nt](each Nc = Nc, each C = C));
      end AbsColumn;

3. Create another model named ``AbsorptionSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Acetone acet;
      parameter data.Air air;
      parameter data.Water wat;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {acet, air, wat};

4. Open the diagram view. Drag and drop ``MS`` four times, and name the instances ``S1`` (liquid feed), ``S2`` (gas feed), ``S3`` (gas
   outlet) and ``S4`` (liquid outlet). Drag and drop ``AbsColumn`` and name it ``B1``. Connect them as shown, with ``S1`` and ``S3`` at
   the top:

   .. image:: ../images/abs-connected.png
      :alt: Absorption column connected to its two feeds and two outlets

5. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``, ``S3`` and ``S4``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

6. In the tab ``Feed`` of ``S1`` and ``S2``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`):

   .. list-table::
      :header-rows: 1
      :widths: 30 35 35

      * - Parameter
        - Liquid ``S1``
        - Gas ``S2``
      * - ``P_feed``
        - 101325
        - 101325
      * - ``T_feed``
        - 325
        - 335
      * - ``F_feed``
        - 30
        - 30
      * - ``z_feed``
        - {0, 0, 1}
        - {0.5, 0.5, 0}

7. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Column Specifications``, enter ``Nt`` = 10:

   .. image:: ../images/abs-par.png
      :alt: Tab Column Specifications in the parameter dialog of the absorption column
      :width: 600px

8. Check the text view. Apart from the annotations and a package name in front of ``MS`` and ``AbsColumn``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 325,
        F_feed = 30, z_feed = {0, 0, 1});
      MS S2(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 335,
        F_feed = 30, z_feed = {0.5, 0.5, 0});
      MS S3(Nc = Nc, C = C);
      MS S4(Nc = Nc, C = C);
      AbsColumn B1(Nc = Nc, C = C, Nt = 10);
      equation
        connect(S1.Out, B1.In_Top);
        connect(S2.Out, B1.In_Bot);
        connect(B1.Out_Top, S3.In);
        connect(B1.Out_Bot, S4.In);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 25 25

      * - Result
        - Gas ``S3``
        - Liquid ``S4``
      * - Molar flow ``F_p[1]``
        - 25.62 mol/s
        - 34.38 mol/s
      * - Mole fraction of acetone ``x_pc[1, 1]``
        - 0.080
        - 0.376
      * - Mole fraction of air ``x_pc[1, 2]``
        - 0.585
        - 0.0004
      * - Mole fraction of water ``x_pc[1, 3]``
        - 0.334
        - 0.623
      * - Temperature ``T``
        - 346.2 K
        - 329.9 K

   The water absorbs 86 % of the acetone. The gas leaves warmer than both feeds, because the acetone condenses.

The library contains this case as ``OMChemSim.Examples.Absorption.AbsorptionSimulation``, with the feed conditions as equations instead
of in the dialog:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 325;
     S1.x_pc[1, :] = {0, 0, 1};
     S1.F_p[1] = 30;
     S2.P = 101325;
     S2.T = 335;
     S2.x_pc[1, :] = {0.5, 0.5, 0};
     S2.F_p[1] = 30;

``PropaneAbsorption_PR`` in the same package is an example at 20 bar with the Peng-Robinson package.
