Thanks for considering to contribute to the OMChemSim Simulator.

Contributing can be done by either filing an issue or by contributing code.

When filing an issue, please include all information necessary to reproduce, and state what package is affected.

The workflow for contributing code depends on whether you are a collaborator with push rights, or an outside collaborator.

The [workflow for outside collaborators](https://guides.github.com/activities/forking/) is usually as follows:

1. Fork the repository to your account by [using the `Fork` button](https://help.github.com/articles/fork-a-repo/).
2. Clone the forked repository to your computer.
3. Create a new topic branch and give it a meaningful name, like, e.g., `issue22-fix-formula`.
4. Do your code changes and commit them, one change per commit. Single commits can be copied to other branches. Multiple commits can be squashed into one, but splitting is difficult.
5. Once you are done, push your branch to your fork.
6. Go to the upstream OMChemSim repository and submit a [Pull Request](https://help.github.com/articles/about-pull-requests/) (PR).
   * If the PR is related to a certain issue, reference it by its number like this: #22.
   * Once a pull request is opened, you can discuss and [review](https://help.github.com/articles/about-pull-request-reviews/) the potential changes with collaborators and add follow-up commits before the changes are merged into the repository.
7. Update your branch with the requested changes. If necessary, merge the latest master into your branch and solve all merge conflicts in your branch.

Before you open the pull request, please run the regression tests of the models you changed, see [`Tests/regression/README.md`](Tests/regression/README.md).
The conventions for names, options, tests and documentation are in the [Developer Guide](https://omchemsim.readthedocs.io/en/latest/developers-guide/dev-home.html).
