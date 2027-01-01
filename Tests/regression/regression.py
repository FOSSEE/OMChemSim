#!/usr/bin/env python3
"""
OMChemSim regression suite.

Simulates every model listed in tests.json with OpenModelica, extracts the
values of all variables at the chosen time points, and compares them with
stored reference results in reference/<test>.json.

Typical use
-----------
  # compare the current library against the stored references
  python regression.py

  # (re)create references after an intended change, for some tests only
  python regression.py --update --filter Distillation

  # only list what would run
  python regression.py --list

  # run part 2 of 4 (to share the suite between several machines)
  python regression.py --shard 2/4

Exit code is 0 when no test FAILs, 1 otherwise.

Only the Python standard library is used (Python >= 3.8).
"""

import argparse
import concurrent.futures as cf
import csv
import datetime as _dt
import json
import math
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path
from xml.sax.saxutils import escape as xml_escape

HERE = Path(__file__).resolve().parent
DEFAULT_REPO = HERE.parents[1]          # <repo>/Tests/regression/regression.py
DEFAULT_CONFIG = HERE / "tests.json"
DEFAULT_REFDIR = HERE / "reference"

csv.field_size_limit(min(sys.maxsize, 2**31 - 1))


# --------------------------------------------------------------------------- #
# Configuration
# --------------------------------------------------------------------------- #
def load_config(path):
    with open(path, encoding="utf-8") as fh:
        cfg = json.load(fh)
    defaults = cfg.get("defaults", {})
    tests = []
    seen = set()
    for t in cfg["tests"]:
        merged = dict(defaults)
        merged.update(t)
        merged.setdefault("name", t["model"].split(".")[-1])
        merged.setdefault("expect", "pass")
        merged.setdefault("files", [])
        merged.setdefault("ignore", [])
        if merged["name"] in seen:
            raise SystemExit(f"Duplicate test name in {path}: {merged['name']}")
        seen.add(merged["name"])
        tests.append(merged)
    return cfg, tests


def omc_version(omc):
    try:
        out = subprocess.run([omc, "--version"], capture_output=True, text=True, timeout=60)
        return out.stdout.strip() or out.stderr.strip()
    except Exception as exc:  # noqa: BLE001
        return f"unknown ({exc})"


# --------------------------------------------------------------------------- #
# Sharing the work
# --------------------------------------------------------------------------- #
def weight(test, refdir):
    """Rough cost of a test, in bytes of its reference file.

    Nearly all the time goes into compiling the generated C code, which grows
    with the number of variables, and so does the reference file. The constant
    stands for the fixed cost of a test (and for tests without a reference).
    """
    p = refdir / f"{test['name']}.json"
    return 20000 + (p.stat().st_size if p.is_file() else 0)


def parse_shard(text):
    m = re.fullmatch(r"(\d+)/(\d+)", text)
    if not m or not 1 <= int(m.group(1)) <= int(m.group(2)):
        raise argparse.ArgumentTypeError(f"'{text}' is not of the form K/N with 1 <= K <= N, e.g. 2/4")
    return int(m.group(1)), int(m.group(2))


def select_shard(tests, shard, refdir):
    """Tests of part K of N. Every test is in exactly one part, and the parts
    take about the same time: the largest tests are dealt out first, each to
    the part with the least work so far."""
    k, n = shard
    load = [0] * n
    part = {}
    for t in sorted(tests, key=lambda t: (-weight(t, refdir), t["name"])):
        i = load.index(min(load))
        load[i] += weight(t, refdir)
        part[t["name"]] = i
    return [t for t in tests if part[t["name"]] == k - 1]


# --------------------------------------------------------------------------- #
# Running one simulation
# --------------------------------------------------------------------------- #
def mos_path(p):
    """Path as a Modelica string literal (forward slashes work on Windows too)."""
    return Path(p).resolve().as_posix().replace('"', '\\"')


def write_script(test, repo, workdir, msl_version):
    lines = [f'loadModel(Modelica, {{"{msl_version}"}}); getErrorString();']
    lines.append(f'loadFile("{mos_path(repo / test["library"])}"); getErrorString();')
    for f in test["files"]:
        lines.append(f'loadFile("{mos_path(repo / f)}"); getErrorString();')
    sim_args = [
        f'stopTime={test["stopTime"]}',
        f'numberOfIntervals={test["numberOfIntervals"]}',
        'outputFormat="csv"',
    ]
    if test.get("tolerance"):
        sim_args.append(f'tolerance={test["tolerance"]}')
    if test.get("simflags"):
        sim_args.append(f'simflags="{test["simflags"]}"')
    # The SimulationResult record is printed to stdout and parsed afterwards
    # (OpenModelica 1.27 does not allow res.messages inside script expressions).
    lines.append(f'simulate({test["model"]}, {", ".join(sim_args)});')
    lines.append('print("@@ERRORS@@\\n");')
    lines.append('getErrorString();')
    lines.append('print("@@END@@\\n");')
    script = workdir / "run.mos"
    script.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return script


def run_process(cmd, cwd, timeout):
    """Run cmd; on timeout kill the whole process tree (omc + simulation exe)."""
    kwargs = dict(cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if os.name == "posix":
        kwargs["start_new_session"] = True
    else:
        kwargs["creationflags"] = subprocess.CREATE_NEW_PROCESS_GROUP  # type: ignore[attr-defined]
    proc = subprocess.Popen(cmd, **kwargs)
    try:
        out, _ = proc.communicate(timeout=timeout)
        return out, False
    except subprocess.TimeoutExpired:
        if os.name == "posix":
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        else:
            subprocess.run(["taskkill", "/F", "/T", "/PID", str(proc.pid)], capture_output=True)
        out, _ = proc.communicate()
        return out or "", True


def between(text, start, end="@@END@@"):
    i = text.find(start)
    if i < 0:
        return ""
    j = text.find(end, i + len(start))
    return text[i + len(start): j if j >= 0 else None].strip()


def read_csv(path):
    with open(path, newline="", encoding="utf-8", errors="replace") as fh:
        rows = list(csv.reader(fh))
    header, data = rows[0], rows[1:]
    return header, [[_to_float(x) for x in r] for r in data if r]


def _to_float(x):
    try:
        return float(x)
    except ValueError:
        return float("nan")


def pick_rows(header, data, times):
    """Return {label: row} for requested time points ('end' or a number)."""
    ti = header.index("time")
    out = {}
    for t in times:
        if t == "end":
            out["end"] = data[-1]
        else:
            t = float(t)
            row = next((r for r in data if r[ti] >= t - 1e-12), data[-1])
            out[repr(t)] = row
    return out


def keep_variable(name, ignore_res):
    if name == "time" or name.startswith("der(") or "$" in name:
        return False
    return not any(r.search(name) for r in ignore_res)


def simulate(test, repo, root_workdir, omc, msl_version, keep, retries=1):
    """Simulate, retrying when the executable failed without any message.

    A failure with no output from the simulation executable is typical of
    transient problems on Windows (antivirus scanning the new .exe, memory
    pressure from parallel builds). Genuine solver failures always leave
    messages and are never retried.
    """
    attempts = []
    for attempt in range(retries + 1):
        result = simulate_once(test, repo, root_workdir, omc, msl_version, keep)
        attempts.append(result)
        if result["sim_ok"] or not result.get("silent"):
            break
    result["elapsed"] = sum(r["elapsed"] for r in attempts)
    if len(attempts) > 1:
        outcome = "passed" if result["sim_ok"] else "failed again"
        result["retry_note"] = (f"{outcome} on attempt {len(attempts)} "
                                f"(earlier attempt: executable failed without messages)")
    return result


def simulate_once(test, repo, root_workdir, omc, msl_version, keep):
    name = test["name"]
    workdir = root_workdir / re.sub(r"[^A-Za-z0-9_.-]", "_", name)
    if workdir.exists():
        shutil.rmtree(workdir)
    workdir.mkdir(parents=True)
    script = write_script(test, repo, workdir, msl_version)
    t0 = time.time()
    out, timed_out = run_process([omc, str(script)], workdir, test["timeout"])
    elapsed = time.time() - t0
    (workdir / "omc.log").write_text(out, encoding="utf-8")

    result = {"name": name, "elapsed": elapsed, "workdir": str(workdir), "values": None,
              "sim_ok": False, "error": ""}
    if timed_out:
        result["error"] = f"timed out after {test['timeout']} s"
        return result
    m = re.search(r'messages = "(.*?)",\s*\n\s*time', out, re.S) or re.search(r'messages = "(.*?)"\s*\nend SimulationResult', out, re.S)
    messages = m.group(1) if m else ""
    errors = between(out, "@@ERRORS@@")
    m = re.search(r'resultFile = "(.*?)"', out)
    resfile = m.group(1) if m else ""
    ok = bool("The simulation finished successfully" in messages and resfile and Path(resfile).is_file())
    if not ok:
        # The simulation executable writes its own messages to <model>.log.
        # On some platforms (notably Windows) they are not copied into
        # res.messages, so read the file directly. The build folder is kept.
        simlog = workdir / f"{test['model']}.log"
        simtext = ""
        if simlog.is_file():
            simtext = simlog.read_text(encoding="utf-8", errors="replace")
        detail = "\n".join(x for x in (messages, simtext, errors) if x.strip()) or out[-2000:]
        lines = [l for l in detail.splitlines() if l.strip()]

        def rank(l):
            if re.search(r"-->|assertion has been violated|Model error|Error:|timed out|Failed to build", l):
                return 0          # the actual reason
            if "Simulation execution failed" in l:
                return 1
            if re.search(r"is inf or nan|\| debug|For more information", l):
                return 3          # routine solver noise, also present in passing runs
            if re.search(r"error|failed|assert|terminated", l, re.I):
                return 2
            return 4

        ranked = sorted((rank(l), i, l) for i, l in enumerate(lines))
        important = [l for r_, i, l in ranked if r_ < 4] or lines
        seen, uniq = set(), []
        for l in important:
            l = re.sub(r"^\|\s*\|\s*\|\s*\|\s*", "", l).replace('\\"', '"').rstrip()
            if l not in seen:
                seen.add(l)
                uniq.append(l)
        msg = "\n".join(uniq[:10])[:2000]
        if not simtext.strip() and "Simulation execution failed" in messages:
            result["silent"] = True
            msg += (f"\n(no messages from the simulation executable; build files kept in {workdir} -"
                    f" run the executable there by hand to see the error)")
        result["error"] = msg
        return result

    header, data = read_csv(resfile)
    ignore_res = [re.compile(p) for p in test["ignore"]]
    rows = pick_rows(header, data, test["times"])
    values = {}
    for label, row in rows.items():
        for h, v in zip(header, row):
            if keep_variable(h, ignore_res):
                values.setdefault(h, {})[label] = v
    result["values"] = values
    result["sim_ok"] = True
    if not keep:
        for p in workdir.iterdir():
            if p.name not in ("omc.log", "run.mos"):
                if p.is_dir():
                    shutil.rmtree(p, ignore_errors=True)
                else:
                    p.unlink(missing_ok=True)
    return result


# --------------------------------------------------------------------------- #
# References and comparison
# --------------------------------------------------------------------------- #
def fmt(v):
    if isinstance(v, str):
        return v
    if math.isnan(v):
        return "nan"
    if math.isinf(v):
        return "inf" if v > 0 else "-inf"
    return float(f"{v:.12g}")


def unfmt(v):
    return float(v) if isinstance(v, str) else v


def write_reference(test, result, refdir, env):
    refdir.mkdir(parents=True, exist_ok=True)
    payload = {
        "test": test["name"],
        "model": test["model"],
        "created": _dt.datetime.now().isoformat(timespec="seconds"),
        "omc": env["omc"],
        "msl": env["msl"],
        "times": test["times"],
        "values": {k: {lab: fmt(x) for lab, x in sorted(v.items())}
                   for k, v in sorted(result["values"].items())},
    }
    with open(refdir / f"{test['name']}.json", "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=1, sort_keys=False)
        fh.write("\n")


def load_reference(test, refdir):
    p = refdir / f"{test['name']}.json"
    if not p.is_file():
        return None
    with open(p, encoding="utf-8") as fh:
        return json.load(fh)


def close(a, b, rtol, atol, scale=0.0):
    """|a-b| <= atol + rtol*max(|a|, |b|, scale).

    'scale' is the largest magnitude in the same array variable (see
    array_scales), so a vanishing element - e.g. the liquid flow of a stream
    that is all vapour - is judged against the size of the whole array and
    not against its own round-off-sized value.
    """
    if math.isnan(a) or math.isnan(b):
        return math.isnan(a) and math.isnan(b)
    if math.isinf(a) or math.isinf(b):
        return a == b
    return abs(a - b) <= atol + rtol * max(abs(a), abs(b), scale)


_INDEX = re.compile(r"\[[^\]]*\]$")


def array_scales(values):
    """Largest finite magnitude of each array variable, keyed by name without index."""
    scales = {}
    for var, series in values.items():
        if not _INDEX.search(var):
            continue
        base = _INDEX.sub("", var)
        for v in series.values():
            v = unfmt(v)
            if math.isfinite(v):
                scales[base] = max(scales.get(base, 0.0), abs(v))
    return scales


def atol_for(var, default, patterns):
    for rx, value in patterns:
        if rx.search(var):
            return value
    return default


DEFAULT_PHASE_VARS = ["x_pc", "xm_pc", "H_p", "S_p", "Cp_p", "H_pc", "S_pc", "Cp_pc",
                      "Hres_p", "Sres_p", "Cpres_p", "MW_p"]


def phase_fraction(values, prefix, phase, label):
    """Fraction of the total flow in liquid (phase 2) or vapour (phase 3) of the
    stream/connector 'prefix', or None if it cannot be determined."""
    fp, f1 = values.get(f"{prefix}F_p[{phase}]"), values.get(f"{prefix}F_p[1]")
    if fp is not None and f1 is not None and label in fp and label in f1:
        total = abs(unfmt(f1[label]))
        return abs(unfmt(fp[label])) / total if total > 0 else None
    xv = values.get(f"{prefix}xvap")
    if xv is not None and label in xv:
        x = unfmt(xv[label])
        return abs(x) if phase == 3 else abs(1.0 - x)
    return None


def zero_phase_skipper(test, refvals, newvals):
    """Return a function telling whether a value belongs to a phase that has
    (practically) no flow in BOTH the reference and the new result.

    The composition, enthalpy, entropy, ... of an absent phase are meaningless:
    for a saturated stream they depend on which side of the bubble/dew-point
    test it lands, i.e. on the last digit of rounding."""
    tol = float(test.get("zero_phase_tol", 1e-6))
    names = test.get("zero_phase_vars", DEFAULT_PHASE_VARS)
    if tol <= 0 or not names:
        return lambda var, label: False
    rx = re.compile(r"^(?:(.*)\.)?(" + "|".join(map(re.escape, names)) + r")\[(\d+)(?:,[^\]]*)?\]$")

    comp_names = test.get("absent_component_vars", ["H_pc", "S_pc", "Cp_pc"])
    rxc = re.compile(r"^(?:(.*)\.)?(" + "|".join(map(re.escape, comp_names)) + r")\[(\d+),(\d+)\]$") \
        if comp_names else None

    def tiny(values, name, label):
        v = values.get(name)
        if v is None or label not in v:
            return None
        return abs(unfmt(v[label])) <= tol

    def skip(var, label):
        m = rx.match(var)
        if m and m.group(3) in ("2", "3"):
            prefix = (m.group(1) + ".") if m.group(1) else ""
            phase = int(m.group(3))
            fr = phase_fraction(refvals, prefix, phase, label)
            fn = phase_fraction(newvals, prefix, phase, label)
            if fr is not None and fn is not None and fr <= tol and fn <= tol:
                return True
        # Per-component property of a component that is absent from that phase
        # (e.g. the -R ln(x) entropy term of a component with x = 0).
        m = rxc.match(var) if rxc else None
        if m:
            prefix = (m.group(1) + ".") if m.group(1) else ""
            xname = f"{prefix}x_pc[{m.group(3)},{m.group(4)}]"
            return bool(tiny(refvals, xname, label)) and bool(tiny(newvals, xname, label))
        return False
    return skip


def compare(test, result, ref):
    key_res = [re.compile(p) for p in test["key_patterns"]]
    ignore_res = [re.compile(p) for p in test["ignore"]]
    rtol, atol = test["rtol"], test["atol"]
    atol_pats = [(re.compile(p), float(v)) for p, v in test.get("atol_patterns", {}).items()]
    refvals = {k: v for k, v in ref["values"].items() if keep_variable(k, ignore_res)}
    newvals = result["values"]
    scales = array_scales(refvals) if test.get("array_relative", True) else {}
    absent_phase = zero_phase_skipper(test, refvals, newvals)
    deviations, missing_key, missing_other = [], [], []
    n_absent = 0
    for var, series in refvals.items():
        if var not in newvals:
            (missing_key if any(r.search(var) for r in key_res) else missing_other).append(var)
            continue
        for label, rv in series.items():
            rv = unfmt(rv)
            nv = newvals[var].get(label)
            if nv is None:
                missing_other.append(f"{var}@{label}")
                continue
            if absent_phase(var, label):
                n_absent += 1
                continue
            scale = scales.get(_INDEX.sub("", var), 0.0) if _INDEX.search(var) else 0.0
            if not close(rv, nv, rtol, atol_for(var, atol, atol_pats), scale):
                denom = max(abs(rv), abs(nv), 1e-300)
                rel = abs(rv - nv) / denom if all(map(math.isfinite, (rv, nv))) else float("inf")
                deviations.append({"var": var, "time": label, "ref": rv, "new": nv, "rel": rel,
                                   "key": any(r.search(var) for r in key_res)})
    new_vars = sorted(set(newvals) - set(refvals))
    deviations.sort(key=lambda d: (not d["key"], -d["rel"]))
    return {"deviations": deviations, "missing_key": sorted(missing_key),
            "missing_other": sorted(missing_other), "new_vars": new_vars,
            "n_absent_phase": n_absent,
            "n_compared": sum(len(v) for k, v in refvals.items() if k in newvals)}


# --------------------------------------------------------------------------- #
# Reporting
# --------------------------------------------------------------------------- #
def classify(test, result, cmp_, update):
    expect_fail = test["expect"] == "fail"
    status, detail = _classify(test, result, cmp_, update, expect_fail)
    if result.get("retry_note"):
        detail = (detail + "; " if detail else "") + result["retry_note"]
    return status, detail


def _classify(test, result, cmp_, update, expect_fail):
    if not result["sim_ok"]:
        return ("XFAIL" if expect_fail else "FAIL"), result["error"]
    if expect_fail:
        return "XPASS", "expected to fail but simulated; update tests.json and create a reference"
    if update:
        return "UPDATED", ""
    if cmp_ is None:
        return "FAIL", "no reference result; run with --update to create one"
    if cmp_["deviations"] or cmp_["missing_key"]:
        parts = []
        if cmp_["deviations"]:
            nk = sum(d["key"] for d in cmp_["deviations"])
            parts.append(f"{len(cmp_['deviations'])} value(s) differ ({nk} key)")
        if cmp_["missing_key"]:
            parts.append(f"{len(cmp_['missing_key'])} key variable(s) missing")
        return "FAIL", "; ".join(parts)
    notes = []
    if cmp_["missing_other"]:
        notes.append(f"{len(cmp_['missing_other'])} non-key variable(s) no longer present")
    if cmp_["new_vars"]:
        notes.append(f"{len(cmp_['new_vars'])} new variable(s)")
    return "PASS", "; ".join(notes)


def g(x):
    return f"{x:.6g}" if isinstance(x, float) else str(x)


def markdown_report(rows, env, args):
    out = ["# OMChemSim regression report", "",
           f"- Date: {_dt.datetime.now().isoformat(timespec='seconds')}",
           f"- OpenModelica: {env['omc']}", f"- MSL: {env['msl']}",
           f"- Mode: {'update' if args.update else 'compare'}"]
    if args.shard:
        out.append(f"- Part: {args.shard[0]} of {args.shard[1]}")
    out.append("")
    counts = {}
    for r in rows:
        counts[r["status"]] = counts.get(r["status"], 0) + 1
    out.append("**Summary:** " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items())))
    out += ["", "| Status | Test | Time (s) | Detail |", "|---|---|---|---|"]
    for r in rows:
        detail = r["detail"].replace("\n", " ").replace("|", "\\|")[:200]
        out.append(f"| {r['status']} | {r['name']} | {r['elapsed']:.1f} | {detail} |")
    for r in rows:
        c = r.get("cmp")
        if r["status"] != "FAIL" or not c:
            continue
        out += ["", f"## {r['name']}", ""]
        if c["missing_key"]:
            out.append("Missing key variables: " + ", ".join(c["missing_key"][:20]))
            out.append("")
        if c["deviations"]:
            out += ["| Variable | Time | Reference | New | Rel. diff | Key |", "|---|---|---|---|---|---|"]
            for d in c["deviations"][:25]:
                out.append(f"| {d['var']} | {d['time']} | {g(d['ref'])} | {g(d['new'])} | "
                           f"{d['rel']:.2e} | {'yes' if d['key'] else ''} |")
            if len(c["deviations"]) > 25:
                out.append(f"\n…and {len(c['deviations']) - 25} more.")
    return "\n".join(out) + "\n"


def _gh_escape(text):
    return text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def github_annotations(rows, counts):
    """Write GitHub Actions workflow commands, so that results appear as
    annotations on the run page and in pull requests (visible without
    opening the log)."""
    for r in rows:
        if r["status"] == "FAIL":
            lines = [r["detail"]]
            c = r.get("cmp")
            if c and c["deviations"]:
                lines.append("Largest differences:")
                for d in c["deviations"][:5]:
                    lines.append(f"  {d['var']}: ref={g(d['ref'])} new={g(d['new'])} rel={d['rel']:.2e}")
            print(f"::error title=Regression FAIL: {r['name']}::{_gh_escape(chr(10).join(lines)[:3000])}")
        elif r["status"] == "XPASS":
            print(f"::warning title=Regression XPASS: {r['name']}::{_gh_escape(r['detail'])}")
        elif "attempt" in r["detail"]:
            print(f"::warning title=Regression retried: {r['name']}::{_gh_escape(r['detail'])}")
    summary = ", ".join(f"{k} {v}" for k, v in sorted(counts.items()))
    print(f"::notice title=Regression summary::{summary}")


def junit_report(rows):
    fails = sum(r["status"] == "FAIL" for r in rows)
    skips = sum(r["status"] in ("XFAIL", "XPASS") for r in rows)
    total_time = sum(r["elapsed"] for r in rows)
    out = ['<?xml version="1.0" encoding="UTF-8"?>',
           f'<testsuite name="OMChemSim regression" tests="{len(rows)}" failures="{fails}" '
           f'skipped="{skips}" time="{total_time:.1f}">']
    for r in rows:
        out.append(f'  <testcase classname="OMChemSim" name="{xml_escape(r["name"])}" time="{r["elapsed"]:.1f}">')
        if r["status"] == "FAIL":
            out.append(f'    <failure message="{xml_escape(r["detail"][:200], {chr(34): "&quot;"})}">'
                       f'{xml_escape(r["detail"])}</failure>')
        elif r["status"] in ("XFAIL", "XPASS"):
            out.append(f'    <skipped message="{r["status"]}: {xml_escape(r["detail"][:200], {chr(34): "&quot;"})}"/>')
        out.append("  </testcase>")
    out.append("</testsuite>")
    return "\n".join(out) + "\n"


# --------------------------------------------------------------------------- #
# Main
# --------------------------------------------------------------------------- #
def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--repo", type=Path, default=DEFAULT_REPO, help="repository root (default: two levels up)")
    ap.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    ap.add_argument("--refdir", type=Path, default=DEFAULT_REFDIR)
    ap.add_argument("--workdir", type=Path, default=None, help="build directory (default: <repo>/Tests/regression/_build)")
    ap.add_argument("--omc", default=None, help="omc executable (default: $OPENMODELICAHOME/bin/omc or omc on PATH)")
    ap.add_argument("--msl", default=None, help="Modelica Standard Library version (default from tests.json)")
    ap.add_argument("--filter", default=None, help="regex on test name or model; run only matching tests")
    ap.add_argument("--shard", type=parse_shard, default=None, metavar="K/N",
                    help="split the selected tests into N parts of similar duration and run part K")
    ap.add_argument("--jobs", "-j", type=int, default=max(1, min(4, os.cpu_count() or 1)))
    ap.add_argument("--update", action="store_true", help="write reference results instead of comparing")
    ap.add_argument("--list", action="store_true", help="list selected tests and exit")
    ap.add_argument("--keep", action="store_true", help="keep generated C code and result files")
    ap.add_argument("--report", type=Path, default=None, help="write a Markdown report here")
    ap.add_argument("--junit", type=Path, default=None, help="write a JUnit XML report here")
    ap.add_argument("--strict-xpass", action="store_true", help="treat XPASS as failure")
    ap.add_argument("--retries", type=int, default=1,
                    help="re-runs of a simulation that failed without any executable message (default 1)")
    args = ap.parse_args(argv)

    cfg, tests = load_config(args.config)
    if args.filter:
        rx = re.compile(args.filter)
        tests = [t for t in tests if rx.search(t["name"]) or rx.search(t["model"])]
    if not tests:
        print("No tests selected.")
        return 1
    if args.shard:
        n_all = len(tests)
        tests = select_shard(tests, args.shard, args.refdir)
        if not tests:
            print(f"Part {args.shard[0]} of {args.shard[1]} is empty: only {n_all} test(s) selected.")
            return 0
    if args.list:
        for t in tests:
            print(f"{t['name']:32s} {t['model']}  [{t['expect']}]")
        return 0

    omc = args.omc
    if omc is None:
        home = os.environ.get("OPENMODELICAHOME")
        cand = Path(home) / "bin" / ("omc.exe" if os.name == "nt" else "omc") if home else None
        omc = str(cand) if cand and cand.is_file() else (shutil.which("omc") or "omc")
    msl = args.msl or cfg.get("defaults", {}).get("msl", "4.0.0")
    env = {"omc": omc_version(omc), "msl": msl}
    workdir = args.workdir or (HERE / "_build")
    workdir.mkdir(parents=True, exist_ok=True)
    repo = args.repo.resolve()

    print(f"OpenModelica : {env['omc']}\nMSL          : {msl}\nRepository   : {repo}\n"
          f"Mode         : {'update references' if args.update else 'compare with references'}\n"
          f"Tests        : {len(tests)} (jobs={args.jobs})"
          + (f", part {args.shard[0]} of {args.shard[1]}" if args.shard else "") + "\n")

    rows = []
    t_start = time.time()
    with cf.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        # Largest first, so that the run does not end waiting for one long test.
        queue = sorted(tests, key=lambda t: -weight(t, args.refdir))
        futs = {pool.submit(simulate, t, repo, workdir, omc, msl, args.keep, args.retries): t for t in queue}
        for fut in cf.as_completed(futs):
            test = futs[fut]
            try:
                res = fut.result()
            except Exception as exc:  # noqa: BLE001
                res = {"name": test["name"], "elapsed": 0.0, "sim_ok": False, "error": f"runner error: {exc}",
                       "values": None, "workdir": ""}
            cmp_ = None
            if res["sim_ok"] and test["expect"] != "fail":
                if args.update:
                    write_reference(test, res, args.refdir, env)
                else:
                    ref = load_reference(test, args.refdir)
                    if ref is not None:
                        cmp_ = compare(test, res, ref)
                        if ref.get("omc") and ref["omc"] != env["omc"]:
                            cmp_["note_version"] = ref["omc"]
            status, detail = classify(test, res, cmp_, args.update)
            row = {"name": test["name"], "status": status, "detail": detail, "elapsed": res["elapsed"], "cmp": cmp_}
            rows.append(row)
            first = detail.splitlines()[0] if detail else ""
            print(f"{status:8s} {test['name']:32s} {res['elapsed']:6.1f}s  {first[:110]}", flush=True)

    order = {t["name"]: i for i, t in enumerate(tests)}
    rows.sort(key=lambda r: order[r["name"]])
    counts = {}
    for r in rows:
        counts[r["status"]] = counts.get(r["status"], 0) + 1
    print("\nSummary: " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items()))
          + f"   ({time.time() - t_start:.0f} s)")

    for r in rows:
        c = r["cmp"]
        if r["status"] == "FAIL" and c and c["deviations"]:
            print(f"\n{r['name']}: largest differences")
            for d in c["deviations"][:5]:
                print(f"   {d['var']:40s} ref={g(d['ref']):>14s} new={g(d['new']):>14s} rel={d['rel']:.2e}"
                      f"{'  (key)' if d['key'] else ''}")
    for r in rows:
        if r["status"] == "FAIL" and not r["cmp"]:
            noref = r["detail"].startswith("no reference result")
            print(f"\n{r['name']}: {'has no reference result' if noref else 'did not simulate'}")
            for line in r["detail"].splitlines()[:10]:
                print(f"   {line[:200]}")
    versions = {r["cmp"]["note_version"] for r in rows if r["cmp"] and r["cmp"].get("note_version")}
    if versions:
        print(f"\nNote: references were made with a different OpenModelica: {', '.join(sorted(versions))}")

    if os.environ.get("GITHUB_ACTIONS") == "true":
        github_annotations(rows, counts)

    if args.report:
        args.report.write_text(markdown_report(rows, env, args), encoding="utf-8")
    if args.junit:
        args.junit.write_text(junit_report(rows), encoding="utf-8")

    bad = counts.get("FAIL", 0) + (counts.get("XPASS", 0) if args.strict_xpass else 0)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
