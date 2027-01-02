.. _exchangers:

Exchangers
==========

.. list-table::
   :header-rows: 1
   :widths: 28 28 44

   * - Unit operation
     - Model
     - Use
   * - `Heater`_
     - ``Heater``
     - Heats one stream
   * - `Cooler`_
     - ``Cooler``
     - Cools one stream
   * - `Heat Exchanger`_
     - ``HeatExchanger``
     - Transfers heat from a hot to a cold stream

All of them are in ``OMChemSim.UnitOperations``.

Heater
------

A **Heater** heats a material stream. It can also evaporate part or all of it.

It has two material streams, feed ``In`` and outlet ``Out``, and one energy stream ``En`` with the heat added. The energy stream
only shows the heat, and can be left out.

Enter the pressure drop ``Pdel`` in Pa and the efficiency ``Eff`` in the tab ``Heater Specifications``. The efficiency is the fraction of the
heat that reaches the stream. Then select in
``Spec`` (group ``Outlet Specification``) which value is given at the outlet, and enter it:

.. list-table::
   :header-rows: 1
   :widths: 25 60 15

   * - ``Spec``
     - Value to enter
     - Unit
   * - ``OutletTemperature``
     - Outlet temperature ``Tout_spec``
     - K
   * - ``TemperatureChange``
     - Temperature increase ``Tdel_spec``
     - K
   * - ``HeatDuty``
     - Heat added ``Q_spec``
     - W
   * - ``VapourFraction``
     - Vapour mole fraction ``xvapout_spec``, from 0 to 1
     - –
   * - ``Equation``
     - None (default): ``Tout``, ``Tdel``, ``Q`` or ``xvapout`` is given in the equation section
     - –

Do not give an equation as well when a value is chosen in ``Spec``.

A vapour fraction of 0 is the bubble point, and 1 the dew point. The heater calculates both itself, by default with Raoult's law.
If the streams use another property package, redeclare ``State`` with the same one, for example NRTL:

.. code-block:: modelica

   model StateNRTL
     extends OMChemSim.Files.Models.MixtureState;
     extends OMChemSim.Files.ThermodynamicPackages.NRTL;
   end StateNRTL;
   OMChemSim.UnitOperations.Heater B1(Nc = Nc, C = C,
     Pdel = 101325, Eff = 1,
     Spec = OMChemSim.Types.ThermalSpec.VapourFraction,
     xvapout_spec = 0.4,
     redeclare model State = StateNRTL);

.. warning::

   For the bubble or dew point, use ``VapourFraction`` and not an equation such as ``B1.xvapout = 0``: every liquid below its
   boiling point has a vapour fraction of 0, so the temperature found can be wrong.

Simulating a Heater
~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** methanol, ethanol, water
- **Property package:** Raoult's law
- **Feed:** 100 mol/s of liquid at 320 K and 202650 Pa, mole fractions 0.33, 0.33, 0.34
- **Heater:** pressure drop of 101325 Pa, efficiency 1, and 40 mol% vapour at the outlet

1. Create a package named ``Heater``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``HeaterFromDialog`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Methanol meth;
      parameter data.Ethanol eth;
      parameter data.Water wat;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {meth, eth, wat};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``Heater`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Drag and drop ``EnergyStream`` from ``OMChemSim.Streams`` and
   name it ``E1``. Connect them as shown:

   .. image:: ../images/heater-connected.png
      :alt: Heater connected to its streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 202650,
   ``T_feed`` = 320, ``F_feed`` = 100 and ``z_feed`` = {0.33, 0.33, 0.34}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Heater Specifications``, enter ``Pdel`` = 101325 and ``Eff`` = 1. Select ``VapourFraction`` in ``Spec`` and enter
   ``xvapout_spec`` = 0.4:

   .. image:: ../images/heater-par.png
      :alt: Tab Heater Specifications in the parameter dialog of the heater
      :width: 600px

7. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 202650, T_feed = 320,
        F_feed = 100, z_feed = {0.33, 0.33, 0.34});
      MS S2(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      OMChemSim.UnitOperations.Heater B1(Nc = Nc, C = C,
        Pdel = 101325, Eff = 1,
        Spec = OMChemSim.Types.ThermalSpec.VapourFraction,
        xvapout_spec = 0.4);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);
        connect(E1.Out, B1.En);

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 44 24 32

      * - Result
        - Variable
        - Value
      * - Outlet pressure
        - ``S2.P``
        - 101325 Pa
      * - Outlet temperature
        - ``S2.T``
        - 353.61 K
      * - Heat added
        - ``B1.Q``
        - 1866734 W

This example is ``OMChemSim.Examples.Heater.HeaterFromDialog`` in the library.

**With equations instead of the dialog:** leave ``IsFeed`` unticked and ``Spec`` at ``Equation``, and write the values in the
equation section. The example ``OMChemSim.Examples.Heater.HeaterSimulation`` does this for the same feed and 2 MW of
heat:

.. code-block:: modelica

   equation
     S1.P = 202650;
     S1.T = 320;
     S1.x_pc[1, :] = {0.33, 0.33, 0.34};
     S1.F_p[1] = 100;
     B1.Q = 2000000;

The outlet is then at 353.88 K with a vapour fraction of 0.434.

Cooler
------

A **Cooler** cools a material stream. It can also condense part or all of it.

It has two material streams, feed ``In`` and outlet ``Out``, and one energy stream ``En`` with the heat removed. The energy stream
only shows the heat, and can be left out.

Enter the pressure drop ``Pdel`` in Pa and the efficiency ``Eff`` in the tab ``Cooler Specifications``. With an efficiency below 1,
the stream gives off less heat than ``Q``. Then select in
``Spec`` (group ``Outlet Specification``) which value is given at the outlet, and enter it:

.. list-table::
   :header-rows: 1
   :widths: 25 60 15

   * - ``Spec``
     - Value to enter
     - Unit
   * - ``OutletTemperature``
     - Outlet temperature ``Tout_spec``
     - K
   * - ``TemperatureChange``
     - Temperature drop ``Tdel_spec``
     - K
   * - ``HeatDuty``
     - Heat removed ``Q_spec``
     - W
   * - ``VapourFraction``
     - Vapour mole fraction ``xvapout_spec``, from 0 to 1
     - –
   * - ``Equation``
     - None (default): ``Tout``, ``Tdel``, ``Q`` or ``xvapout`` is given in the equation section
     - –

Do not give an equation as well when a value is chosen in ``Spec``.

``VapourFraction`` works as in the `Heater`_: with another property package than Raoult's law, redeclare ``State``.

Simulating a Cooler
~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** methanol, ethanol, water
- **Property package:** Raoult's law
- **Feed:** 100 mol/s of vapour at 400 K and 101325 Pa, mole fractions 0.33, 0.33, 0.34
- **Cooler:** no pressure drop, efficiency 1, and saturated liquid (bubble point) at the outlet

1. Create a package named ``Cooler``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``CoolerFromDialog`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Methanol meth;
      parameter data.Ethanol eth;
      parameter data.Water wat;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {meth, eth, wat};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``Cooler`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Drag and drop ``EnergyStream`` from ``OMChemSim.Streams`` and
   name it ``E1``. Connect them as shown:

   .. image:: ../images/cooler-connected.png
      :alt: Cooler connected to its streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 400, ``F_feed`` = 100 and ``z_feed`` = {0.33, 0.33, 0.34}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Cooler Specifications``, enter ``Pdel`` = 0 and ``Eff`` = 1. Select ``VapourFraction`` in ``Spec`` and enter
   ``xvapout_spec`` = 0:

   .. image:: ../images/cooler-par.png
      :alt: Tab Cooler Specifications in the parameter dialog of the cooler
      :width: 600px

7. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 101325, T_feed = 400,
        F_feed = 100, z_feed = {0.33, 0.33, 0.34});
      MS S2(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      OMChemSim.UnitOperations.Cooler B1(Nc = Nc, C = C,
        Pdel = 0, Eff = 1,
        Spec = OMChemSim.Types.ThermalSpec.VapourFraction,
        xvapout_spec = 0);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);
        connect(B1.En, E1.In);

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 44 24 32

      * - Result
        - Variable
        - Value
      * - Outlet pressure
        - ``S2.P``
        - 101325 Pa
      * - Outlet temperature
        - ``S2.T``
        - 350.76 K
      * - Heat removed
        - ``B1.Q``
        - 4107589 W

This example is ``OMChemSim.Examples.Cooler.CoolerFromDialog`` in the library.

**With equations instead of the dialog:** leave ``IsFeed`` unticked and ``Spec`` at ``Equation``, and write the values in the
equation section. The example ``OMChemSim.Examples.Cooler.CoolerSimulation`` does this for a feed at 353 K and
200 kW of heat:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 353;
     S1.x_pc[1, :] = {0.33, 0.33, 0.34};
     S1.F_p[1] = 100;
     B1.Q = 200000;

The feed is then partly vapour (0.319), and the outlet is at 352.61 K with a vapour fraction of 0.267.

Heat Exchanger
--------------

A **Heat Exchanger** transfers heat from a hot to a cold material stream. The two streams do not mix. Both must use the same
components ``C``; components that a stream does not contain get a mole fraction of 0.

It has four material streams:

- ``In_Hot`` and ``Out_Hot``: inlet and outlet of the hot stream
- ``In_Cold`` and ``Out_Cold``: inlet and outlet of the cold stream

Double click on the heat exchanger to enter these values in the tab ``Heat Exchanger Specifications``:

.. list-table::
   :header-rows: 1
   :widths: 22 53 25

   * - Parameter
     - Description
     - Default
   * - ``Pdelh``, ``Pdelc``
     - Pressure drop of the hot and the cold stream, Pa
     - 0
   * - ``Qloss``
     - Heat that the hot stream loses to the surroundings, **kW**
     - 0
   * - ``FlowDirection``
     - ``CounterCurrent`` or ``CoCurrent``
     - ``CounterCurrent``
   * - ``CalcMode``
     - ``TwoValues`` or ``Design``, see below
     - ``TwoValues``

``CalcMode`` says what is known about the exchanger:

- ``TwoValues``: two values are given in the equation section, and the others are calculated.
- ``Design``: the shell and tube geometry is given, and the heat transfer coefficient, the area and the outlet temperatures are
  calculated from it. No value is given in the equation section.

With ``TwoValues``, give ``U`` and ``A``, or one of these two and one of the other variables:

.. list-table::
   :header-rows: 1
   :widths: 20 58 22

   * - Variable
     - Description
     - Unit
   * - ``U``
     - Overall heat transfer coefficient
     - W/(m²·K)
   * - ``A``
     - Heat transfer area
     - m²
   * - ``Qact``
     - Heat taken up by the cold stream
     - W
   * - ``Thout``
     - Outlet temperature of the hot stream
     - K
   * - ``Tcout``
     - Outlet temperature of the cold stream
     - K
   * - ``Eff``
     - Heat transferred in % of the largest possible heat
     - %

The largest possible heat ``Qmax`` is the smaller of two values: the heat that the hot stream gives off if it leaves at the inlet
temperature of the cold stream, and the heat that the cold stream takes up if it leaves at the inlet temperature of the hot stream.
Condensing and boiling are included. The heat exchanger calculates ``Qmax`` and ``Eff`` by default with Raoult's law. If the streams
use another property package, redeclare ``State`` with the same one, for example Soave-Redlich-Kwong:

.. code-block:: modelica

   model StateSRK
     extends OMChemSim.Files.Models.MixtureState;
     extends OMChemSim.Files.ThermodynamicPackages.SoaveRedlichKwong;
   end StateSRK;
   OMChemSim.UnitOperations.HeatExchanger B1(Nc = Nc, C = C,
     redeclare model State = StateSRK);

Without it, ``Eff`` is wrong, and so is the heat if ``Eff`` is given. The other results do not depend on ``State``.

The simulation stops with a message if the temperatures of the two streams would cross, or if the stream at ``In_Hot`` is colder
than the one at ``In_Cold``.

.. note::

   In earlier versions, ``CalcMode`` is the text option ``Cmode``, with ``"Design"`` or one of six other texts such as
   ``"Outlet Temperature UA"``, which all mean ``TwoValues``. It still works in 2.x versions, but it is deprecated and will be
   removed in version 3.0.

Simulating a Heat Exchanger
~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** styrene, toluene
- **Property package:** Raoult's law
- **Heat exchanger:** counter-current, no pressure drops, overall heat transfer coefficient of 300 W/(m²·K), 2.7 MW of heat
- **Feeds:** the fractions are in the order of the components

.. list-table::
   :header-rows: 1
   :widths: 24 18 18 18 22

   * - Stream
     - ``P_feed`` (Pa)
     - ``T_feed`` (K)
     - ``F_feed`` (mol/s)
     - ``z_feed``
   * - ``S1`` (hot)
     - 344737
     - 422.04
     - 181.468
     - {1, 0}
   * - ``S2`` (cold)
     - 620527
     - 310.93
     - 170.931
     - {0, 1}

1. Create a package named ``HeatExchanger``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``HXSimulation`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Styrene sty;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {sty, tol};

3. Open the diagram view. Drag and drop ``MS`` four times, and name the instances ``S1`` (hot inlet), ``S2`` (cold inlet), ``S3``
   (hot outlet) and ``S4`` (cold outlet). Drag and drop ``HeatExchanger`` from ``OMChemSim.UnitOperations`` and name it ``B1``.
   The hot stream flows from left to right, and the cold stream from top to bottom. Connect them as shown:

   .. image:: ../images/hx-connected.png
      :alt: Heat exchanger connected to its four streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for the other streams.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

5. Open the tab ``Feed`` of ``S1`` and of ``S2``, tick ``IsFeed`` and enter the values of the table above (see :ref:`streams`).

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Heat Exchanger Specifications``, leave the default values:

   .. image:: ../images/hx-par.png
      :alt: Tab Heat Exchanger Specifications in the parameter dialog of the heat exchanger
      :width: 600px

7. In the text view, add the two known values to the equation section:

   .. code-block:: modelica

      B1.U = 300;
      B1.Qact = 2700000;

   Apart from the annotations and a package name in front of ``MS``, the model should now contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        P_feed = 344737, T_feed = 422.04,
        F_feed = 181.468, z_feed = {1, 0});
      MS S2(Nc = Nc, C = C, IsFeed = true,
        P_feed = 620527, T_feed = 310.93,
        F_feed = 170.931, z_feed = {0, 1});
      MS S3(Nc = Nc, C = C);
      MS S4(Nc = Nc, C = C);
      OMChemSim.UnitOperations.HeatExchanger B1(Nc = Nc, C = C,
        CalcMode = OMChemSim.Types.ExchangerCalc.TwoValues);
      equation
        connect(S1.Out, B1.In_Hot);
        connect(B1.Out_Hot, S3.In);
        connect(S2.Out, B1.In_Cold);
        connect(B1.Out_Cold, S4.In);
        B1.U = 300;
        B1.Qact = 2700000;

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 44 24 32

      * - Result
        - Variable
        - Value
      * - Outlet temperature, hot stream
        - ``S3.T``
        - 353.48 K
      * - Outlet temperature, cold stream
        - ``S4.T``
        - 397.45 K
      * - Heat transfer area
        - ``B1.A``
        - 274.8 m²
      * - Logarithmic mean temperature difference
        - ``B1.LMTD``
        - 32.75 K
      * - Efficiency
        - ``B1.Eff``
        - 75.5 %

The library contains this case as ``OMChemSim.Examples.HeatExchanger.HXSimulation``, with the feed conditions as equations.

Shell and Tube Heat Exchanger
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

With ``CalcMode`` = ``Design``, the exchanger is a shell and tube exchanger with the geometry in the tab
``Shell and Tube Exchanger Properties``. In the other mode this tab has no effect on the outlet streams:

.. image:: ../images/hx-shell-tube-par.png
   :alt: Tab Shell and Tube Exchanger Properties in the parameter dialog of the heat exchanger
   :width: 600px

|

The example ``OMChemSim.Examples.HeatExchanger.ShellnTubeHXSimulation`` cools a mixture of n-nonane and n-decane with water, in an
exchanger with the values of the picture:

.. list-table::
   :header-rows: 1
   :widths: 24 18 18 18 22

   * - Stream
     - ``P_feed`` (Pa)
     - ``T_feed`` (K)
     - ``F_feed`` (mol/s)
     - ``z_feed``
   * - ``S1`` (hot)
     - 1116949
     - 377.04
     - 212.944
     - {0, 0, 0.1, 0.9}
   * - ``S2`` (cold)
     - 606738
     - 304.26
     - 3077.384
     - {1, 0, 0, 0}

The fractions are in the order water, n-octane, n-nonane, n-decane. Create the model as in the example above, with these changes:

.. code-block:: modelica

   import data = OMChemSim.Files.ChemsepDatabase;
   parameter data.Water wat;
   parameter data.Noctane oct;
   parameter data.Nnonane non;
   parameter data.Ndecane dec;
   parameter Integer Nc = 4;
   parameter data.GeneralProperties C[Nc] = {wat, oct, non, dec};
   MS S1(Nc = Nc, C = C, IsFeed = true,
     P_feed = 1116949, T_feed = 377.04,
     F_feed = 212.944, z_feed = {0, 0, 0.1, 0.9});
   MS S2(Nc = Nc, C = C, IsFeed = true,
     P_feed = 606738, T_feed = 304.26,
     F_feed = 3077.384, z_feed = {1, 0, 0, 0});
   MS S3(Nc = Nc, C = C);
   MS S4(Nc = Nc, C = C);
   OMChemSim.UnitOperations.HeatExchanger B1(Nc = Nc, C = C,
     CalcMode = OMChemSim.Types.ExchangerCalc.Design);
   equation
     connect(S1.Out, B1.In_Hot);
     connect(B1.Out_Hot, S3.In);
     connect(S2.Out, B1.In_Cold);
     connect(B1.Out_Cold, S4.In);

The results should be:

.. list-table::
   :header-rows: 1
   :widths: 44 24 32

   * - Result
     - Variable
     - Value
   * - Outlet temperature, hot stream
     - ``S3.T``
     - 333.0 K
   * - Outlet temperature, cold stream
     - ``S4.T``
     - 318.3 K
   * - Heat transferred
     - ``B1.Qact``
     - 3.24 MW
   * - Overall heat transfer coefficient
     - ``B1.Uf``
     - 425.9 W/(m²·K)
   * - Heat transfer area
     - ``B1.Af``
     - 193.3 m²
   * - Correction factor for the passes
     - ``B1.F``
     - 0.937
   * - Calculated pressure drop, tubes
     - ``B1.Pdelt``
     - 26.5 kPa
   * - Calculated pressure drop, shell
     - ``B1.Pdels``
     - 26.6 kPa

In this mode, read the coefficient and the area from ``Uf`` and ``Af``; ``U`` and ``A`` are 0.

Keep in mind:

- The calculated pressure drops are results only. The outlet pressures follow from ``Pdelh`` and ``Pdelc``, so enter the
  calculated values there if they matter.
- The heat transfer correlations hold for liquids and gases without a phase change. If a stream boils or condenses, a warning
  appears and the results are rough estimates.
- A warning also appears if the correction factor ``F`` is below 0.75. Use more shells in series (``Shells``) or one tube pass
  (``n`` = 1) then.
