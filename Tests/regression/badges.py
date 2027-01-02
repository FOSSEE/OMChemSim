#!/usr/bin/env python3
"""Make README badge data from a regression run.

Writes one shields.io "endpoint" JSON file per badge:

  tests.json         PASS count, and failures or known failures (XFAIL)
  coverage.json      share of unit operations simulated by at least one passing test
  openmodelica.json  OpenModelica version used for the run
  msl.json           Modelica Standard Library version (from tests.json)

A unit operation counts as covered when the source file of a passing test
refers to it as OMChemSim.UnitOperations.<Name>. All unit operations are the
entries of OMChemSim/UnitOperations (files and sub-packages).

Usage:
  python Tests/regression/badges.py --junit regression-junit.xml \
      --omc-version "$(omc --version)" --out badges

When the suite was run in parts (regression.py --shard), give the JUnit file of
every part after --junit.
"""

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
UNITOP_RE = re.compile(r"OMChemSim\.UnitOperations\.([A-Za-z_]\w*)")


def badge(label, message, color):
    return {"schemaVersion": 1, "label": label, "message": message, "color": color}


def read_junit(path):
    """Return {test name: PASS | FAIL | XFAIL | XPASS}."""
    status = {}
    for case in ET.parse(path).getroot().iter("testcase"):
        if case.find("failure") is not None:
            status[case.get("name")] = "FAIL"
        elif (skipped := case.find("skipped")) is not None:
            status[case.get("name")] = "XPASS" if skipped.get("message", "").startswith("XPASS") else "XFAIL"
        else:
            status[case.get("name")] = "PASS"
    return status


def source_files(test):
    """Source files of a test: its extra files, plus the file that holds its model."""
    files = [REPO / f for f in test.get("files", [])]
    path = REPO
    for part in test["model"].split("."):
        if (path / part).is_dir():
            path = path / part
        elif (path / f"{part}.mo").is_file():
            files.append(path / f"{part}.mo")
            break
        else:
            break
    return files


def all_unit_operations():
    names = set()
    for p in (REPO / "OMChemSim" / "UnitOperations").iterdir():
        if p.is_dir():
            names.add(p.name)
        elif p.suffix == ".mo" and p.stem != "package":
            names.add(p.stem)
    return names


def coverage_color(pct):
    for limit, color in ((90, "brightgreen"), (75, "green"), (60, "yellow"), (40, "orange")):
        if pct >= limit:
            return color
    return "red"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--junit", type=Path, required=True, nargs="+",
                    help="JUnit XML written by regression.py --junit (one file per part)")
    ap.add_argument("--config", type=Path, default=HERE / "tests.json")
    ap.add_argument("--omc-version", default="", help='output of "omc --version"')
    ap.add_argument("--out", type=Path, required=True, help="folder for the badge JSON files")
    ap.add_argument("--verbose", action="store_true", help="list covered and uncovered unit operations")
    args = ap.parse_args(argv)

    config = json.loads(args.config.read_text(encoding="utf-8"))
    args.out.mkdir(parents=True, exist_ok=True)

    def write(name, data):
        (args.out / name).write_text(json.dumps(data) + "\n", encoding="utf-8")

    # Versions
    m = re.search(r"\d+\.\d+\.\d+", args.omc_version)
    write("openmodelica.json", badge("OpenModelica", m.group(0) if m else "unknown", "e65100"))
    write("msl.json", badge("MSL", config["defaults"]["msl"], "blue"))

    # Tests
    missing = [p for p in args.junit if not p.is_file()]
    if missing:
        write("tests.json", badge("Tests", "did not run", "red"))
        write("coverage.json", badge("Model coverage", "unknown", "lightgrey"))
        print(f"No JUnit report at {', '.join(map(str, missing))}; wrote error badges.")
        return 0
    status = {}
    for p in args.junit:
        status.update(read_junit(p))
    n = {s: sum(v == s for v in status.values()) for s in ("PASS", "FAIL", "XFAIL", "XPASS")}
    known = n["XFAIL"] + n["XPASS"]
    msg = f"{n['PASS']}/{n['PASS'] + n['FAIL']} passed"
    if known:
        msg += f" ({known} known failures)"
    write("tests.json", badge("Tests", msg, "red" if n["FAIL"] else "brightgreen"))

    # Unit-operation coverage
    all_ops = all_unit_operations()
    covered = set()
    for test in config["tests"]:
        if status.get(test["name"]) != "PASS":
            continue
        for f in source_files(test):
            if f.is_file():
                covered |= set(UNITOP_RE.findall(f.read_text(encoding="utf-8", errors="replace")))
    covered &= all_ops
    pct = round(100 * len(covered) / len(all_ops)) if all_ops else 0
    write("coverage.json", badge("Model coverage", f"{pct}%", coverage_color(pct)))

    print(f"Tests: {msg}")
    print(f"Unit operations covered: {len(covered)}/{len(all_ops)} ({pct}%)")
    if args.verbose or len(covered) < len(all_ops):
        print("Not covered: " + ", ".join(sorted(all_ops - covered)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
