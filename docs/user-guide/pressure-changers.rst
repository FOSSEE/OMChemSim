.. _pressure-changers:

Pressure Changers
=================

.. list-table::
   :header-rows: 1
   :widths: 28 32 40

   * - Unit operation
     - Model
     - Use
   * - `Valve`_
     - ``Valve``
     - Reduces the pressure of any stream, without power
   * - `Orifice Plate`_
     - ``OrificePlate``
     - Measures the flow with a pressure difference
   * - `Centrifugal Pump`_
     - ``CentrifugalPump``
     - Raises the pressure of a liquid
   * - `Compressor`_
     - ``AdiabaticCompressor``
     - Raises the pressure of a gas
   * - `Expander`_
     - ``AdiabaticExpander``
     - Generates power by expanding a gas

All of them are in ``OMChemSim.UnitOperations``. For the valve, pump, compressor and expander, a
single value at the outlet is given, and the model calculates the others. The pressure drop of the orifice plate follows from the
flow. The energy stream of the pump, compressor and expander only shows the power, and can be left out.

Valve
-----

A **Valve** reduces the pressure of a material stream. The enthalpy does not change, so part of a hot liquid can evaporate and
the stream cools down.

It has two material streams: feed ``In`` and outlet ``Out``.

Select in ``Spec`` (tab ``Valve Specifications``, group ``Outlet Specification``) which value is given, and enter it:

.. list-table::
   :header-rows: 1
   :widths: 25 55 20

   * - ``Spec``
     - Value to enter
     - Unit
   * - ``OutletPressure``
     - Outlet pressure ``Pout_spec``
     - Pa
   * - ``PressureDrop``
     - Pressure drop ``Pdel_spec``
     - Pa
   * - ``Equation``
     - None (default): ``Pout`` or ``Pdel`` is given in the equation section
     - –

Do not give an equation as well when a value is chosen in ``Spec``.

Simulating a Valve
~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** methanol, ethanol, water
- **Property package:** Raoult's law
- **Feed:** 100 mol/s of liquid at 365 K and 202650 Pa, mole fractions 0.33, 0.33, 0.34
- **Specification:** outlet pressure of 101325 Pa

1. Create a package named ``Valve``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``ValveFromDialog`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Methanol meth;
      parameter data.Ethanol eth;
      parameter data.Water wat;
      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {meth, eth, wat};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``Valve`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Connect them as shown:

   .. image:: ../images/valve-connected.png
      :alt: Valve connected to its streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given, as in this picture. Check in the text view that ``C = C``
   is there, and add it there if it is missing.

   .. image:: ../images/ms-general-par.png
      :alt: Tab General in the parameter dialog of a material stream
      :width: 600px

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 202650,
   ``T_feed`` = 365, ``F_feed`` = 100 and ``z_feed`` = {0.33, 0.33, 0.34}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Valve Specifications``, select ``OutletPressure`` in ``Spec`` and enter ``Pout_spec`` = 101325:

   .. image:: ../images/valve-par.png
      :alt: Tab Valve Specifications in the parameter dialog of the valve
      :width: 600px

7. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should
   contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        T_feed = 365, P_feed = 202650,
        F_feed = 100, z_feed = {0.33, 0.33, 0.34});
      MS S2(Nc = Nc, C = C);
      OMChemSim.UnitOperations.Valve B1(Nc = Nc, C = C,
        Spec = OMChemSim.Types.ValveSpec.OutletPressure,
        Pout_spec = 101325);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 20 30

      * - Result
        - Variable
        - Value
      * - Outlet pressure
        - ``S2.P``
        - 101325 Pa
      * - Outlet temperature
        - ``S2.T``
        - 351.06 K
      * - Outlet vapour fraction
        - ``S2.xvap``
        - 0.045

This example is ``OMChemSim.Examples.Valve.ValveFromDialog`` in the library.

**With equations instead of the dialog:** leave ``IsFeed`` unticked and ``Spec`` at ``Equation``, and write the values in the
equation section. The example ``OMChemSim.Examples.Valve.ValveSimulation`` does this for a feed at 372 K,
which is already partly vapour:

.. code-block:: modelica

   equation
     S1.P = 202650;
     S1.T = 372;
     S1.x_pc[1, :] = {0.33, 0.33, 0.34};
     S1.F_p[1] = 100;
     B1.Pdel = 101325;

The outlet is then at 352.95 K with a vapour fraction of 0.312.

Another example, ``OMChemSim.Examples.Valve.LPGLetdown``, reduces the pressure of liquefied petroleum gas with the
Soave-Redlich-Kwong package.

Orifice Plate
-------------

An **Orifice Plate** is a plate with a round hole in a pipe. It is used to measure the flow: the pressure difference between two taps,
one on each side of the plate, depends on the flow. The model calculates this pressure difference from the flow, or the flow from a
measured pressure difference:

.. math::

   \Delta P_\mathrm{tap} = \frac{1 - \beta^4}{2 \rho} \left( \frac{4 \, F_m}{\pi \, d^2 \, C_d} \right)^2
   \qquad \beta = \frac{d}{D}

with the mass flow :math:`F_m`, the density :math:`\rho` at the inlet, and the diameters :math:`d` of the orifice and :math:`D` of the
pipe. The discharge coefficient :math:`C_d` comes from the Reader-Harris/Gallagher equation of ISO 5167-2.

Behind the plate, a part of the pressure is recovered. The pressure drop of the stream, ``Pdel``, is therefore smaller than the
pressure difference between the taps, ``Pdel_tap``. The enthalpy does not change.

It has two material streams: feed ``In`` and outlet ``Out``.

Enter in the tab ``Orifice Specifications``:

.. list-table::
   :header-rows: 1
   :widths: 25 75

   * - Parameter
     - Description
   * - ``Dpipe``
     - Inside diameter of the pipe, m
   * - ``Dori``
     - Diameter of the orifice, m
   * - ``Taps``
     - Position of the pressure taps: ``Corner`` (at the plate), ``Flange`` (25.4 mm before and behind it, default) or ``Radius`` (one
       pipe diameter before and half a diameter behind it)
   * - ``CorrFactor``
     - Correction factor of the discharge coefficient, for example from a calibration (default 1)
   * - ``Zvap``
     - Compressibility factor of a vapour at the inlet (default 1, ideal gas). A liquid does not need it

.. note::

   - The equation is valid for an orifice of at least 12.5 mm, a pipe of 50 to 1000 mm, a diameter ratio of 0.1 to 0.75 and a Reynolds
     number of at least 5000. Outside this range, a warning appears.
   - The expansion of a vapour is not calculated. A warning appears if the pressure difference is more than 5 % of the inlet pressure.

Simulating an Orifice Plate
~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Component:** water
- **Property package:** Raoult's law
- **Feed:** 2500 mol/s (45 kg/s) at 298.15 K and 500000 Pa
- **Orifice plate:** orifice of 0.1 m in a pipe of 0.2 m, corner taps

1. Create a package named ``Orifice``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``OrificeFromDialog`` in this package, and select the component in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Water wat;
      parameter Integer Nc = 1;
      parameter data.GeneralProperties C[Nc] = {wat};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``OrificePlate`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Connect them as shown:

   .. image:: ../images/orifice-connected.png
      :alt: Orifice plate connected to its streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C`` is there, and add it
   there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 500000,
   ``T_feed`` = 298.15, ``F_feed`` = 2500 and ``z_feed`` = {1}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Orifice Specifications``, enter ``Dpipe`` = 0.2 and ``Dori`` = 0.1, and select ``Corner`` in ``Taps``:

   .. image:: ../images/orifice-par.png
      :alt: Tab Orifice Specifications in the parameter dialog of the orifice plate
      :width: 600px

7. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should
   contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        T_feed = 298.15, P_feed = 500000,
        F_feed = 2500, z_feed = {1});
      MS S2(Nc = Nc, C = C);
      OMChemSim.UnitOperations.OrificePlate B1(Nc = Nc, C = C,
        Dpipe = 0.2, Dori = 0.1,
        Taps = OMChemSim.Types.OrificeTaps.Corner);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 20 30

      * - Result
        - Variable
        - Value
      * - Pressure difference between the taps
        - ``B1.Pdel_tap``
        - 42285 Pa
      * - Pressure drop of the stream
        - ``B1.Pdel``
        - 30980 Pa
      * - Discharge coefficient
        - ``B1.Cd``
        - 0.6049
      * - Outlet pressure
        - ``S2.P``
        - 469020 Pa

This example is ``OMChemSim.Examples.OrificePlate.OrificeFromDialog`` in the library.

Flow from a measured pressure difference
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Leave ``IsFeed`` of the feed unticked and do not give its flow. Give the measured pressure difference instead. The example
``OMChemSim.Examples.OrificePlate.FlowFromPressureDifference`` does this for the same orifice with flange taps:

.. code-block:: modelica

   equation
     S1.P = 500000;
     S1.T = 298.15;
     S1.x_pc[1, :] = {1};
     B1.Pdel_tap = 40000;

The flow ``S1.F_p[1]`` is then 2429.1 mol/s (43.76 kg/s).

Another example, ``OMChemSim.Examples.OrificePlate.NaturalGas``, calculates the pressure difference of natural gas at 20 bar with the
Peng-Robinson package.

Centrifugal Pump
----------------

A **Centrifugal Pump** raises the pressure of a liquid. The power is the hydraulic power divided by the efficiency:

.. math::

   Q = \frac{F \, \Delta P}{\rho \, \mathrm{Eff}}

with the molar flow :math:`F`, the pressure increase :math:`\Delta P` and the molar density :math:`\rho` of the liquid at the
inlet. All of the power goes into the liquid, so its temperature rises slightly.

It has two material streams, feed ``In`` and outlet ``Out``, and one energy stream ``En`` with the power required.

Enter the efficiency ``Eff`` (between 0 and 1) in the tab ``Pump Specifications``. Then select in ``Spec`` (group
``Outlet Specification``) which value is given, and enter it:

.. list-table::
   :header-rows: 1
   :widths: 25 55 20

   * - ``Spec``
     - Value to enter
     - Unit
   * - ``OutletPressure``
     - Outlet pressure ``Pout_spec``
     - Pa
   * - ``PressureChange``
     - Pressure increase ``Pdel_spec``
     - Pa
   * - ``Power``
     - Power required ``Q_spec``
     - W
   * - ``Equation``
     - None (default): ``Pout``, ``Pdel`` or ``Q`` is given in the equation section
     - –

Do not give an equation as well when a value is chosen in ``Spec``.

Simulating a Centrifugal Pump
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s of liquid at 300 K and 101325 Pa, mole fractions 0.5, 0.5
- **Specification:** outlet pressure of 1000000 Pa (10 bar) and an efficiency of 75 %

1. Create a package named ``Pump``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. Create another model named ``PumpFromDialog`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene ben;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {ben, tol};

3. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``CentrifugalPump`` from ``OMChemSim.UnitOperations`` and name it ``B1``. Drag and drop ``EnergyStream`` from
   ``OMChemSim.Streams`` and name it ``E1``. Connect them as shown:

   .. image:: ../images/pump-connected.png
      :alt: Centrifugal pump connected to its streams

4. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C`` is there, and add it
   there if it is missing.

5. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 101325,
   ``T_feed`` = 300, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

6. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Pump Specifications``, enter ``Eff`` = 0.75, select ``OutletPressure`` in ``Spec`` and enter ``Pout_spec`` = 1000000:

   .. image:: ../images/pump-par.png
      :alt: Tab Pump Specifications in the parameter dialog of the pump
      :width: 600px

7. Check the text view. Apart from the annotations and a package name in front of ``MS``, it should
   contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        T_feed = 300, P_feed = 101325,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      OMChemSim.UnitOperations.CentrifugalPump B1(Nc = Nc, C = C, Eff = 0.75,
        Spec = OMChemSim.Types.PressureChangerSpec.OutletPressure,
        Pout_spec = 1000000);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);
        connect(E1.Out, B1.En);

8. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 20 30

      * - Result
        - Variable
        - Value
      * - Outlet temperature
        - ``S2.T``
        - 300.79 K
      * - Power required
        - ``B1.Q``
        - 11771 W
      * - Net positive suction head available
        - ``B1.NPSH``
        - 10.88 m

This example is ``OMChemSim.Examples.Pump.PumpFromDialog`` in the library.

**With equations instead of the dialog:** leave ``IsFeed`` unticked and ``Spec`` at ``Equation``, and write the values in the
equation section. The example ``OMChemSim.Examples.Pump.PumpSimulation`` does this for a pressure
increase of 101325 Pa:

.. code-block:: modelica

   equation
     S1.P = 101325;
     S1.T = 300;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;
     B1.Pdel = 101325;

The power is then 1327 W, and the outlet is at 202650 Pa and 300.09 K.

Net Positive Suction Head
~~~~~~~~~~~~~~~~~~~~~~~~~

The pump also calculates the net positive suction head available, ``NPSH``, in m of liquid. It needs the bubble point of the
liquid, which comes from the property package of the model ``State``, by default Raoult's law. If the streams use another
package, redeclare ``State`` with the same one, for example Peng-Robinson:

.. code-block:: modelica

   model StatePR
     extends OMChemSim.Files.Models.MixtureState;
     extends OMChemSim.Files.ThermodynamicPackages.PengRobinson;
   end StatePR;
   OMChemSim.UnitOperations.CentrifugalPump B1(
     Nc = Nc, C = C, Eff = 0.75,
     redeclare model State = StatePR);

Only ``NPSH`` depends on it, not the outlet stream or the power.

Compressor
----------

An **Adiabatic Compressor** raises the pressure of a gas. The model first calculates an ideal compression at constant entropy,
and divides its enthalpy change by the efficiency:

.. math::

   H_\mathrm{out} = H_\mathrm{in} + \frac{H_\mathrm{ideal} - H_\mathrm{in}}{\mathrm{Eff}}

It has two material streams, feed ``In`` and outlet ``Out``, and one energy stream ``En`` with the power required.

Enter the efficiency ``Eff`` (between 0 and 1) in the tab ``Compressor Specifications``. Then select in ``Spec`` (group
``Outlet Specification``) which value is given, and enter it:

.. list-table::
   :header-rows: 1
   :widths: 25 55 20

   * - ``Spec``
     - Value to enter
     - Unit
   * - ``OutletPressure``
     - Outlet pressure ``Pout_spec``
     - Pa
   * - ``PressureChange``
     - Pressure increase ``Pdel_spec``
     - Pa
   * - ``Power``
     - Power required ``Q_spec``
     - W
   * - ``Equation``
     - None (default): ``Pout``, ``Pdel`` or ``Q`` is given in the equation section
     - –

Do not give an equation as well when a value is chosen in ``Spec``. With ``Power`` the fluid must be a gas: the power
needed for a liquid hardly depends on the pressure.

Simulating an Adiabatic Compressor
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s of vapour at 410 K and 131325 Pa, mole fractions 0.5, 0.5
- **Specification:** power of 200000 W (200 kW) and an efficiency of 75 %

1. Create a package named ``Compressor``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. The compressor calculates the outlet state itself, so it needs the property package too. Create a model named ``AdiabComp`` in
   the same package:

   .. code-block:: modelica

      model AdiabComp
        extends OMChemSim.UnitOperations.AdiabaticCompressor;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end AdiabComp;

3. Create another model named ``CompressorFromDialog`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene ben;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {ben, tol};

4. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``AdiabComp`` and name it ``B1``. Drag and drop ``EnergyStream`` from
   ``OMChemSim.Streams`` and name it ``E1``. Connect them as shown:

   .. image:: ../images/comp-connected.png
      :alt: Adiabatic compressor connected to its streams

5. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C`` is there, and add it
   there if it is missing.

6. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 131325,
   ``T_feed`` = 410, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

7. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Compressor Specifications``, enter ``Eff`` = 0.75, select ``Power`` in ``Spec`` and enter ``Q_spec`` = 200000:

   .. image:: ../images/comp-par.png
      :alt: Tab Compressor Specifications in the parameter dialog of the compressor
      :width: 600px

8. Check the text view. Apart from the annotations and a package name in front of ``MS`` and ``AdiabComp``, it should
   contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        T_feed = 410, P_feed = 131325,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      AdiabComp B1(Nc = Nc, C = C, Eff = 0.75,
        Spec = OMChemSim.Types.PressureChangerSpec.Power,
        Q_spec = 200000);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);
        connect(E1.Out, B1.En);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 20 30

      * - Result
        - Variable
        - Value
      * - Outlet pressure
        - ``S2.P``
        - 202685 Pa
      * - Outlet temperature
        - ``S2.T``
        - 425.17 K
      * - Power required
        - ``B1.Q``
        - 200000 W

This example is ``OMChemSim.Examples.Compressor.CompressorFromDialog`` in the library.

**With equations instead of the dialog:** leave ``IsFeed`` unticked and ``Spec`` at ``Equation``, and write the values in the
equation section. The example ``OMChemSim.Examples.Compressor.CompressorSimulation`` does this for a feed at
202650 Pa and a pressure increase of 10000 Pa:

.. code-block:: modelica

   equation
     S1.P = 202650;
     S1.T = 410;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;
     B1.Pdel = 10000;

The power is then 21927 W, and the outlet is at 212650 Pa and 411.69 K.

Another example, ``OMChemSim.Examples.Compressor.NaturalGasCompression``, compresses natural gas from 10 to 30 bar with the
Peng-Robinson / Lee-Kesler package.

Expander
--------

An **Adiabatic Expander** generates power by reducing the pressure of a gas. The model first calculates an ideal expansion at
constant entropy, and multiplies its enthalpy change by the efficiency:

.. math::

   H_\mathrm{out} = H_\mathrm{in} + (H_\mathrm{ideal} - H_\mathrm{in}) \, \mathrm{Eff}

It has two material streams, feed ``In`` and outlet ``Out``, and one energy stream ``En`` with the power. The power ``Q`` is
**negative**, because it leaves the expander.

Enter the efficiency ``Eff`` (between 0 and 1) in the tab ``Expander Specifications``. Then select in ``Spec`` (group
``Outlet Specification``) which value is given, and enter it:

.. list-table::
   :header-rows: 1
   :widths: 25 55 20

   * - ``Spec``
     - Value to enter
     - Unit
   * - ``OutletPressure``
     - Outlet pressure ``Pout_spec``
     - Pa
   * - ``PressureChange``
     - Pressure drop ``Pdel_spec``
     - Pa
   * - ``Power``
     - Power generated ``Q_spec``, as a positive number
     - W
   * - ``Equation``
     - None (default): ``Pout``, ``Pdel`` or ``Q`` is given in the equation section
     - –

Do not give an equation as well when a value is chosen in ``Spec``. With ``Power`` the fluid must be a gas: the power
generated by a liquid hardly depends on the outlet pressure.

Simulating an Adiabatic Expander
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Problem statement:

- **Components:** benzene, toluene
- **Property package:** Raoult's law
- **Feed:** 100 mol/s of vapour at 400 K and 131325 Pa, mole fractions 0.5, 0.5
- **Specification:** outlet pressure of 101325 Pa and an efficiency of 75 %

1. Create a package named ``Expander``. In it, create a model named ``MS`` that combines the material stream with the property
   package:

   .. code-block:: modelica

      model MS
        extends OMChemSim.Streams.MaterialStream;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end MS;

2. The expander calculates the outlet state itself, so it needs the property package too. Create a model named ``AdiabExp`` in
   the same package:

   .. code-block:: modelica

      model AdiabExp
        extends OMChemSim.UnitOperations.AdiabaticExpander;
        extends OMChemSim.Files.ThermodynamicPackages.RaoultsLaw;
      end AdiabExp;

3. Create another model named ``ExpanderFromDialog`` in this package, and select the components in the text view:

   .. code-block:: modelica

      import data = OMChemSim.Files.ChemsepDatabase;
      parameter data.Benzene ben;
      parameter data.Toluene tol;
      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {ben, tol};

4. Open the diagram view. Drag and drop ``MS`` twice, and name the instances ``S1`` (feed) and ``S2`` (outlet). Drag and drop
   ``AdiabExp`` and name it ``B1``. Drag and drop ``EnergyStream`` from
   ``OMChemSim.Streams`` and name it ``E1``. Connect them as shown:

   .. image:: ../images/exp-connected.png
      :alt: Adiabatic expander connected to its streams

5. Double click on ``S1``. In the tab ``General``, enter ``Nc`` for ``Nc`` and ``C`` for ``C``. Do the same for ``S2``.

   OMEdit can show the field of ``C`` empty although it is given. Check in the text view that ``C = C`` is there, and add it
   there if it is missing.

6. Open the tab ``Feed`` of ``S1``, tick ``IsFeed`` and enter the feed conditions (see :ref:`streams`): ``P_feed`` = 131325,
   ``T_feed`` = 400, ``F_feed`` = 100 and ``z_feed`` = {0.5, 0.5}.

7. Double click on ``B1``. Enter ``Nc`` and ``C`` in the tab ``General``, as for the streams. In the tab
   ``Expander Specifications``, enter ``Eff`` = 0.75, select ``OutletPressure`` in ``Spec`` and enter ``Pout_spec`` = 101325:

   .. image:: ../images/exp-par.png
      :alt: Tab Expander Specifications in the parameter dialog of the expander
      :width: 600px

8. Check the text view. Apart from the annotations and a package name in front of ``MS`` and ``AdiabExp``, it should
   contain:

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C, IsFeed = true,
        T_feed = 400, P_feed = 131325,
        F_feed = 100, z_feed = {0.5, 0.5});
      MS S2(Nc = Nc, C = C);
      OMChemSim.Streams.EnergyStream E1;
      AdiabExp B1(Nc = Nc, C = C, Eff = 0.75,
        Spec = OMChemSim.Types.PressureChangerSpec.OutletPressure,
        Pout_spec = 101325);
      equation
        connect(S1.Out, B1.In);
        connect(B1.Out, S2.In);
        connect(E1.Out, B1.En);

9. Click on **Simulate**. The results in the **Plotting** perspective should be:

   .. list-table::
      :header-rows: 1
      :widths: 50 20 30

      * - Result
        - Variable
        - Value
      * - Outlet pressure
        - ``S2.P``
        - 101325 Pa
      * - Outlet temperature
        - ``S2.T``
        - 394.90 K
      * - Power (negative: generated)
        - ``B1.Q``
        - -64138 W

This example is ``OMChemSim.Examples.Expander.ExpanderFromDialog`` in the library.

**With equations instead of the dialog:** leave ``IsFeed`` unticked and ``Spec`` at ``Equation``, and write the values in the
equation section. The example ``OMChemSim.Examples.Expander.ExpanderSimulation`` does this for a pressure
drop of 10000 Pa:

.. code-block:: modelica

   equation
     S1.P = 131325;
     S1.T = 400;
     S1.x_pc[1, :] = {0.5, 0.5};
     S1.F_p[1] = 100;
     B1.Pdel = 10000;

The power is then -19704 W, and the outlet is at 121325 Pa and 398.44 K.
