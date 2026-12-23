.. _tanks:

Separators/Tanks
=================


Flash Column
-------------
The **Flash Column** is used to separate a two-phase material stream into its vapor and liquid phases. The two phases leave in equilibrium with each other.

The flash column model has the following connection ports:

- One feed stream ``In``
- Two outlet streams: vapor ``Out1`` and liquid ``Out2``

By default, the flash is operated at the temperature and pressure of the feed. To operate it at other conditions, use the following calculation parameters:

- ``BTdef``: set to ``true`` to specify the separation temperature
- ``Tdef``: separation temperature in K, used only if ``BTdef`` is ``true``
- ``BPdef``: set to ``true`` to specify the separation pressure
- ``Pdef``: separation pressure in Pa, used only if ``BPdef`` is ``true``

``BTdef`` and ``BPdef`` are of type Boolean and ``Tdef`` and ``Pdef`` are of type Real. The temperature and the pressure can be specified independently of each other.

During simulation, their values can be specified directly under ``Flash Specifications`` by double clicking on the flash instance.

.. note::
   Both phases must be present at the separation temperature and pressure. If the mixture is all liquid there, the simulation stops
   with the message "Vapour fraction of the stream is ..., outside [0, 1]". If it is all vapor, the simulation finishes,
   but the results are ``NaN`` (not a number).
   The bubble and dew pressures ``Pbubl`` and ``Pdew`` of the feed stream show the two-phase range at the feed temperature.

The model has no energy stream, so it does not report the heat needed to reach a separation temperature or pressure that differs from the feed.

Simulating a Flash Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~

Consider the following problem statement:

- **Component System**: Benzene, Toluene
- **Thermodynamics**: Raoult's Law
- **Feed**: 100 mol/s, equimolar, at 368 K and 101325 Pa
- **Flash**: operated at the temperature and pressure of the feed

The steps below create and simulate this flash.

1. Create a package named ``Flash``.

2. Create a model named ``MS`` inside ``Flash``. It extends the ``MaterialStream`` model and the necessary property method from ``ThermodynamicPackages``:

   .. code-block:: modelica

      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

3. Create a model named ``FlashSep`` inside ``Flash``. The flash calculates phase equilibrium itself, so it also needs the property method:

   .. code-block:: modelica

      extends Simulator.UnitOperations.Flash;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

4. Create a model named ``FlashSimulation`` inside ``Flash``. Import ``ChemsepDatabase`` and create variables for the compounds:

   .. code-block:: modelica

      import data = Simulator.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;

5. Define the number of components ``Nc`` and the component array ``C``:

   .. code-block:: modelica

      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

6. Open the diagram view of ``FlashSimulation``. Drag and drop ``MS`` three times and name the instances ``S1`` (feed), ``S2`` (liquid outlet, placed lower) and ``S3`` (vapor outlet, placed higher).

   .. image:: ../images/flash-ms-drop.png

7. Drag and drop ``FlashSep`` and name the instance ``B1``.

   .. image:: ../images/flash-drop.png

8. Double click on ``S1`` and go to the Stream Specifications tab. Enter ``Nc`` and ``C`` for the parameters of the same names, as they were declared in step 5. Repeat this for ``S2`` and ``S3``.

   .. image:: ../images/flash-in-par.png

9. Double click on ``B1`` and go to the Flash Specifications tab. Enter ``Nc`` and ``C`` in the same way. Leave ``BTdef`` and ``BPdef`` at ``false``, as the flash is operated at the feed conditions.

   .. image:: ../images/flash-par.png

10. Switch to text view. The following lines have been generated (annotations are left out here):

    .. code-block:: modelica

       MS S1(Nc = Nc, C = C);
       MS S2(Nc = Nc, C = C);
       MS S3(Nc = Nc, C = C);
       FlashSep B1(Nc = Nc, C = C);

11. Switch back to diagram view and connect the streams to the flash. The upper outlet port is the vapor, ``Out1``, and the lower one is the liquid, ``Out2``.

    .. image:: ../images/flash-connected.png

12. Switch to text view. The following lines have been generated in the ``equation`` section:

    .. code-block:: modelica

       connect(S1.Out, B1.In);
       connect(B1.Out1, S3.In);
       connect(B1.Out2, S2.In);

13. Specify the pressure, temperature, component mole fractions and molar flow rate of the feed stream in the ``equation`` section:

    .. code-block:: modelica

       S1.P = 101325;
       S1.T = 368;
       S1.x_pc[1, :] = {0.5, 0.5};
       S1.F_p[1] = 100;

14. Click on ``Simulate`` to simulate ``FlashSimulation``, and switch to the Plotting Perspective to view the results. You should get approximately:

    +---------------------------------------+-----------------+-----------------+
    | Variable                              | Vapor, S3       | Liquid, S2      |
    +=======================================+=================+=================+
    | Molar flow rate ``F_p[1]``, mol/s     | 39.69           | 60.31           |
    +---------------------------------------+-----------------+-----------------+
    | Benzene mole fraction ``x_pc[1, 1]``  | 0.634           | 0.412           |
    +---------------------------------------+-----------------+-----------------+
    | Toluene mole fraction ``x_pc[1, 2]``  | 0.366           | 0.588           |
    +---------------------------------------+-----------------+-----------------+

    Both outlets are at 368 K and 101325 Pa.

To operate the same flash at 370 K, change its instance to:

.. code-block:: modelica

   FlashSep B1(Nc = Nc, C = C, BTdef = true, Tdef = 370);

The vapor flow rate then rises to about 68.74 mol/s.

.. note::
   You can also find this package named ``Flash`` in the ``Simulator`` library under the ``Examples`` package.
   It also has examples with the Peng-Robinson, Lee-Kesler-Plocker and UNIQUAC property methods.


Compound Separators
---------------------
The **Compound Separator** is used to split a material stream into two outlet streams by mass balance. You specify how much of each component goes to one of the outlets, and the rest goes to the other. It does not calculate phase equilibrium, so it is useful when the separation is known but its details are not.

The compound separator model has the following connection ports:

- One feed stream ``In``
- Two outlet streams ``Out1`` and ``Out2``
- One energy stream ``En``: heat added

Both outlets leave at the temperature and pressure of the feed.

To simulate a compound separator, the following calculation parameters must be provided:

- Specified stream ``SepStrm``: ``1`` if the specifications are for ``Out1``, ``2`` if they are for ``Out2``
- Separation specification ``SepSpec_c``: an array with one entry per component, in the order of ``C``

``SepStrm`` is of type Integer. Each entry of ``SepSpec_c`` is chosen from ``Simulator.Types.SeparationSpec``:

- ``MolarFlow``: molar flow rate of the component in the specified stream, in mol/s. This is the default
- ``MassFlow``: mass flow rate of the component in the specified stream, in g/s
- ``InletMolarPercent``: percentage of the inlet molar flow of the component that goes to the specified stream
- ``InletMassPercent``: percentage of the inlet mass flow of the component that goes to the specified stream

During simulation, their values can be specified directly under ``Separator Specifications`` by double clicking on the compound separator instance.

.. note::
   In version 2.0.0 and earlier, the separation specification is the text option ``SepFact_c``, with the values ``"Molar_Flow"``,
   ``"Mass_Flow"``, ``"Inlet_Molar_Flow_Percent"`` and ``"Inlet_Mass_Flow_Percent"``.
   It still works in later 2.x versions, but it is deprecated and will be removed in version 3.0.

Additionally, the values of the specifications ``SepVal_c`` must be given in the equation section, one per component. No value may be larger than the flow of that component in the feed, or than 100 for a percentage.

Simulating a Compound Separator
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Consider the following problem statement:

- **Component System**: Benzene, Toluene
- **Thermodynamics**: Raoult's Law
- **Feed**: 100 mol/s, equimolar, at 298.15 K and 101325 Pa
- **Specifications**: the first outlet stream contains 20 mol/s of Benzene and 1500 g/s of Toluene

The steps below create and simulate this compound separator.

1. Create a package named ``CompoundSeparator``.

2. Create a model named ``MS`` inside ``CompoundSeparator``. It extends the ``MaterialStream`` model and the necessary property method from ``ThermodynamicPackages``:

   .. code-block:: modelica

      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

3. Create a model named ``CompSepSimulation`` inside ``CompoundSeparator``. Import ``ChemsepDatabase`` and create variables for the compounds:

   .. code-block:: modelica

      import data = Simulator.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;

4. Define the number of components ``Nc`` and the component array ``C``:

   .. code-block:: modelica

      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

5. Open the diagram view of ``CompSepSimulation``. Drag and drop ``MS`` three times and name the instances ``S1`` (feed), ``S2`` (first outlet, placed higher) and ``S3`` (second outlet, placed lower). Then drag and drop the ``EnergyStream`` model, available under ``Streams``, and name the instance ``E1``.

   .. image:: ../images/cs-ms-drop.png

6. Drag and drop the ``CompoundSeparator`` model, available under ``UnitOperations``. Name the instance ``B1``.

   .. image:: ../images/cs-drop.png

7. Double click on ``S1`` and go to the Stream Specifications tab. Enter ``Nc`` and ``C`` for the parameters of the same names, as they were declared in step 4. Repeat this for ``S2`` and ``S3``.

   .. image:: ../images/cs-in-par.png

8. Double click on ``B1`` and go to the Separator Specifications tab. Enter the following values:

   - ``Nc`` and ``C``: same as for the material streams
   - ``SepStrm``, the specified stream: ``1``
   - ``SepSpec_c``, the separation specifications: ``{Simulator.Types.SeparationSpec.MolarFlow, Simulator.Types.SeparationSpec.MassFlow}``. The screenshot is from an earlier version, which shows the text option ``SepFact_c`` here

   .. image:: ../images/cs-par.png

9. Switch to text view. The following lines have been generated (annotations are left out here):

   .. code-block:: modelica

      MS S1(Nc = Nc, C = C);
      MS S2(Nc = Nc, C = C);
      MS S3(Nc = Nc, C = C);
      Simulator.Streams.EnergyStream E1;
      Simulator.UnitOperations.CompoundSeparator B1(
        Nc = Nc, C = C, SepStrm = 1,
        SepSpec_c = {Simulator.Types.SeparationSpec.MolarFlow,
                     Simulator.Types.SeparationSpec.MassFlow});

10. Switch back to diagram view and connect the streams to the compound separator. The upper outlet port is ``Out1`` and the lower one is ``Out2``.

    .. image:: ../images/cs-connected.png

11. Switch to text view. The following lines have been generated in the ``equation`` section:

    .. code-block:: modelica

       connect(S1.Out, B1.In);
       connect(B1.Out1, S2.In);
       connect(B1.Out2, S3.In);
       connect(E1.Out, B1.En);

12. Specify the pressure, temperature, component mole fractions and molar flow rate of the feed stream in the ``equation`` section:

    .. code-block:: modelica

       S1.P = 101325;
       S1.T = 298.15;
       S1.x_pc[1, :] = {0.5, 0.5};
       S1.F_p[1] = 100;

13. Specify the values of the separation specifications, in the order of ``C``. These are 20 mol/s of Benzene and 1500 g/s of Toluene:

    .. code-block:: modelica

       B1.SepVal_c = {20, 1500};

14. Click on ``Simulate`` to simulate ``CompSepSimulation``, and switch to the Plotting Perspective to view the results. You should get approximately:

    +-----------------------------------------+-----------------+-----------------+
    | Variable                                | Out1, S2        | Out2, S3        |
    +=========================================+=================+=================+
    | Molar flow rate ``F_p[1]``, mol/s       | 36.28           | 63.72           |
    +-----------------------------------------+-----------------+-----------------+
    | Benzene flow rate ``F_pc[1, 1]``, mol/s | 20.00           | 30.00           |
    +-----------------------------------------+-----------------+-----------------+
    | Toluene flow rate ``F_pc[1, 2]``, mol/s | 16.28           | 33.72           |
    +-----------------------------------------+-----------------+-----------------+
    | Benzene mole fraction ``x_pc[1, 1]``    | 0.551           | 0.471           |
    +-----------------------------------------+-----------------+-----------------+

    The heat added ``B1.Q`` is practically zero, because all three streams are ideal liquids at the same temperature.

.. note::
   You can also find this package named ``CompoundSeparator`` in the ``Simulator`` library under the ``Examples`` package.
