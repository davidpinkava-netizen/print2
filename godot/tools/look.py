"""Makes a pasted "Copy the settings" the game's own look (data/look.json). python3 tools/look.py settings.txt [--night-cards-as-day]"""
import json, sys, pathlib
t = open(sys.argv[1]).read(); j = json.JSONDecoder().raw_decode(t[t.index('{"day"'):])[0]
assert set(j['day']) == set(j['night']), 'day and night differ in their keys'
if '--night-cards-as-day' in sys.argv:
    for k in j['day']:
        if k.startswith(('c_', 'card', 'bar')): j['night'][k] = j['day'][k]
p = pathlib.Path(__file__).parent.parent / 'data/look.json'; was = json.loads(p.read_text()); p.write_text(json.dumps(j, indent=1) + '\n')
for w in j:
    for k in j[w]:
        if was[w].get(k) != j[w][k]: print(w, k, was[w].get(k), '->', j[w][k])
