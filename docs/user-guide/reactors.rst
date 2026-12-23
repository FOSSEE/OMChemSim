.. _reactors:

Reactors
=========

Conversion Reactor
------------------

The **Conversion Reactor** is used to calculate the mole fraction of components at outlet stream when the conversion of base component for the reaction is defined.

The conversion reactor model have following connection ports:

 * Two Material Streams: feed and outlet stream
 * One Energy Stream: heat added

To simulate a conversion reactor, following calculation parameters must be provided:

 - Calculation Mode ``CalcMode``
 - Outlet Temperature ``Tdef`` (If calculation mode is Define_Out_Temperature)
 - Number of Reactions ``Nr``
 - Base Component ``BC_r``
 - Stoichiometric Coefficient of Components in Reaction ``Coef_cr``
 - Conversion of Base Component ``X_r``
 - Pressure Drop ``Pdel``

All the above variables are of type parameter Real except the first one (CalcMode) which is of type parameter String. It can have either of the sting values among following:

 - ``Isothermal``: If the reactor is operated isothermally
 - ``Define_Out_Temperature``: If the reactor is operated at specified outlet temperature
 - ``Adiabatic``: If the reactor is operated adiabatically

During simulation, their values can specified directly under ``Reactor Specifications`` by double clicking on the reactor model instance.

Simulating a Conversion Reactor
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Consider the following problem statement to be simulated using Conversion Reactor:

 - **Component System**: Ethyl Acetate, Water, Acetic Acid, Ethanol
 - **Thermodynamics**: NRTL
 - **Material Stream Information**

	- **Molar Flow Rate**: 100 mol/s
	- **Mole Fraction (Ethyl Acetate)**: 0
	- **Mole Fraction (Water)**: 0
	- **Mole Fraction (Acetic Acid)**: 0.4
	- **Mole Fraction (Ethanol)**: 0.6
	- **Pressure**: 101325 Pa
	- **Temperature**: 300 K

Simulate a conversion reactor where Acetic Acid reacts with Ethanol to form Ethyl Acetate and Water. 
The conversion of acetic acid is 30%. Assume the reactor to be operated isothermally.

Below listed points are the step by step explaination as to how to create and simulate this conversion reactor example.

 1. Create a package named ``ConversionReactor``.

 2. Create a model named ``MS`` inside ``ConversionReactor``. This is to extend ``MaterialStream`` model.

 3. Extend the model ``MaterialStream`` and necessary property method from ``ThermodynamicPackages`` ::

		extends Simulator.Streams.MaterialStream;
		extends Simulator.Files.ThermodynamicPackages.NRTL;

 4. Create another new model named ``ConvReactor`` inside ``ConversionReactor``. This is to extend ``ConversionReactor`` model.

 5. Extend the model ``ConversionReactor`` from ``UnitOperations`` package. ::

		extends Simulator.UnitOperations.ConversionReactor;
  
 6. Extend the ``ConversionReaction`` model from ``ReactionManager`` package available under ``Models`` under ``Files`` package. ::
  
		extends Simulator.Files.Models.ReactionManager.ConversionReaction;
		
 7. Create another new model named ``ConvReactSimulation`` inside ``ConversionReactor``.
 
 8. Similar to the ``MaterialStream`` example model, import ``ChemsepDatabase`` and create variables for the compounds which are to be used from ``ChemsepDatabase``. ::
	
		import data = Simulator.Files.ChemsepDatabase;
		parameter data.Ethylacetate etac;
		parameter data.Water wat;
		parameter data.Aceticacid aa;
		parameter data.Ethanol eth;

 9. Define variables for Number of components ``Nc`` and component array ``C``. Also assign the variables created for the compounds to the component array. ::
	
		parameter Integer Nc = 4;
		parameter data.GeneralProperties C[Nc] = {etac, wat, aa, eth};
		
 10. Now, create two instances of the ``MaterialStream`` model ``MS`` as we require two material streams which will go as input and comes out as output.
 To do this, open diagram view of ``test`` model, drag & drop ``MS`` twice as shown in fig. Name the instances as ``S1`` and ``S2``.

	 .. image:: ../images/cr-ms-drop.png
	
 11. Now, create an instance of the ``ConversionReactor`` model ``conv_react``. Switch to the diagram view of ``test`` model, drag & drop ``conv_react``. A pop up will appear asking the name of the component. Enter the name as ``B1``.

	 .. image:: ../images/cr-drop.png
	
 12. Now double click on ``S1``. Component Parameters window opens. Go to Stream Specifications tab. 
 There are two parameter ``Nc`` and ``C`` for which the values are to be entered. 
 As the value for ``Nc`` and ``C`` are already declared earlier in step 6 while defining the variables, these variables are passed here instead of the values. 
 Repeat this for the other material stream.
	 
	  	.. image:: ../images/cr-in-par.png
	  
 13. Now double click on ``B1``. Component Parameters window opens. 
 Go to Reactor Specifications tab and enter the values for parameters as mentioned below:
     
	 - ``Nc`` and ``C`` can be entered same as material stream 
	 - ``CalcMode`` represents the operation mode for conversion reactor. Currently conversion reactor support three different modes of operation which are Isothermal,Adiabatic and Defined Outlet Temperature. As per the problem statement, Isothermal is to be used here. So enter ``"Isothermal"``.

	    .. image:: ../images/cr-par.png

 14. Go to Reactions tab and enter the reaction details as mentioned below:
	 
	 - ``X{r}`` represents the reaction conversion. As per the problem statement enter the value as ``{0.3}``
	 - ``Nr`` represents the number of reaction. Enter the value as ``1``
	 - ``BC_r`` represents the base component for the reaction. Enter the corresponding component index from variable ``C[Nc]`` which represents the base component. Here, Acetic acid is the base component, so enter the value as ``{3}``
	 - ``Coef_cr`` represents the stoichiometric coefficients of the components in the reaction. Enter the value as ``{{1}, {1}, {-1}, {-1}}``
	   
	 .. image:: ../images/crx-par.png
	 
 15. Switch to text view. Following lines of code will be autogenrated ::
	 
	  Simulator.Examples.ConversionReactor.MS S1(Nc = Nc, C = C) annotation( ...);
	  Simulator.Examples.ConversionReactor.MS S2(Nc = Nc, C = C) annotation( ...);
	  Simulator.Examples.ConversionReactor.ConvReactor B1(Nc = Nc, C = C, Nr = 1, BC_r = {3}, Coef_cr = {{1}, {1}, {-1}, {-1}}, X_r = {0.3}, CalcMode = "Isothermal", Tdef = 300) annotation( ...);
  
 16. Now, connect the streams with unit operations. For this, switch back to Diagram view.
 
     .. image:: ../images/cr-connected.png
 

 17. Switch to text view. Following lines of code will be autogenrated under ``equation`` section :: 
  
		connect(B1.Out, S2.In) annotation( ...);
		connect(S1.Out, B1.In) annotation( ...);

 18. Specify the pressure, temperature, component mole fractions and molar flow rate for the inlet material stream ::

	  S1.P = 101325;
  	  S1.T = 300;
  	  S1.x_pc[1, :] = {0, 0, 0.4, 0.6};
  	  S1.F_p[1] = 100;

 19. This completes the ``ConversionReactor`` package. Now click on ``Simulate`` button to simulate the ``ConvReactSimulation`` model. Switch to Plotting Perspective to view the results.
 
 .. note::
 		 You can also find this package named ``ConversionReactor`` in the ``Simulator`` library under ``Examples`` package.


Equilibrium Reactor
---------------------

The **Equilibrium Reactor** is used to calculate the mole fraction of components at outlet stream when the equilibrium constant of the reaction is defined.

The equilibrium reactor model have following connection ports:

 * Two Material Streams: feed and outlet stream
 * One Energy Stream: heat added

To simulate an equilibrium reactor, following calculation parameters must be provided:

 - Calculation Mode ``Mode``
 - Reaction Basis ``Basis``
 - Reaction Phase ``Phase``
 - Calculation Mode ``Mode``
 - Outlet Temperature ``Tdef`` (If calculation mode is OutletTemperature)
 - Pressure Drop ``Pdel``
 - Number of Reactions ``Nr``
 - Stoichiometric Coefficient of Components in Reaction ``Coef_cr``
 - Mode of specifying Equilibrium Constant ``Rmode``
 - Equilibrium Constant ``Kg`` (If Equilibrium Constant mode is ConstantK)
 - Temperature function coefficients: ``A and ``B`` (If Equilibrium Constant mode is Tempfunc)

Among the above variables, first one ``CalcMode`` is of type parameter String. It can have either of the sting values among following:

 - ``Isothermal``: If the reactor is operated isothermally
 - ``OutletTemperature``: If the reactor is operated at specified outlet temperature
 - ``Adiabatic``: If the reactor is operated adiabatically

Mode of specifying Equilibrium Constant ``Rmode`` is also of type parameter String. It can have either of the sting values among following:

 - ``ConstantK``: If the equilibrium constant is defined directly
 - ``Tempfunc``: If the equilibrium constant is to be calculated from given function of temperature

The other variables are of type parameter Real. 
During simulation, their values can specified directly under Reactions tab by double clicking on the reactor model instance.


Simulating an Equilibrium Reactor
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Consider the following problem statement to be simulated using Conversion Reactor:

 - **Component System**: Hydrogen, Carbon Monoxide, Methanol
 - **Thermodynamics**: Raoult's Law
 - **Material Stream Information**

	 - **Molar Flow Rate**: 27.7778 mol/s
	 - **Mole Fraction (Hydrogen)**: 0
	 - **Mole Fraction (Carbon Monoxide)**: 0
	 - **Mole Fraction (Methanol)**: 0
	 - **Pressure**: 101325 Pa
	 - **Temperature**: 366.5 K

Simulate an equilibrium reactor where Hydrogen reacts with Carbon Monoxide to form Methanol. 
The equilibirum constant is considered to be 0.5 and is defined on the basis of activity. 
Assume the reactor to be operated isothermally and the reaction to be taking place in vapor phase.

Below listed points are the step by step explaination as to how to create and simulate this equilibrium reactor example.

 1. Create a package named ``EquilibriumReactor``.

 2. Create a model named ``MS`` inside ``EquilibriumReactor``. This is to extend ``MaterialStream`` model.

 3. Extend the model ``MaterialStream`` and necessary property method from ``ThermodynamicPackages`` ::

		extends Simulator.Streams.MaterialStream;
		extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;
		
 4. Create another new model named ``EqReactorSimulation_Ex1`` inside ``EquilibriumReactor``.
 
 5. Similar to the ``MaterialStream`` example model, import ``ChemsepDatabase`` and create variables for the compounds which are to be used from ``ChemsepDatabase``. ::
	
		import data = Simulator.Files.ChemsepDatabase;
		parameter data.Hydrogen hyd;
		parameter data.Carbonmonoxide com;
		parameter data.Methanol meth;

 6. Define variables for Number of components ``Nc`` and component array ``C``. Also assign the variables created for the compounds to the component array. ::
	
		parameter Integer Nc = 3;
		parameter data.GeneralProperties C[Nc] = {hyd,com,meth};
		
 7. Now, create two instances of the ``MaterialStream`` model ``MS`` as we require two material streams which will go as input and comes out as output. To do this, open diagram view of ``EqReactorSimulation_Ex1`` model, drag & drop ``MS`` twice as shown in fig. Name the instances as ``S1`` and ``S2``.

	 .. image:: ../images/eq-ms-drop.png
	
 8. Now, Drag and drop the ``EquilibriumReactor`` model available under ``UnitOperations``. Name the instance as ``Eqreactor``.

	 .. image:: ../images/eq-drop.png
	
 9. Now double click on ``Inlet``. Component Parameters window opens. Go to Stream Specifications tab. 
 There are two parameter ``Nc`` and ``C`` for which the values are to be entered. 
 As the value for ``Nc`` and ``C`` are already declared earlier in step 6 while defining the variables, these variables are passed here instead of the values. 
 Repeat this for the other material stream.
	 
	  	.. image:: ../images/eq-in-par.png
	  
 10. Now double click on ``B1``. Component Parameters window opens. 
 Go to Reactor Specifications tab and enter the values for parameters as mentioned below:
     
	 - ``Nc`` and ``C`` can be entered same as material stream 
	 - ``CalcMode`` represents the operation mode for equilibrium reactor. Currently, equilibrium reactor support three different modes of operation which are Isothermal,Adiabatic and Defined Outlet Temperature. As per the problem statement, Isothermal is to be used here. So enter ``"Isothermal"``.

	    .. image:: ../images/eq-par.png

 11. Go to Reactions tab and enter the reaction details as mentioned below:
	 
	 - ``Phase`` represents the reaction phase. Currently, the equilibrium reactor support two phases: vapour and liquid. As per the problem statement, it's a vapour phase reaction. So enter the ``Phase`` as ``Vapour``.
	 - ``Basis`` represents the basis on which the equilibrium constant is defined. Currently, the equilibrium reactor support three basis: activity, mole fraction and partial pressure. As per the problem statement, the equilibrium constant is defined on basis of activity. SO enter the ``Basis`` as ``Activity``.
	 - ``Coef_cr`` represents the stoichiometric coefficients of the components in the reaction. Enter the value as ``{{1}, {1}, {-1}, {-1}}``.
	 - ``Rmode`` represents the different modes by which the equilibrium constant an be defined. Currently, equilibrium reactor supports two modes: Constant K and K as a function of temperature. As per the problem statement, equilibirum constant value is given. So enter ``Rmode`` as ``ConstantK``.
	 - ``Kg`` represents the equilibrium constant value. Enter the value as ``{0.5}``.
	   
	 .. image:: ../images/eqx-par.png
	 
 12. Switch to text view. Following lines of code will be autogenrated ::
	 
	  Simulator.Examples.EquilibriumReactor.MS S1(Nc = Nc, C = C) annotation( ...);
	  Simulator.Examples.EquilibriumReactor.MS S2(Nc = Nc, C = C) annotation( ...);
	  Simulator.UnitOperations.EquilibriumReactor B1(Basis = "Activity",C = C, Coef_cr = {{-2}, {-1}, {1}}, Kg = {0.5}, Mode = "Isothermal", Nc = Nc, Phase = "Vapour", Rmode = "ConstantK") annotation( ...);
  
 13. Now, connect the streams with unit operations. For this, switch back to Diagram view.
 
     .. image:: ../images/eq-connected.png
 

 14. Switch to text view. Following lines of code will be autogenrated under ``equation`` section :: 
  
		connect(S1.Out, B1.In) annotation( ...);
		connect(B1.Out, S2.In) annotation( ...);

 15. Specify the pressure, temperature, component mole fractions and molar flow rate for the inlet material stream ::

  	  S1.T = 366.5;
  	  S1.P = 101325;
  	  S1.F_p[1] = 27.7778;
  	  S1.x_pc[1, :] = {0.667,0.333,0};


 16. This completes the ``EquilibriumReactor`` package. Now click on ``Simulate`` button to simulate the ``EqReactorSimulation_Ex1`` model. Switch to Plotting Perspective to view the results.
 
 .. note::
 		 You can also find this example named ``EquilibriumReactor`` in the ``Simulator`` library under ``Examples`` package.


		  
Plug Flow Reactor
------------------
The **Plug Flow Reactor (PFR)** is used to calculate the outlet stream of a tubular reactor from the reaction kinetics. For a given conversion of the base component, it calculates the reactor volume and the residence time.

The plug flow reactor model has the following connection ports:

- Two material streams: feed and outlet stream
- One energy stream: heat added

To simulate a plug flow reactor, the following calculation parameters must be provided:

- Operating mode ``OperatingMode``
- Outlet temperature ``Tdef``. It is used only in the outlet temperature mode, but a value must always be given
- Pressure drop ``Pdel``
- Reacting phase ``ReactingPhase``
- Basis of the reaction rate ``RateBasis``
- Number of reactions ``Nr``. The model supports a single irreversible reaction, so this is 1
- Base component ``BC_r``
- Stoichiometric coefficients of the components ``Coef_cr``
- Reaction order of the components ``DO_cr``
- Pre-exponential factor ``Af_r``
- Activation energy ``Ef_r``

``OperatingMode`` is chosen from ``Simulator.Types.ReactorMode``:

- ``Isothermal``: the outlet leaves at the inlet temperature
- ``OutletTemperature``: the outlet leaves at the given temperature ``Tdef``
- ``Adiabatic``: no heat is exchanged
- ``HeatDuty``: the heat added is specified, by an equation for ``Q`` or through the energy stream, and the outlet temperature is calculated

``ReactingPhase`` is chosen from ``Simulator.Types.ReactionPhase``:

- ``Mixture``: the reaction takes place in the whole stream
- ``Liquid``: the reaction takes place in the liquid phase
- ``Vapour``: the reaction takes place in the vapour phase

``RateBasis`` is chosen from ``Simulator.Types.KineticBasis``:

- ``MolarConcentration``: the reaction rate is defined in terms of molar concentrations
- ``MassConcentration``: the reaction rate is defined in terms of mass concentrations
- ``MoleFraction``: the reaction rate is defined in terms of mole fractions
- ``MassFraction``: the reaction rate is defined in terms of mass fractions

During simulation, these values can be specified under the ``Reactor Specifications`` and ``Reactions`` tabs by double clicking on the PFR instance.

.. note::
   In version 2.0.0 and earlier, these three choices are the text options ``Mode``, ``Phase`` and ``Basis``.
   They still work in later 2.x versions, but they are deprecated and will be removed in version 3.0.

Additionally, the conversion of the base component ``X_r`` must be specified in the equation section.

.. note::
   This model evaluates the rate constant at the inlet temperature and applies the pressure drop at the outlet only.
   It is therefore an approximation when the temperature changes along the reactor or when there is a pressure drop.
   For these cases, and for several or reversible reactions, use ``DiscretisedPFR`` from the same package.
   See ``DiscretisedPFRSimulation`` under ``Examples`` → ``PFR``.

Simulating a Plug Flow Reactor
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Consider the following problem statement:

- **Component System**: Ethylene Oxide, Water, Ethylene Glycol
- **Thermodynamics**: Raoult's Law
- **Material Stream Information**

  - **Molar Flow Rate**: 100 mol/s
  - **Mole Fraction (Ethylene Oxide)**: 0.2
  - **Mole Fraction (Water)**: 0.8
  - **Mole Fraction (Ethylene Glycol)**: 0
  - **Pressure**: 100000 Pa
  - **Temperature**: 360 K

Simulate a plug flow reactor where Ethylene Oxide reacts with Water to form Ethylene Glycol.
The conversion of Ethylene Oxide is 9.91%. The reaction is first order in Ethylene Oxide, with a rate constant of 0.005 1/s.
Assume that the reactor is operated isothermally with a pressure drop of 90.56 Pa.

The steps below create and simulate this reactor.

1. Create a package named ``PFR``.

2. Create a model named ``MS`` inside ``PFR``. It extends the ``MaterialStream`` model and the necessary property method from ``ThermodynamicPackages``:

   .. code-block:: modelica

      extends Simulator.Streams.MaterialStream;
      extends Simulator.Files.ThermodynamicPackages.RaoultsLaw;

3. Create a model named ``PFRSimulation`` inside ``PFR``. Import ``ChemsepDatabase`` and create variables for the compounds:

   .. code-block:: modelica

      import data = Simulator.Files.ChemsepDatabase;
      parameter data.Ethyleneoxide eth;
      parameter data.Ethyleneglycol eg;
      parameter data.Water wat;

4. Define the number of components ``Nc`` and the component array ``C``. It is advisable to put the base component first:

   .. code-block:: modelica

      parameter Integer Nc = 3;
      parameter data.GeneralProperties C[Nc] = {eth, wat, eg};

5. Open the diagram view of ``PFRSimulation``. Drag and drop ``MS`` twice and name the instances ``S1`` (feed) and ``S2`` (outlet). Then drag and drop the ``EnergyStream`` model, available under ``Streams``, and name the instance ``Energy``.

   .. image:: ../images/pfr-ms-drop.png

6. Drag and drop the ``PFR`` model, available in the ``PFR`` package under ``UnitOperations``. Name the instance ``B1``.

   .. image:: ../images/pfr-drop.png

7. Double click on ``S1`` and go to the Stream Specifications tab. Enter ``Nc`` and ``C`` for the parameters of the same names, as they were declared in step 4. Repeat this for ``S2``.

   .. image:: ../images/pfr-in-par.png

8. Double click on ``B1`` and go to the Reactor Specifications tab. Enter the following values:

   - ``Nc`` and ``C``: same as for the material streams
   - ``OperatingMode``: ``Isothermal``
   - ``Tdef``: ``360``. It has no effect in isothermal mode
   - ``Pdel``, the pressure drop: ``90.56``

   .. TODO: add the screenshot images/pfr-par.png (PFR Reactor Specifications tab).

9. Go to the Reactions tab and enter the reaction details. ``Coef_cr`` and ``DO_cr`` have one row per component, in the order of ``C``:

   - ``ReactingPhase``: ``Mixture``
   - ``RateBasis``: ``MolarConcentration``
   - ``Nr``, the number of reactions: ``1``
   - ``BC_r``, the index of the base component in ``C``: ``{1}``, which is Ethylene Oxide
   - ``Coef_cr``, the stoichiometric coefficients: ``{{-1}, {-1}, {1}}``
   - ``DO_cr``, the reaction orders: ``{{1}, {0}, {0}}``
   - ``Af_r``, the pre-exponential factor: ``{0.005}``
   - ``Ef_r``, the activation energy: ``{0}``

   .. TODO: add a screenshot of the PFR Reactions tab.

10. Switch to text view. The following lines have been generated (annotations are left out here). Values that you left at their defaults are not written out:

    .. code-block:: modelica

       MS S1(Nc = Nc, C = C);
       MS S2(Nc = Nc, C = C);
       Simulator.Streams.EnergyStream Energy;
       Simulator.UnitOperations.PFR.PFR B1(
         Nc = Nc, C = C,
         OperatingMode = Simulator.Types.ReactorMode.Isothermal, Tdef = 360, Pdel = 90.56,
         ReactingPhase = Simulator.Types.ReactionPhase.Mixture,
         RateBasis = Simulator.Types.KineticBasis.MolarConcentration,
         Nr = 1, BC_r = {1}, Coef_cr = {{-1}, {-1}, {1}}, DO_cr = {{1}, {0}, {0}},
         Af_r = {0.005}, Ef_r = {0});

11. Switch back to diagram view and connect the streams to the reactor.

    .. image:: ../images/pfr-connected.png

12. Switch to text view. The following lines have been generated in the ``equation`` section:

    .. code-block:: modelica

       connect(S1.Out, B1.In);
       connect(B1.Out, S2.In);
       connect(Energy.Out, B1.En);

13. Specify the pressure, temperature, component mole fractions and molar flow rate of the feed stream in the ``equation`` section:

    .. code-block:: modelica

       S1.P = 100000;
       S1.T = 360;
       S1.x_pc[1, :] = {0.2, 0.8, 0};
       S1.F_p[1] = 100;

14. Specify the conversion of the base component:

    .. code-block:: modelica

       B1.X_r[1] = 0.0991;

15. Click on ``Simulate`` to simulate ``PFRSimulation``, and switch to the Plotting Perspective to view the results. You should get approximately:

    +---------------------------------------------------------+---------+
    | Variable                                                | Value   |
    +=========================================================+=========+
    | Reactor volume ``B1.V``, m3                             | 27.69   |
    +---------------------------------------------------------+---------+
    | Residence time ``B1.tr``, s                             | 20.87   |
    +---------------------------------------------------------+---------+
    | Outlet molar flow rate ``S2.F_p[1]``, mol/s             | 98.02   |
    +---------------------------------------------------------+---------+
    | Outlet mole fraction, Ethylene Oxide ``S2.x_pc[1, 1]``  | 0.184   |
    +---------------------------------------------------------+---------+
    | Outlet mole fraction, Water ``S2.x_pc[1, 2]``           | 0.796   |
    +---------------------------------------------------------+---------+
    | Outlet mole fraction, Ethylene Glycol ``S2.x_pc[1, 3]`` | 0.020   |
    +---------------------------------------------------------+---------+

.. note::
   You can also find this package named ``PFR`` in the ``Simulator`` library under the ``Examples`` package.
