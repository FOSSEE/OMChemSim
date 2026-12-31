.. _contributing:

Contribute to the Project
=========================

Contributions of all kinds are welcome: reports of mistakes, ideas, corrections, new models, examples and documentation.

Reporting a mistake or an idea
------------------------------

Open an issue on `GitHub <https://github.com/FOSSEE/OMChemSim/issues>`_. For a mistake, please give:

- the model, or a small example that shows the problem
- the message of OpenModelica, or the result and what you expected
- the versions of OpenModelica and OMChemSim

Please also open an issue before you start with a larger change or a new model, so that it can be discussed first.

Contributing code or documentation
----------------------------------

1. Create an account on GitHub, and fork the
   `OMChemSim repository <https://github.com/FOSSEE/OMChemSim>`_ with the button **Fork**.
2. Clone your fork, and create a branch with a meaningful name:

   .. code-block:: bash

      git clone https://github.com/<your-name>/OMChemSim.git
      cd OMChemSim
      git checkout -b issue22-fix-formula

3. Make your changes, and commit them with one change per commit. The :ref:`developer-guide` explains the conventions.
4. Run the tests of the models you changed, as described in the :ref:`developer-guide`.
5. Push the branch to your fork, and open a **pull request** on GitHub. If it belongs to an issue, mention its number, such as #22.

GitHub then runs all tests and builds the documentation. The team reviews your changes, and may ask you for corrections. Push these
to the same branch, and the pull request is updated.

What a pull request should contain
----------------------------------

.. list-table::
   :header-rows: 1
   :widths: 40 60

   * - Kind of change
     - Also include
   * - Correction of a mistake
     - A test that failed before, if possible
   * - New model
     - An example with a test, and a section in the User Guide
   * - New option of a model
     - A default that keeps the old results, and a test
   * - Change of results on purpose
     - The reason, and the updated references of the tests
   * - Documentation
     - Nothing else, if it builds without warnings

Changes to the structure of the library, such as moving or renaming models, should always be discussed with the team first.

Learning reStructuredText
-------------------------

The documentation is built with Sphinx and hosted on `Read the Docs <https://about.readthedocs.com/>`_. The
`introduction to reStructuredText <https://www.sphinx-doc.org/en/master/usage/restructuredtext/basics.html>`_ of Sphinx explains how
to write it.
