.. _chemsep:

ChemSep Database
================

The package ``Simulator.Files.ChemsepDatabase`` contains the pure components of the ChemSep database, with their
thermophysical properties, for direct use in Modelica models. It has **644 components**, and each of them has the same
**40 properties**.

The properties are declared in the record ``GeneralProperties``. Every component is a model that extends this record and
gives the values. For example, the component ``Air`` is written as follows (``...`` stands for the remaining properties):

.. code-block:: text

   model Air
     extends GeneralProperties(SN = 1, name = "Air", CAS = "132259-10-0", Tc = 132.45, ...);
   end Air;

Finding a Component
~~~~~~~~~~~~~~~~~~~

A Modelica name cannot start with a digit or contain hyphens and commas, so numbers are written as words and
punctuation is left out:

.. list-table::
   :header-rows: 1
   :widths: 40 40 20

   * - Component
     - Name in the library
     - CAS number
   * - n-Hexane
     - ``Nhexane``
     - 110-54-3
   * - 1,3-Butadiene
     - ``OneThreebutadiene``
     - 106-99-0
   * - 2,2,4-Trimethylpentane (isooctane)
     - ``TwoTwoFourtrimethylpentane``
     - 540-84-1
   * - trans-2-Butene
     - ``TransTwobutene``
     - 624-64-6

Capital letters are not used in the same way in all names. If a component is hard to find by its name, search for its CAS
number in the folder ``Simulator/Files/ChemsepDatabase``: every component is a separate file and contains its CAS number.

General Properties
~~~~~~~~~~~~~~~~~~

All properties are declared as ``parameter``, because they do not change during a simulation. These 28 are single values:

.. list-table::
   :header-rows: 1
   :widths: 20 55 25

   * - Variable
     - Description
     - Unit
   * - ``SN``
     - Serial number in this library
     - –
   * - ``name``
     - Name of the component
     - –
   * - ``CAS``
     - CAS number
     - –
   * - ``Tc``
     - Critical temperature
     - K
   * - ``Pc``
     - Critical pressure
     - Pa
   * - ``Vc``
     - Critical volume
     - m³/kmol
   * - ``Cc``
     - Critical compressibility factor
     - –
   * - ``Tb``
     - Normal boiling point temperature
     - K
   * - ``Tm``
     - Melting point temperature
     - K
   * - ``TT``
     - Triple point temperature
     - K
   * - ``TP``
     - Triple point pressure
     - Pa
   * - ``MW``
     - Molecular weight
     - kg/kmol
   * - ``LVB``
     - Liquid molar volume at the normal boiling point
     - m³/kmol
   * - ``AF``
     - Acentric factor
     - –
   * - ``SP``
     - Solubility parameter
     - (J/m³)\ :sup:`0.5`
   * - ``DM``
     - Dipole moment
     - C·m
   * - ``SH``
     - Absolute enthalpy
     - J/kmol
   * - ``IGHF``
     - Standard heat of formation
     - J/kmol
   * - ``GEF``
     - Gibbs energy of formation
     - J/kmol
   * - ``AS``
     - Absolute entropy
     - J/(kmol·K)
   * - ``HFMP``
     - Heat of fusion at the melting point
     - J/kmol
   * - ``HOC``
     - Heat of combustion
     - J/kmol
   * - ``UniquacR``
     - UNIQUAC r
     - –
   * - ``UniquacQ``
     - UNIQUAC q
     - –
   * - ``Racketparam``
     - Rackett parameter
     - –
   * - ``ChaoSeadAF``
     - Chao-Seader acentric factor
     - –
   * - ``ChaoSeadSP``
     - Chao-Seader solubility parameter
     - (J/m³)\ :sup:`0.5`
   * - ``ChaoSeadLV``
     - Chao-Seader liquid volume
     - m³/kmol

The other 12 describe properties that depend on temperature. Eleven of them are arrays with the coefficients of an equation.
The unit is that of the calculated property:

.. list-table::
   :header-rows: 1
   :widths: 20 55 25

   * - Variable
     - Property
     - Unit
   * - ``LiqDen[6]``
     - Liquid density
     - kmol/m³
   * - ``VP[6]``
     - Vapor pressure
     - Pa
   * - ``AVP[6]``
     - Vapor pressure, Antoine equation
     - Pa
   * - ``LiqCp[6]``
     - Liquid heat capacity
     - J/(kmol·K)
   * - ``HOV[6]``
     - Heat of vaporization
     - J/kmol
   * - ``VapCp[6]``
     - Ideal gas heat capacity
     - J/(kmol·K)
   * - ``LiqVis[6]``
     - Liquid viscosity
     - Pa·s
   * - ``VapVis[6]``
     - Vapor viscosity
     - Pa·s
   * - ``LiqK[6]``
     - Liquid thermal conductivity
     - W/(m·K)
   * - ``VapK[6]``
     - Vapor thermal conductivity
     - W/(m·K)
   * - ``Sigma[6]``
     - Surface tension
     - N/m

The last one, ``LiqCpT[2]``, holds the lowest and the highest temperature (K) for which ``LiqCp`` was fitted. Outside this
range, the liquid heat capacity is kept at its value at the nearest limit. ``{0, 0}`` means that no range is given.

.. note::

   The values are those of the ChemSep files, with four corrections: the liquid density of
   ``TwoThreeThreeThreeTetrafluoroPropene`` (R1234yf), the critical volume of ``Diisopropylamine``, the upper
   temperature limit of the liquid heat capacity of ``Water`` and the Chao-Seader acentric factor of
   ``Carbontetrachloride``.

Temperature-Dependent Properties
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

The first element of a coefficient array is the number of the ChemSep equation, and the other five are its coefficients
:math:`A` to :math:`E`. For example, the vapor pressure of ethanol is stored as
``VP = {101, 88.0754, -7652.06, -9.47151, 5.92809E-06, 2}``, that is equation 101 with :math:`A = 88.0754`,
:math:`B = -7652.06` and so on.

The function ``Simulator.Files.ThermodynamicFunctions.Correlation`` evaluates these equations. :math:`T` is the
temperature in K, :math:`T_r = T/T_c` and :math:`t = 1 - T_r`:

.. list-table::
   :header-rows: 1
   :widths: 15 85

   * - Number
     - Equation
   * - 1
     - :math:`A`
   * - 2
     - :math:`A + B T`
   * - 3
     - :math:`A + B T + C T^2`
   * - 4
     - :math:`A + B T + C T^2 + D T^3`
   * - 10
     - :math:`\exp\left(A - \frac{B}{C + T}\right)`
   * - 16
     - :math:`A + \exp\left(\frac{B}{T} + C + D T + E T^2\right)`
   * - 100
     - :math:`A + B T + C T^2 + D T^3 + E T^4`
   * - 101
     - :math:`\exp\left(A + \frac{B}{T} + C \ln T + D T^E\right)`
   * - 102
     - :math:`\frac{A T^B}{1 + C/T + D/T^2}`
   * - 103
     - :math:`A + B \exp\left(-\frac{C}{T^D}\right)`
   * - 104
     - :math:`A + \frac{B}{T} + \frac{C}{T^3} + \frac{D}{T^8} + \frac{E}{T^9}`
   * - 105
     - :math:`\frac{A}{B^{\,1 + (1 - T/C)^D}}`
   * - 106
     - :math:`A \, (1 - T_r)^{\,B + C T_r + D T_r^2 + E T_r^3}`
   * - 107
     - :math:`A + B \left[\frac{C/T}{\sinh(C/T)}\right]^2 + D \left[\frac{E/T}{\cosh(E/T)}\right]^2`
   * - 114
     - :math:`\frac{A^2}{t} + B - 2 A C t - A D t^2 - \frac{C^2 t^3}{3} - \frac{C D t^4}{2} - \frac{D^2 t^5}{5}`
   * - 115
     - :math:`\exp\left(A + \frac{B}{T} + C \ln T + D T^2 + \frac{E}{T^2}\right)`
   * - 116
     - :math:`A + B t^{0.35} + C t^{2/3} + D t + E t^{4/3}`

Equations 106, 114 and 116 also need the critical temperature, which is the third input of ``Correlation``.

Missing Data
~~~~~~~~~~~~

ChemSep does not have every property for every component. Check the values of less common components before using them:

- **Single values:** a missing value is stored as ``0``, for example ``Tm`` of some components. ``0`` can also be the real
  value, such as the dipole moment of a symmetric molecule. If ``Racketparam`` is 0, the Rackett density function
  estimates it from the acentric factor.
- **Coefficient arrays:** equation number ``0`` means that there is no data. When such a property is needed, the
  simulation stops with a message. The liquid heat capacity is the exception: it is then taken as 0.

Seven components use a ChemSep equation that is not available in OMChemSim yet:

- **Vapor pressure (equation 200):** ``Cyrene``, ``OneNaphthalenemethanol``, ``TCinnamaldehyde``,
  ``TwoMethoxyTwoMethylHeptane`` and ``TwoMethylTwoHeptanol``. The simulation stops with a message.
- **Liquid viscosity (equation 118):** ``Squalane``. The simulation stops with a message when the viscosity is needed.
- **Liquid heat capacity (equation 124):** ``Oleylalcohol``. The liquid heat capacity is taken as 0.

Using Components from ChemSep Database in a Simulation
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

1. Import ``ChemsepDatabase`` under a short name, here ``data``:

   .. code-block:: modelica

      import data = Simulator.Files.ChemsepDatabase;

2. Create an instance of each component, here methanol and ethanol:

   .. code-block:: modelica

      parameter data.Methanol meth;
      parameter data.Ethanol eth;

3. Declare the number of components:

   .. code-block:: modelica

      parameter Integer Nc = 2;

4. Collect the components in an array of ``GeneralProperties``. Their order here is the order of the components in all
   compositions:

   .. code-block:: modelica

      parameter data.GeneralProperties C[Nc] = {meth, eth};

The properties of a component are then available through its position in the array: ``C[2].MW`` is the molecular weight of
ethanol. This complete model also calculates its vapor pressure at 351.8 K, its normal boiling point:

.. code-block:: modelica

   model EthanolProperties
     import data = Simulator.Files.ChemsepDatabase;
     parameter data.Methanol meth;
     parameter data.Ethanol eth;
     parameter Integer Nc = 2;
     parameter data.GeneralProperties C[Nc] = {meth, eth};
     Real MW(unit = "kg/kmol") = C[2].MW;
     Real Pvap(unit = "Pa") = Simulator.Files.ThermodynamicFunctions.Correlation(C[2].VP, 351.8);
   end EthanolProperties;

The result is ``MW = 46.07`` and ``Pvap = 101301`` Pa, which is close to atmospheric pressure, as expected.

In a flowsheet, ``Nc`` and ``C`` are passed to the material streams and the unit operations, as shown in :ref:`streams`.
A new unit operation model declares them without values, and receives them from the flowsheet:

.. code-block:: modelica

   parameter Integer Nc "Number of components";
   parameter Simulator.Files.ChemsepDatabase.GeneralProperties C[Nc] "Component properties";
