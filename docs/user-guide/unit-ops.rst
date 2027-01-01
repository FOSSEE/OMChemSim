Unit Operations
===============

All unit operations are in the package ``Simulator.UnitOperations``. Click on a unit for its description and a complete example:

.. list-table::
   :header-rows: 1
   :widths: 28 38 34

   * - Unit operation
     - Model
     - Use
   * - :ref:`Valve <pressure-changers>`
     - ``Valve``
     - Reduces the pressure of a stream
   * - :ref:`Orifice plate <pressure-changers>`
     - ``OrificePlate``
     - Measures the flow
   * - :ref:`Centrifugal pump <pressure-changers>`
     - ``CentrifugalPump``
     - Raises the pressure of a liquid
   * - :ref:`Compressor <pressure-changers>`
     - ``AdiabaticCompressor``
     - Raises the pressure of a gas
   * - :ref:`Expander <pressure-changers>`
     - ``AdiabaticExpander``
     - Generates power from a gas
   * - :ref:`Mixer <mixers>`
     - ``Mixer``
     - Mixes any number of streams
   * - :ref:`Splitter <mixers>`
     - ``Splitter``
     - Splits a stream into any number of streams
   * - :ref:`Heater <exchangers>`
     - ``Heater``
     - Heats a stream
   * - :ref:`Cooler <exchangers>`
     - ``Cooler``
     - Cools a stream
   * - :ref:`Heat exchanger <exchangers>`
     - ``HeatExchanger``
     - Transfers heat between two streams
   * - :ref:`Flash column <tanks>`
     - ``Flash``
     - Separates vapour and liquid
   * - :ref:`Compound separator <tanks>`
     - ``CompoundSeparator``
     - Splits a stream as specified
   * - :ref:`Conversion reactor <reactors>`
     - ``ConversionReactor``
     - The conversion is known
   * - :ref:`Equilibrium reactor <reactors>`
     - ``EquilibriumReactor``
     - The equilibrium constant is known
   * - :ref:`CSTR <reactors>`
     - ``CSTR``
     - The kinetics are known
   * - :ref:`Plug flow reactors <reactors>`
     - ``PFR.PFR``, ``PFR.DiscretisedPFR``
     - The kinetics are known
   * - :ref:`Shortcut column <columns>`
     - ``ShortcutColumn``
     - Quick estimate of a distillation
   * - :ref:`Distillation column <columns>`
     - ``DistillationColumn.DistCol``
     - Distillation, stage by stage
   * - :ref:`Absorption column <columns>`
     - ``AbsorptionColumn.AbsCol``
     - Absorption, stage by stage

How the units work
------------------

- Every unit is connected to :ref:`material streams <streams>`, never directly to another unit.
- Every unit needs the number of components ``Nc`` and the components ``C``, like the streams.
- The flash, the compressor, the expander and the columns calculate phase equilibrium or properties themselves. They are therefore
  combined with a property package in a model of their own, like the material stream. Their pages show how.
- An energy stream shows the heat or power of a unit. The meaning of its sign depends on the unit, see :ref:`streams`.

Building a flowsheet
--------------------

The outlet stream of one unit is the inlet stream of the next. For example, to heat a liquid mixture of benzene and toluene from
298.15 K to 368 K and then flash it, use a feed, a stream between the two units, and a stream for each product:

.. code-block:: modelica

   package HeatAndFlash
     model MS
       extends Simulator.Streams.MaterialStream;
       extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
     end MS;

     model FlashSep
       extends Simulator.UnitOperations.Flash;
       extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
     end FlashSep;

     model Flowsheet
       import data = Simulator.Files.ChemsepDatabase;
       parameter data.Benzene benz;
       parameter data.Toluene tol;
       parameter Integer Nc = 2;
       parameter data.GeneralProperties C[Nc] = {benz, tol};
       MS Feed(Nc = Nc, C = C, IsFeed = true,
         P_feed = 101325, T_feed = 298.15,
         F_feed = 100, z_feed = {0.5, 0.5});
       MS Hot(Nc = Nc, C = C);
       MS Vapour(Nc = Nc, C = C);
       MS Liquid(Nc = Nc, C = C);
       Simulator.UnitOperations.Heater Heat(Nc = Nc, C = C,
         Pdel = 0, Eff = 1,
         Spec = Simulator.Types.ThermalSpec.OutletTemperature,
         Tout_spec = 368);
       FlashSep Drum(Nc = Nc, C = C);
     equation
       connect(Feed.Out, Heat.In);
       connect(Heat.Out, Hot.In);
       connect(Hot.Out, Drum.In);
       connect(Drum.Out1, Vapour.In);
       connect(Drum.Out2, Liquid.In);
     end Flowsheet;
   end HeatAndFlash;

The heater needs 2376.3 kW (``Heat.Q``), and the flash gives 39.69 mol/s of vapour and 60.31 mol/s of liquid. To try it, save the code
in a file ``HeatAndFlash.mo`` and open it in OMEdit after OMChemSim, or build it in the diagram view as on the pages of the units.

A recycle stream is connected like any other stream. If a flowsheet does not converge, first simulate its units one after the other,
and then add them step by step. For streams far from atmospheric pressure, enter their approximate pressure as ``Pg`` in the tab
``Initialization``.

Sample flowsheets
-----------------

The folder `Sample_Flowsheets <https://github.com/FOSSEE/OMChemSim/tree/master/Sample_Flowsheets>`_ contains complete flowsheets. Open
OMChemSim in OMEdit first, then the file of the flowsheet, and simulate the model ``Flowsheet`` in it.

.. list-table::
   :header-rows: 1
   :widths: 42 58

   * - File
     - Process
   * - ``Methanol_Water_Distillation``
     - Heating, distillation and cooling of a methanol-water mixture
   * - ``Acetic_Acid_Esterification``
     - Esterification with ethanol, with a recycle of part of the product
   * - ``DiethylEther_from_Ethanol``
     - Dehydration of ethanol, and two distillation columns
   * - ``Cavett_Problem``
     - Four flash drums with three recycle loops

.. toctree::
   :hidden:
   :includehidden:

   Pressure Changers <pressure-changers>
   Mixers/Splitters <mixers>
   Exchangers <exchangers>
   Separators/Tanks <tanks>
   Reactors <reactors>
   Columns <columns>
