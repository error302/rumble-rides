from pathlib import Path
import subprocess
ROOT=Path(__file__).resolve().parents[1]
header=(ROOT/'tests/PaintEnvironment.luau').read_text()
header+='\nlocal palette=(function()\n'+(ROOT/'src/shared/PaintPalette.luau').read_text()+'\nend)()\nlocal require=function() return palette end\nlocal Service=(function()\n'+(ROOT/'src/server/PaintService.luau').read_text()+'\nend)()\n'
header+=(ROOT/'tests/PaintServiceRegression.luau').read_text()
out=ROOT/'.tools/paint-tests.luau';out.write_text(header)
raise SystemExit(subprocess.call([str(ROOT/'.tools/luau/luau.exe'),str(out)]))
