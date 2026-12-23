.. _columns:

Columns
=======


Shortcut Column
----------------

The **Shortcut Column** is used to calculate the minimum reflux in a distillation column by Fenske-Underwood-Gilliland (FUG) method. 

The shortcut column model have following connection ports:
 * Three Material Streams: feed, distillate and bottoms
 * Two Energy Streams: condenser duty and reboiler duty

The results are:
 - Minumum Reflux Ratio
 - Actual Reflux Ratio
 - Total Number of Stages
 - Feed Stage
 - Condenser and Reboiler Duty
 - Liquid and Vapor flows in Rectification and Stripping section
 - Pressure and Temperature of Condenser and Reboiler


To simulate a shortcut column, following calculation parameters must be provided:

 - Condenser Type ``Ctype``
 - Heavy Key Component ``HKey``
 - Light Key Component ``LKey``

Among the above variables, first one ``Ctype`` is of type parameter String. It can have either of the sting values among following:

 - ``Total``: To indicate that the condenser is Total Condenser
 - ``Partial``: To indicate that the condenser is Partial Condenser

The other two variables are of type parameter Integer. These are to indicate high key and low key component. They can be indicated by the corresponding indices from variable C[Nc].

During simulation, their values can specified directly under ``Column Specifications`` by double clicking on the shortcut column model instance.


Additionally, following input for following variables must be provided:

 - Reflux Ratio ``RR``
 - Heavy Key Component Mole Fraction in Distillate ``x_pc[2, LKey]``
 - Light Key Component Mole Fraction in Bottoms ``x_pc[3, HKey]``
 - Condenser Pressure ``Pcond`` 
 - Reboiler Pressure ``Preb``

These variables are declared of type Real.
During simulation, value of all these variables need to be defined in the equation section.


Simulating a Shortcut Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Equimolar amount of feed consisting of benzene and toluene at 100 mol/s enters a shortcut column.
The feed stream enters at 370 K and 101325 Pa.

Below listed points are the step by step explaination as to how to create and simulate this shortcut column problem.

 1. Create a package named ``ShortcutColumn``.

 2. Create a model named ``MS`` inside ``ShortcutColumn``. This is to extend ``MaterialStream`` model.

 3. Extend the model ``MaterialStream`` and necessary property method from ``ThermodynamicPackages``. ::

		extends Simulator.Streams.MaterialStream;
		extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

 4. Create another new model named ``Shortcut`` inside ``ShortcutColumn``. This is to extend ``ShortcutColumn`` model.

 5. Extend the model ``ShortcutColumn`` from ``UnitOperations`` package and necessary property method from ``ThermodynamicPackages``. ::

        extends Simulator.UnitOperations.ShortcutColumn;
        extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
		
 6. Create another new model named ``ShortcutSimulation`` inside ``ShortcutColumn``.
 
 7. Similar to the ``MaterialStream`` example model, import ``ChemsepDatabase`` and create variables for the compounds which are to be used from ``ChemsepDatabase``. ::
	
        import data = Simulator.Files.ChemsepDatabase;
        parameter data.Benzene benz;
        parameter data.Toluene tol;

 8. Define variables for Number of components ``Nc`` and component array ``C``. Also assign the variables created for the compounds to the component array. ::
	
        parameter Integer Nc = 2;
        parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] = {benz, tol};
		
 9. Now, create three instances of the ``MaterialStream`` model ``MS`` as we require one material stream which will go as feed and two streams that comes out as distillate and bottoms.
 To do this, open diagram view of ``ShortcutSimulation`` model, drag & drop ``MS`` thrice as shown in fig. Name the instances as ``S1``, ``S2`` and ``S3``.

 10. Now, create two instances of ``EnergyStream`` model. For this, drag and drop the ``EnergyStream`` model twice available under ``Streams``. Name the instance as ``E1`` and ``E2``. 

	 .. image:: ../images/sc-ms-drop.png
	
 11. Now, create an instance of the ``ShortcutColumn`` model ``Shortcut``. Switch to the diagram view of ``ShortcutSimulation`` model, drag & drop ``Shortcut``. A pop up will appear asking the name of the component. Enter the name as ``B1``.

	 .. image:: ../images/sc-drop.png
	
 12. Now double click on ``S1``. Component Parameters window opens. Go to Stream Specifications tab. 
 There are two parameter ``Nc`` and ``C`` for which the values are to be entered. 
 As the value for ``Nc`` and ``C`` are already declared earlier in step 6 while defining the variables, these variables are passed here instead of the values. 
 Repeat this for the other two material streams.
	 
	  	.. image:: ../images/sc-in-par.png
	  
 13. Now double click on ``B1``. Component Parameters window opens. 
 Go to Column Specifications tab and enter the values for parameters as mentioned below:
     
     - ``Nc`` and ``C`` can be entered same as material stream 
     - ``HKey`` represents the Heavy Key Component. Enter the index value of heavy key component from the array ``C[Nc]``. Toluene is the heavy key whose index value in ``C[Nc]`` is ``2``. 
     - ``LKey`` represents the Light Key Component. Enter the index value of light key component from the array ``C[Nc]``. Benzene is the light key whose index value in ``C[Nc]`` is ``1``.
     - ``Ctype`` represents the type of condenser. As per the problem statement, total condenser is used. So enter ``Ctype`` as ``Total``.

	    .. image:: ../images/sc-par.png
	 
 14. Switch to text view. Following lines of code will be autogenrated ::
	 
        Simulator.Examples.ShortcutColumn.MS S1(Nc = Nc, C = C) annotation( ...);
        Simulator.Examples.ShortcutColumn.MS S3(Nc = Nc, C = C) annotation( ...);
        Simulator.Examples.ShortcutColumn.MS S2(Nc = Nc, C = C) annotation( ...);
        Simulator.Streams.EnergyStream E1 annotation( ...);
        Simulator.Streams.EnergyStream E2 annotation( ...);
        Simulator.Examples.ShortcutColumn.Shortcut B1(Nc = Nc, C = C, HKey = 2, LKey = 1) annotation( ...);
  
 15. Now, connect the streams with unit operations. For this, switch back to Diagram view.
 
     .. image:: ../images/sc-connected.png
 

 16. Switch to text view. Following lines of code will be autogenrated under ``equation`` section :: 
  
		connect(B1.En1, E1.In) annotation( ...);
		connect(E2.Out, B1.En2) annotation( ...);
        connect(B1.Out2, S3.In) annotation( ...);
        connect(B1.Out1, S2.In) annotation( ...);
        connect(S1.Out, B1.In) annotation( ...);

 17. Specify the pressure, temperature, component mole fractions and molar flow rate for the feed stream ::

        S1.P = 101325;
        S1.T = 370;
        S1.x_pc[1, :] = {0.5, 0.5};
        S1.F_p[1] = 100;

 18. Now specify the variables for shortcut column as explained earlier. So specify reflux ratio, mole fraction of heavy key component in distillate, mole fraction of light key in bottoms, condenser pressure and reboiler pressure. ::

        B1.Preb = 101325;
        B1.Pcond = 101325;
        B1.x_pc[2, B1.LKey] = 0.01;
        B1.x_pc[3, B1.HKey] = 0.01;
        B1.RR = 2;

 19. This completes the ``ShortcutColumn`` package. Now click on ``Simulate`` button to simulate the ``ShortcutSimulation`` model. Switch to Plotting Perspective to view the results.
 
 .. note::
 		 You can also find this package named ``ShortcutSimulation`` in the ``Simulator`` library under ``Examples`` package.

Distillation Column
--------------------
The **Distillation Column** is used to separate a mixture into fractions based on the difference in volatility of its components.

The distillation column model has the following connection ports:

- Material streams: any number of feed streams and two products (distillate and bottoms)
- Two energy streams: condenser duty and reboiler duty

The results are:

- Molar flow rate of distillate and bottoms
- Composition of components in distillate and bottoms
- Condenser and reboiler duty
- Stagewise liquid and vapor flows
- Temperature profile

To simulate a distillation column, the following calculation parameters must be provided:

- Number of stages ``Nt``, including the condenser and the reboiler
- Number of feed streams ``Ni``
- Feed stage location ``InT_s``. Stages are counted from the top: stage 1 is the condenser and stage ``Nt`` is the reboiler
- Condenser type ``CondType``

The first three are of type Integer. ``CondType`` is chosen from a list:

- ``Simulator.Types.CondenserType.Total``: total condenser, the distillate is liquid
- ``Simulator.Types.CondenserType.Partial``: partial condenser, the distillate is vapor

During simulation, their values can be specified directly under ``Column Specifications`` by double clicking on the column instance.

.. note::
   In version 2.0.0 and earlier, the condenser type is the text option ``Ctype`` (``"Total"`` or ``"Partial"``).
   ``Ctype`` still works in later 2.x versions, but it is deprecated and will be removed in version 3.0.

Additionally, the following must be specified in the equation section:

- Condenser pressure ``condenser.P``
- Reboiler pressure ``reboiler.P``
- One top specification: the reflux ratio ``RR`` of the column, or the molar flow rate ``F_p[1]`` of the distillate stream
- One bottoms specification: the molar flow rate ``F_p[1]`` or a component mole fraction ``x_pc[1, :]`` of the bottoms stream

Simulating a Distillation Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Consider the following problem statement:

- **Component System**: Benzene, Toluene
- **Thermodynamics**: Raoult's Law
- **Feed**: 100 mol/s, equimolar, at 298.15 K and 101325 Pa
- **Column**: 4 stages with the feed on stage 3, partial condenser, condenser and reboiler at 101325 Pa
- **Specifications**: reflux ratio of 2 and a bottoms flow rate of 50 mol/s

The steps below create and simulate this column.

1. Create a package named ``Distillation``.

2. Create a model named ``MS`` inside ``Distillation``. It extends the ``MaterialStream`` model and the necessary property method from ``ThermodynamicPackages``:

   .. code-block:: modelica

      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

3. Create a model named ``Condenser`` inside ``Distillation``. It extends the ``Cond`` model from the ``DistillationColumn`` package and the same property method:

   .. code-block:: modelica

      extends Simulator.UnitOperations.DistillationColumn.Cond;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

4. Create a model named ``Tray`` inside ``Distillation``, which extends ``DistTray``:

   .. code-block:: modelica

      extends Simulator.UnitOperations.DistillationColumn.DistTray;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

5. Create a model named ``Reboiler`` inside ``Distillation``, which extends ``Reb``:

   .. code-block:: modelica

      extends Simulator.UnitOperations.DistillationColumn.Reb;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

6. Create a model named ``DistColumn`` inside ``Distillation``. It extends ``DistCol`` and replaces its condenser, reboiler and trays with the models from steps 3 to 5:

   .. code-block:: modelica

      extends Simulator.UnitOperations.DistillationColumn.DistCol(
        redeclare Condenser condenser(Nc = Nc, C = C),
        redeclare Reboiler reboiler(Nc = Nc, C = C),
        redeclare Tray tray[Nt - 2](each Nc = Nc, each C = C));

7. Create a model named ``DistillationSimulation_Ex1`` inside ``Distillation``. Import ``ChemsepDatabase`` and create variables for the compounds:

   .. code-block:: modelica

      import data = Simulator.Files.ChemsepDatabase;
      parameter data.Benzene benz;
      parameter data.Toluene tol;

8. Define the number of components ``Nc`` and the component array ``C``:

   .. code-block:: modelica

      parameter Integer Nc = 2;
      parameter data.GeneralProperties C[Nc] = {benz, tol};

9. Open the diagram view of ``DistillationSimulation_Ex1``. Drag and drop ``MS`` three times and name the instances ``S1`` (feed), ``S2`` (distillate) and ``S3`` (bottoms). Then drag and drop the ``EnergyStream`` model, available under ``Streams``, twice and name the instances ``E1`` (condenser duty) and ``E2`` (reboiler duty).

   .. image:: ../images/dist-ms-drop.png

10. Drag and drop ``DistColumn`` and name the instance ``B1``.

    .. image:: ../images/dist-drop.png

11. Double click on ``S1`` and go to the Stream Specifications tab. Enter ``Nc`` and ``C`` for the parameters of the same names, as they were declared in step 8. Repeat this for ``S2`` and ``S3``.

    .. image:: ../images/dist-in-par.png

12. Double click on ``B1`` and go to the Column Specifications tab. Enter the following values:

    - ``Nc`` and ``C``: same as for the material streams
    - ``Nt``, the number of stages: ``4``
    - ``Ni``, the number of feed streams: ``1``
    - ``InT_s``, the feed stage location: ``{3}``
    - ``CondType``, the condenser type: ``Partial``. The screenshot is from an earlier version, which shows the text option ``Ctype`` here

    .. image:: ../images/dist-par.png

13. Switch to text view. The following lines have been generated (annotations are left out here):

    .. code-block:: modelica

       MS S1(Nc = Nc, C = C);
       MS S2(Nc = Nc, C = C);
       MS S3(Nc = Nc, C = C);
       Simulator.Streams.EnergyStream E1;
       Simulator.Streams.EnergyStream E2;
       DistColumn B1(
         Nc = Nc, C = C, Nt = 4, Ni = 1, InT_s = {3},
         CondType = Simulator.Types.CondenserType.Partial);

14. Switch back to diagram view and connect the streams to the column. When connecting ``S1``, choose the first element of the feed port, ``In_s[1]``.

    .. image:: ../images/dist-connected.png

15. Switch to text view. The following lines have been generated in the ``equation`` section:

    .. code-block:: modelica

       connect(S1.Out, B1.In_s[1]);
       connect(B1.Dist, S2.In);
       connect(B1.Bot, S3.In);
       connect(B1.Cduty, E1.In);
       connect(B1.Rduty, E2.In);

16. Specify the pressure, temperature, component mole fractions and molar flow rate of the feed stream in the ``equation`` section:

    .. code-block:: modelica

       S1.P = 101325;
       S1.T = 298.15;
       S1.x_pc[1, :] = {0.5, 0.5};
       S1.F_p[1] = 100;

17. Specify the condenser and reboiler pressures, the reflux ratio and the bottoms flow rate:

    .. code-block:: modelica

       B1.condenser.P = 101325;
       B1.reboiler.P = 101325;
       B1.RR = 2;
       S3.F_p[1] = 50;

18. Click on ``Simulate`` to simulate ``DistillationSimulation_Ex1``, and switch to the Plotting Perspective to view the results. You should get approximately:

    +---------------------------------------+------------------+------------------+
    | Variable                              | Distillate, S2   | Bottoms, S3      |
    +=======================================+==================+==================+
    | Molar flow rate ``F_p[1]``, mol/s     | 50.0             | 50.0             |
    +---------------------------------------+------------------+------------------+
    | Benzene mole fraction ``x_pc[1, 1]``  | 0.794            | 0.206            |
    +---------------------------------------+------------------+------------------+
    | Temperature ``T``, K                  | 362.5            | 375.0            |
    +---------------------------------------+------------------+------------------+

.. note::
   You can also find this package named ``Distillation`` in the ``Simulator`` library under the ``Examples`` package.
   It also has examples with a total condenser and with other numbers of stages.


Absorption Column
-------------------

The **Absorption Column** is used to separate gas mixture by scrubbing through a liquid solvent.

The absorption column model have following connection ports:
Material Streams two feed streams and two products

The results are:

 - Molar flow rate of Product streams
 - Composition of Components in Product streams
 - Stagewise Liquid and Vapor Flows
 - Temperature Profile

To simulate an absorption column, the only calculation parameter which must be provided is Number of Stages ``Nt``.

During simulation, its value can specified directly under ``Column Specifications`` by double clicking on the column instance.


Simulating an Absorption Column
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
