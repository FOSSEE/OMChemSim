# OMChemSim regression suite

Simulates every example in the library with OpenModelica and checks that the
results have not changed. Run it before and after any change to the library.

## What it does

1. For each test in `tests.json`, it writes an OpenModelica script, loads the
   Modelica Standard Library and `OMChemSim/package.mo`, and simulates the model.
2. It reads the value of **every variable** at the chosen time points (by
   default only the final time; all current examples are steady state).
3. It compares those values with `reference/<test>.json`:
   a value passes when `|new − ref| ≤ atol + rtol·max(|new|, |ref|, scale)`
   (defaults `rtol = 1e-5`, `atol = 1e-8`).
   For an element of an array variable, `scale` is the largest magnitude in
   that array (for example the total flow, for `F_p[2]`). A phase that is
   essentially absent, such as a liquid flow of 5e-6 mol/s in a 50 mol/s
   vapour stream, is therefore judged against the stream, not against its own
   round-off-sized value. Scalar vapour/liquid fractions (`xvap`, `xliq`, …)
   use `atol = 1e-6` (`atol_patterns` in `tests.json`).
   Properties of a phase that has (practically) no flow in both results —
   the composition, enthalpy, entropy, … of the vapour of a stream that is
   all liquid — are not compared: they are meaningless, and for a saturated
   stream they depend on which side of the bubble/dew-point test it lands.
   Likewise for per-component properties (`H_pc`, `S_pc`, `Cp_pc`) of a
   component that is absent from a phase.
4. A simulation that fails **without any message from the simulation
   executable** is run once more (`--retries`, default 1). On Windows this kind
   of failure is usually transient (antivirus scanning the new `.exe`, or
   memory pressure from parallel builds). Genuine solver failures always leave
   messages and are never retried. A test that passes on the retry shows
   `PASS` with a note.

| Status | Meaning |
|---|---|
| `PASS` | Simulated, and every reference value matches |
| `FAIL` | Did not simulate, a value differs, a key variable is missing, or there is no reference |
| `XFAIL` | A known failure (`"expect": "fail"` in `tests.json`) that still fails |
| `XPASS` | A known failure that now simulates: remove `"expect": "fail"` and create its reference |
| `UPDATED` | `--update` mode: a reference was written |

**Key variables** are the stream-level results (`T`, `P`, `F_p[]`, `x_pc[]`,
`H_p[]`, `S_p[]`, `F_pc[]`, `xvap`, `Q`, …) of top-level components, plus all
top-level variables. If one of these disappears, the test fails. Any other
variable that disappears or appears (for example after renaming internals of
a unit) is only reported as a note, so internal refactoring does not break the
suite as long as the stream results stay the same.

## Requirements

- OpenModelica (`omc`) and Modelica Standard Library 4.0.0.
- Python 3.8 or newer. Only the standard library is used.

`omc` is taken from `--omc`, else `$OPENMODELICAHOME/bin/omc`, else `omc` on
`PATH`. The references were created with **OpenModelica 1.27.2 and MSL 4.0.0**.
Other versions can give slightly different numbers; the runner prints a note
when your `omc` version differs from the one that made the references.

## Usage

Run from anywhere; paths are resolved from the script location.

```bash
# Compare the current library with the references
python Tests/regression/regression.py

# Only some tests (regex on test name or model name)
python Tests/regression/regression.py --filter "Distillation|Flash"

# Write reports
python Tests/regression/regression.py --report report.md --junit junit.xml

# After an INTENDED change of results: regenerate the affected references,
# check the diff of reference/*.json, and commit it together with the change
python Tests/regression/regression.py --update --filter PFR

# List tests without running them
python Tests/regression/regression.py --list
```

Other options: `--jobs N` (parallel simulations, default up to 4), `--retries N`, `--keep`
(keep generated C code and result files in `_build/`), `--msl VERSION`,
`--strict-xpass` (treat `XPASS` as failure), `--shard K/N` (split the selected tests into `N`
parts that take about the same time, and run part `K`; used on GitHub, see below).

Most of the time goes into compiling the generated C code, not into the simulations. To
compile faster, turn off the compiler's optimisation (it is `-Os` by default) for the run:

```bash
# Linux, WSL, macOS
MAKEFLAGS="OMC_CFLAGS_OPTIMIZATION=-O0" python Tests/regression/regression.py
```

On Windows, `--jobs 2` is usually more reliable than 4, and adding
`Tests\regression\_build` to the antivirus exclusions avoids most transient
failures and speeds up the run. Use the OpenModelica installation's `omc.exe`
(`--omc "C:/Program Files/OpenModelica1.27.2-64bit/bin/omc.exe"`, or let it be
found through `OPENMODELICAHOME`).

Build files go to `Tests/regression/_build/` (add it to `.gitignore`). Each test
keeps `run.mos` and `omc.log` there. When a simulation fails, the whole build
folder is kept, and the error lines from the simulation's own log
(`<model>.log`) are printed at the end of the run and written to the report.

## Adding a test

Add an entry to `tests` in `tests.json`, then create its reference:

```json
{"name": "Examples.MyUnit.MySimulation", "model": "OMChemSim.Examples.MyUnit.MySimulation"}
```

```bash
python Tests/regression/regression.py --update --filter MyUnit
```

Any field in `defaults` can be overridden per test:

| Field | Use |
|---|---|
| `files` | extra `.mo` files to load (paths relative to the repository) |
| `stopTime`, `numberOfIntervals`, `tolerance`, `simflags` | simulation settings |
| `times` | time points to compare, e.g. `["end"]` or `[0, 10, 50, "end"]` for dynamic models |
| `rtol`, `atol` | comparison tolerances |
| `atol_patterns` | `{regex: atol}` overrides of `atol` for matching variables |
| `zero_phase_tol` | phase-flow fraction below which a phase counts as absent (default `1e-6`; `0` disables the rule) |
| `zero_phase_vars`, `absent_component_vars` | which phase / per-component properties the absent-phase rule applies to |
| `array_relative` | `false` to compare array elements against their own size only |
| `ignore` | regexes of variables to leave out of the comparison |
| `key_patterns` | regexes of variables that must not disappear |
| `expect`, `reason` | `"fail"` for a known failure, and why |
| `timeout` | seconds before the run is stopped |

## Workflow for library changes

1. Run the suite on the unchanged library. Everything should be `PASS` or `XFAIL`.
2. Make the change.
3. Run the suite again.
   - A refactoring should leave every test `PASS`.
   - A bug fix changes some numbers on purpose: check that only the expected
     tests fail and that the differences are in the expected direction, then
     run `--update` for those tests and commit the new references with the fix.
4. When a known failure is fixed, the test shows `XPASS`: remove its
   `"expect": "fail"` and create its reference.

## Known failures

None at present. The failures that the suite started with (the Absorption example, the
Compressor and Expander examples and three sample flowsheets) have been fixed. When a new
known failure is added, list it here with its reason.

Some tests are *meant* to fail and always show `XFAIL`: the `Misspelt...` tests (and a few
others, such as `ReactorPhaseChecks.EquilibriumMixturePhase`) give a unit operation an option
it must reject, and check that OpenModelica refuses to build the model. They prove that the
asserts guarding the options are in place. Their `"reason"` in `tests.json` says what each
one checks. CI runs with `--strict-xpass`, so if one of them ever builds (an assert was
removed or weakened), the run fails.

On GitHub Actions, each failing test is also written as an annotation, so the
failures and their largest differences appear on the run page and in pull
requests without opening the log.

## Continuous integration

Two GitHub Actions workflows in `.github/workflows/` use OpenModelica 1.27.2 and
MSL 4.0.0 from conda-forge, the versions the references were made with.

- **`regression.yml`** runs the whole suite on every push to `master` and on
  every pull request (and by hand from the Actions tab).
  - The suite is split over four machines (`--shard`), and the C code is compiled
    without optimisation. Each part writes its Markdown report to the run's summary
    and uploads its reports and `omc.log` files as the artifact `regression-part-K`.
  - The job `regression` gives the overall result: it passes only if all parts pass.
    It also makes the data of the README badges.
  - Pushes and pull requests that only change documentation (`docs/`, `*.md`) do not
    start it.
  - A new push cancels the unfinished run of the previous push to the same branch or
    pull request. A cancelled run does not update the badges.
- **`update-references.yml`** is run by hand (Actions → *Update regression
  references* → *Run workflow*, choose the branch, give a test filter). It
  regenerates the references of the matching tests and commits them to that
  branch. It refuses to run on the default branch: references there change
  only through pull requests. Commits made by a workflow do not start other
  workflows, so re-run the regression check on the pull request afterwards.

Making references on a different OpenModelica version or platform (for
example 1.26.1 on Windows) can store different numbers; use this workflow, or
Linux/WSL with 1.27.2, to create references.
