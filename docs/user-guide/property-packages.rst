.. _property-packages:

Property Packages
=================

A property package calculates the phase equilibrium of a mixture, and its enthalpy and entropy. The choice of the package often has
the largest influence on the results of a flowsheet.

The packages are in ``Simulator.Files.ThermodynamicPackages``. A package is always combined with another model, for example with the
material stream:

.. code-block:: modelica

   model MS
     extends Simulator.Streams.MaterialStream;
     extends Simulator.Files.ThermodynamicPackages.NRTL;
   end MS;

Use the same package for all streams and units of a flowsheet. The page of each :doc:`unit operation <unit-ops>` tells whether the
unit needs the package too.

Which package to use
--------------------

**At low pressure:**

- ``RaoultsLaw`` for similar molecules, such as benzene and toluene
- ``NRTL``, ``Wilson`` or ``UNIQUAC`` for polar or very different molecules, such as alcohols, water, ketones and acids
- ``UNIFAC`` for the same mixtures, if the other three have no parameters for the components

**Hydrocarbons and light gases, at any pressure:**

- ``PengRobinson`` or ``SoaveRedlichKwong`` in general
- ``PengRobinson1978`` with heavy hydrocarbons (acentric factor above 0.49)
- ``PengRobinsonLeeKesler`` or ``LeeKeslerPlocker`` if the enthalpy is important, such as in compressors
- ``LeeKeslerPlocker`` or ``GraysonStreed`` for mixtures with hydrogen

If you are not sure, compare the package with measured data. A :ref:`phase envelope <phase-envelopes>` shows the result for two
components at a glance.

How much the choice matters
---------------------------

**A polar mixture at low pressure:** a liquid of 50 mol% ethanol and 50 mol% water starts to boil at 101325 Pa. The first vapour is:

.. list-table::
   :header-rows: 1
   :widths: 40 28 32

   * - Package
     - Temperature
     - Ethanol in the vapour
   * - ``RaoultsLaw``
     - 360.3 K
     - 69.0 mol%
   * - ``NRTL``
     - 353.0 K
     - 65.6 mol%
   * - ``Wilson``
     - 353.0 K
     - 65.7 mol%
   * - ``UNIQUAC``
     - 352.9 K
     - 65.9 mol%
   * - ``UNIFAC``
     - 353.2 K
     - 65.1 mol%
   * - ``PengRobinson``
     - 346.4 K
     - 56.7 mol%

In measurements, a very similar liquid with 50.8 mol% ethanol boils at 353.0 K, with 65.6 mol% ethanol in the vapour (Perry's Chemical
Engineers' Handbook, table 13-1). The four models with activity coefficients agree well with this. Raoult's law is 7 K too high, and
Peng-Robinson 7 K too low. Raoult's law also does not show that ethanol and water form an azeotrope.

**Hydrocarbons at high pressure:** a liquid of 50 mol% propane and 50 mol% n-butane at 15 bar:

.. list-table::
   :header-rows: 1
   :widths: 40 28 32

   * - Package
     - Temperature
     - Propane in the vapour
   * - ``PengRobinson``
     - 339.3 K
     - 69.6 mol%
   * - ``SoaveRedlichKwong``
     - 339.1 K
     - 69.7 mol%
   * - ``LeeKeslerPlocker``
     - 339.5 K
     - 69.7 mol%
   * - ``GraysonStreed``
     - 339.3 K
     - 70.8 mol%
   * - ``RaoultsLaw``
     - 337.1 K
     - 76.5 mol%

Here Raoult's law predicts a much easier separation than the other models, because it takes the vapour as an ideal gas.

What the packages assume
------------------------

.. list-table::
   :header-rows: 1
   :widths: 34 22 22 22

   * - Package
     - Vapour
     - Liquid
     - Enthalpy
   * - ``RaoultsLaw``
     - Ideal gas
     - Ideal mixture
     - Ideal
   * - ``NRTL``, ``Wilson``
     - Ideal gas
     - Activity coefficients
     - Ideal
   * - ``UNIQUAC``, ``UNIFAC``
     - Ideal gas
     - Activity coefficients
     - Ideal
   * - ``PengRobinson``
     - Equation of state
     - Equation of state
     - Equation of state
   * - ``PengRobinson1978``
     - Equation of state
     - Equation of state
     - Equation of state
   * - ``SoaveRedlichKwong``
     - Equation of state
     - Equation of state
     - Equation of state
   * - ``PengRobinsonLeeKesler``
     - Peng-Robinson
     - Peng-Robinson
     - Lee-Kesler
   * - ``LeeKeslerPlocker``
     - Equation of state
     - Equation of state
     - Equation of state
   * - ``GraysonStreed``
     - Redlich-Kwong
     - Chao-Seader
     - Lee-Kesler

This has some consequences:

- The packages with an ideal vapour are only suitable for low pressure, up to a few bar.
- They do not include the heat of mixing.
- No package calculates two liquid phases. For a mixture that separates into two liquids, such as water and an oil, the results are not
  reliable.
- ``GraysonStreed`` is made for hydrocarbons, hydrogen and light gases, from about 200 K to 700 K and up to 207 bar. The package does not
  check these limits.

Interaction parameters
----------------------

Most packages need parameters for each pair of components. The library contains them for many pairs, and finds them by the CAS numbers
of the components:

.. list-table::
   :header-rows: 1
   :widths: 34 24 42

   * - Package
     - Pairs in the library
     - For other pairs
   * - ``NRTL``
     - 329
     - Warning, and the pair is treated as ideal
   * - ``Wilson``
     - 362
     - Warning, and only the volumes count
   * - ``UNIQUAC``
     - 418
     - Warning, and only the size and shape count
   * - ``PengRobinson`` (all three)
     - 187
     - No warning, ``kij_c`` = 0
   * - ``SoaveRedlichKwong``
     - 189
     - No warning, ``kij_c`` = 0
   * - ``LeeKeslerPlocker``
     - 142
     - No warning, ``kij_c`` = 1 (no interaction)

A warning looks like this. For components that are not very similar, look for parameters or use another package:

.. code-block:: text

   NRTL: no interaction parameters for Propane/Nbutane. These pairs are treated as ideal.

To use your own parameters, give them where you extend the package. They are matrices with one row and one column for each component, in
the order of ``C``:

.. code-block:: modelica

   model MS
     extends Simulator.Streams.MaterialStream;
     extends Simulator.Files.ThermodynamicPackages.NRTL(
       A_cc = {{0, -58}, {1242, 0}},
       alpha_cc = {{0, 0.294}, {0.294, 0}});
   end MS;

.. list-table::
   :header-rows: 1
   :widths: 34 40 26

   * - Package
     - Parameters
     - Unit
   * - ``NRTL``
     - ``A_cc``, ``alpha_cc``
     - cal/mol, –
   * - ``Wilson``
     - ``A_cc``
     - cal/mol
   * - ``UNIQUAC``
     - ``a``
     - cal/mol
   * - Equations of state
     - ``kij_c``
     - –

Use the same parameters in all models that extend the package.

UNIFAC
------

``UNIFAC`` needs no parameters for the components. It calculates the activity coefficients from the groups of atoms in the molecules.
These groups are not in the component database, so you must enter them. For ethanol (CH\ :sub:`3`, CH\ :sub:`2`, OH) and water
(H\ :sub:`2`\ O):

.. code-block:: modelica

   model MS
     extends Simulator.Streams.MaterialStream;
     extends Simulator.Files.ThermodynamicPackages.UNIFAC(
       Ng = 4,
       nu_cg = {{1, 1, 1, 0}, {0, 0, 0, 1}},
       R_g = {0.9011, 0.6744, 1.0, 0.92},
       Q_g = {0.848, 0.54, 1.2, 1.4},
       a_gg = {{0, 0, 986.5, 1318}, {0, 0, 986.5, 1318},
               {156.4, 156.4, 0, 353.5}, {300, 300, -229.1, 0}});
   end MS;

.. list-table::
   :header-rows: 1
   :widths: 24 76

   * - Parameter
     - Description
   * - ``Ng``
     - Number of different groups in the mixture
   * - ``nu_cg``
     - How many of each group a component has, one row for each component
   * - ``R_g``, ``Q_g``
     - Volume and surface area of each group
   * - ``a_gg``
     - Interaction parameters between the groups, K

The volumes, surface areas and interaction parameters are in the published tables of the original UNIFAC method. The example is
``Simulator.Examples.MaterialStream.UNIFAC``.

Examples
--------

``Simulator.Examples.MaterialStream`` has an example of a stream for every package. For units with other packages than Raoult's law, see
``Simulator.Examples.Distillation``, ``Flash``, ``ShortcutColumn`` and ``Absorption``.
