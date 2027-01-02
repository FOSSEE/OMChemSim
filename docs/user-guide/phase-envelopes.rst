.. _phase-envelopes:

Binary Phase Envelopes
======================

A phase envelope shows the bubble and dew points of a mixture of two components for all compositions. Use it to check a
:ref:`property package <property-packages>`, or to see whether two components can be separated by distillation.

The package ``OMChemSim.BinaryPhaseEnvelope`` contains one package for each of these models:

.. list-table::
   :header-rows: 1
   :widths: 45 55

   * - Package
     - Example mixture
   * - ``PR``, ``SRK``, ``LKP``
     - Ethane and propane
   * - ``NRTL``, ``Wilson``
     - Ethanol and water
   * - ``UNIQUAC``
     - Water and ethanol
   * - ``UNIFAC``
     - Methyl ethyl ketone and acetic acid

Each of them has two diagrams:

- ``Txy``: temperatures at constant pressure
- ``Pxy``: pressures at constant temperature

They are complete examples, and can be simulated directly.

The results are arrays, with one element for each point:

.. list-table::
   :header-rows: 1
   :widths: 26 74

   * - Variable
     - Meaning
   * - ``x1``
     - Mole fraction of the first component in the liquid
   * - ``y1``
     - Mole fraction of the first component in the vapour
   * - ``Tbubl``, ``Tdew``
     - Bubble temperature of ``x1`` and dew temperature of ``y1`` (``Txy``)
   * - ``Pbubl``, ``Pdew``
     - Bubble pressure of ``x1`` and dew pressure of ``y1`` (``Pxy``)

Both temperatures of a point are equal, because this liquid and this vapour are in equilibrium with each other.

An envelope for your own mixture
--------------------------------

This example calculates the envelope of acetone and methanol at 101325 Pa with NRTL.

1. Create this model:

   .. code-block:: modelica

      model AcetoneMethanol
        import data = OMChemSim.Files.ChemsepDatabase;
        parameter data.Acetone acet;
        parameter data.Methanol meth;
        extends OMChemSim.BinaryPhaseEnvelope.NRTL.Txy(
          C = {acet, meth}, P = 101325);
      end AcetoneMethanol;

2. Click on **Simulate**.

3. In the **Plotting** perspective, click on **New Array Parametric Plot Window**.

4. In the **Variables Browser**, plot the bubble curve: hold the Shift key and tick ``x1`` for the horizontal axis. Release the key and
   tick ``Tbubl`` for the vertical axis.

5. Plot the dew curve in the same way: hold the Shift key and tick ``y1``, then tick ``Tdew`` without it.

The diagram should look like this:

.. image:: ../images/envelope-acetone-methanol.png
   :alt: Bubble and dew curve of acetone and methanol at 101325 Pa, which meet at the azeotrope
   :width: 600px

Below the bubble curve, the mixture is liquid, and above the dew curve it is vapour. Between them, both phases exist. The curves meet at
79 mol% acetone and 328.5 K. This is an azeotrope: here liquid and vapour have the same composition, and an ordinary distillation cannot
go beyond it.

For other models and diagrams:

- The components are given in ``C``, but in ``UNIQUAC`` and ``UNIFAC`` in ``comp``.
- For a ``Pxy`` diagram, give the temperature ``T`` instead of the pressure ``P``.
- ``UNIFAC`` also needs the groups of the components, in ``V``, ``R``, ``Q`` and ``a``.
- Do not name your components ``eth``, ``wat`` or ``prop``, because the examples already use these names. In ``UNIFAC``, this also
  applies to ``meth``.
- Above the critical temperature or pressure of a component, the curves do not cover all compositions, and the simulation can fail.
