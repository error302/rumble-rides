"""Prepare exact source payloads for the Studio MCP script editor. No network writes."""
from pathlib import Path
import json
from build_installer import entries

ROOT = Path(__file__).resolve().parents[1]
paths = {
    'shared': 'ReplicatedStorage.ApexCoast',
    'server': 'ServerScriptService.ApexCoastServer.Services',
    'client': 'StarterPlayer.StarterPlayerScripts.ApexCoastClient',
    'first': 'ReplicatedFirst.ApexCoastBoot',
}
records = []
for section, name, kind, code in entries():
    parent = 'ServerScriptService.ApexCoastServer' if kind == 'Script' else paths[section]
    records.append({'file_path': parent + '.' + name, 'className': kind, 'source': code})
(ROOT / 'build').mkdir(exist_ok=True)
(ROOT / 'build/studio-sync.json').write_text(json.dumps(records, ensure_ascii=False, indent=2), encoding='utf-8')
print(f'Prepared {len(records)} source payloads')
