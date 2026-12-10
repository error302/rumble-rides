"""Local release gate. Does not install into Studio or publish the game."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
STAGES = [
    ("Luau compilation and race/input/career regression", ["tools/test.py"]),
    ("Paint customization regression", ["tools/test_paint.py"]),
    ("Installer packaging regression", ["-m", "unittest", "discover", "-s", "tests", "-p", "test_*.py"]),
]

def main():
    failures = []
    for name, args in STAGES:
        print(f"\n=== {name} ===", flush=True)
        result = subprocess.run([sys.executable, *args], cwd=ROOT)
        if result.returncode:
            failures.append(name)
    if failures:
        print("\nFAILED: " + "; ".join(failures), flush=True)
        return 1
    print("\nLOCAL RELEASE GATE PASSED (Studio and multiplayer not tested)", flush=True)
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
