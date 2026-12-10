"""Run real Luau modules with a deterministic Roblox service/scheduler test boundary."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
runtime = ROOT / '.tools/luau/luau.exe'
compiler = ROOT / '.tools/luau/luau-compile.exe'
if not runtime.exists():
    sys.exit('Install the official Luau CLI in .tools/luau first (see README.md).')
sources = list((ROOT / 'src').rglob('*.luau'))
for source in sources:
    result = subprocess.run([str(compiler), '--null', str(source)], capture_output=True, text=True)
    if result.returncode:
        sys.exit(result.stdout + result.stderr)
print(f'Compiled {len(sources)} source files', flush=True)
header = (ROOT / 'tests/Environment.luau').read_text(encoding='utf-8')
header = header.replace('local modules = {}', 'local modules = {}\nmodules.Config = (function()\n' + (ROOT / 'src/shared/Config.luau').read_text(encoding='utf-8') + '\nend)()')
for name in ('CheckpointService', 'RaceManager'):
    header += '\nmodules.' + name + ' = (function()\n'
    header += (ROOT / f'src/server/{name}.luau').read_text(encoding='utf-8')
    header += '\nend)()\n'
header += (ROOT / 'tests/RaceRegression.luau').read_text(encoding='utf-8')
target = ROOT / '.tools/race-tests.luau'
header += '\nmodules.RaceDisplayMath = (function()\n'
header += (ROOT / 'src/shared/RaceDisplayMath.luau').read_text(encoding='utf-8')
header += '\nend)()\n'
header += (ROOT / 'tests/RaceDisplayRegression.luau').read_text(encoding='utf-8')
header += '\nlocal Input = (function()\n' + (ROOT / 'src/shared/DrivingInput.luau').read_text(encoding='utf-8') + '\nend)()\n'
header += (ROOT / 'tests/DrivingInputRegression.luau').read_text(encoding='utf-8')
header += '\nlocal Career = (function()\n' + (ROOT / 'src/shared/CareerRules.luau').read_text(encoding='utf-8') + '\nend)()\n'
header += (ROOT / 'tests/CareerRulesRegression.luau').read_text(encoding='utf-8')
target.write_text(header, encoding='utf-8')
sys.exit(subprocess.run([str(runtime), str(target)], cwd=ROOT).returncode)
