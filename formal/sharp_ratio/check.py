"""Run in a built Mathlib project with lake env python /path/to/check.py."""
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
ORDER = ["Charging", "Groups", "Exits", "Grid", "Merging", "PathCover", "Weights", "Rounding", "Bounds", "Hall", "Budgets", "First", "Second", "Sums", "Assembly", "Completion", "Incidence", "Factors", "CountFactors", "Regions", "Repair", "Links", "LinkGrid", "Avoidance", "Contraction", "Balance", "ExitBudget", "Restricted", "Cost", "Parts", "ApplyCost", "CutLift", "TwoPartitions", "GraphCover"]
ALLOWED = {"Classical.choice", "propext", "Quot.sound"}


def check():
    lean = os.environ.get("LEAN", "lean")
    print(subprocess.check_output([lean, "--version"], text=True).strip(), flush=True)
    count = 0
    with tempfile.TemporaryDirectory() as build:
        env = os.environ.copy()
        env["LEAN_PATH"] = os.pathsep.join(filter(None, [build, env.get("LEAN_PATH")]))
        for name in ORDER:
            path = ROOT / (name + ".lean")
            source = path.read_text(encoding="utf-8")
            if re.search(r"\b(sorry|admit|axiom|native_decide)\b", source):
                raise SystemExit(f"Review unsupported declaration or tactic in {path}")
            print(f"Checking {path.name}", flush=True)
            cmd = [lean, "--root=" + str(ROOT), "-o", str(Path(build) / (name + ".olean")), str(path)]
            result = subprocess.run(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                    encoding="utf-8")
            print(result.stdout, end="", flush=True)
            if result.returncode:
                raise SystemExit(result.returncode)
            lines = result.stdout.splitlines()
            if not lines or len(lines) != source.count("#print axioms"):
                raise SystemExit("Unexpected compiler output")
            for line in lines:
                m = re.fullmatch(r"'[^']+' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])", line)
                if not m or (m[1] and set(m[1].split(", ")) - ALLOWED):
                    raise SystemExit("Unexpected axiom report: " + line)
                count += 1
    print(f"Checked {len(ORDER)} files and {count} axiom reports.")


if __name__ == "__main__":
    check()
