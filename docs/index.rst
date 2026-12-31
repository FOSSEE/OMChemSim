.. OMChemSim documentation master file.
   It must contain the root `toctree` directive.

OMChemSim Documentation
=======================

Welcome to **OMChemSim**, the OpenModelica Chemical Simulator.

OMChemSim is an open-source library of chemical process models, written in the Modelica language. You can use it in
`OpenModelica <https://openmodelica.org/>`_ to build and simulate steady-state process flowsheets, and to create binary phase
envelopes. It is developed and maintained by Prof. Kannan M. Moudgalya's research group at `FOSSEE <https://fossee.in/>`_,
IIT Bombay.

Where to start
--------------

.. list-table::
   :header-rows: 1
   :widths: 45 55

   * - If you want to
     - Go to
   * - Install OMChemSim and run a first simulation
     - :doc:`Requirements & Installation <requirements>`
   * - Find a unit operation, or build a flowsheet
     - :doc:`Unit Operations <user-guide/unit-ops>`
   * - Enter a feed
     - :doc:`Streams <user-guide/streams>`
   * - Choose a property package
     - :doc:`Property Packages <user-guide/property-packages>`
   * - Look up a component
     - :doc:`ChemSep Database <user-guide/chemsep>`
   * - Add to the library
     - :doc:`Developer Guide <developers-guide/dev-home>` and :doc:`Contribute to the Project <team/contributing>`
   * - Cite OMChemSim
     - :doc:`Publications <publications>`

What the library contains
-------------------------

- **Components:** 644 pure components with their properties, from the ChemSep database
- **Property packages:** Raoult's law, Peng-Robinson, Soave-Redlich-Kwong, Lee-Kesler-Plöcker, NRTL, Wilson, UNIQUAC, UNIFAC,
  Grayson-Streed and others
- **Unit operations:** pressure changers, mixers and splitters, heat exchangers, separators, reactors and columns
- **Examples:** at least one for every unit operation in the User Guide, and complete flowsheets
- :doc:`Binary phase envelopes <user-guide/phase-envelopes>` with seven of the property packages

The source code is on `GitHub <https://github.com/FOSSEE/OMChemSim>`_. If you find a mistake or miss something, please open an
`issue <https://github.com/FOSSEE/OMChemSim/issues>`_ there.

.. toctree::
   :hidden:
   :caption: Contents
   :name: mastertoc
   :includehidden:

   Home <self>
   Requirements & Installation <requirements>
   User Guide <user-guide/user-home>
   Developer Guide <developers-guide/dev-home>
   Publications <publications>
   License <license>
   Team <team/team>
