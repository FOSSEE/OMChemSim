User Guide
==========

This guide explains the parts of a simulation, with a complete example for every unit operation. All examples are built in OMEdit,
the graphical editor of OpenModelica. If you have not installed OMChemSim yet, start with
:doc:`Requirements & Installation <../requirements>`.

A simulation always has the same steps:

1. Choose the **components** from the :doc:`ChemSep Database <chemsep>`.
2. Choose a **property package**, and combine it with the material stream (see :doc:`Property Packages <property-packages>`
   and :doc:`Streams <streams>`).
3. Add the streams and the **unit operations**, and connect them (see :doc:`Unit Operations <unit-ops>`).
4. Enter the **feed conditions** and the **specifications** of the units.
5. **Simulate**, and read the results.

All models are steady-state. Every variable therefore has the same value at all times, and you can read the results at any of them.

The flow, composition and other results of a stream are explained in :ref:`streams`. Unless stated otherwise, all values are in SI
units: K, Pa, mol/s and W.

.. toctree::
   :hidden:
   :includehidden:

   ChemSep Database <chemsep>
   Streams <streams>
   Property Packages <property-packages>
   Unit Operations <unit-ops>
   Binary Phase Envelopes <phase-envelopes>
