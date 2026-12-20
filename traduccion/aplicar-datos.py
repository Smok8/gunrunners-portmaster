#!/usr/bin/env python3
"""Traduce datos Gunrunners in-place sobre la copia del paquete:
- cutscenes/*.txt: say=/voice= (out-dialogos.json)
- levels/*.txt: tip=/name= de cabecera (out-datos.json),
  @hint text="..." y @narrate line=... (out-hints.json). El resto de
  text=/label= de niveles NO se toca en datos (algunos se comparan en
  código, p. ej. "ON AIR"/"NO SIGNAL"): van por el diccionario i18n
  porque se dibujan con Renderer::drawText (out-extra.json).
- voices/lines.txt: texto tras '|' (out-voces.json); triggers, orden e
  ids intactos (los ids nombran los clips de voz, que quedan en inglés;
  lo que se traduce es el subtítulo de la banda negra).
Uso: aplicar-datos.py <dir-con-levels-cutscenes-y-voices>"""
import json, pathlib, re, sys
base = pathlib.Path(__file__).parent
dlg = json.load(open(base / "out-dialogos.json"))
dat = json.load(open(base / "out-datos.json"))
hints = json.load(open(base / "out-hints.json"))
voces = json.load(open(base / "out-voces.json"))
root = pathlib.Path(sys.argv[1])
n = miss = 0
for f in sorted((root / "cutscenes").glob("*.txt")):
    s = f.read_text(encoding="utf-8")
    def sub(m):
        global n, miss
        t = dlg.get(m.group(3))
        if t is None: miss += 1; return m.group(0)
        n += 1; return f'{m.group(1)}={m.group(2)} "{t}"'
    f.write_text(re.sub(r'\b(say|voice)=(\S+)\s+"([^"]*)"', sub, s), encoding="utf-8")
for f in sorted((root / "levels").glob("*.txt")):
    out = []
    for line in f.read_text(encoding="utf-8").splitlines(keepends=True):
        for key in ("tip=", "name="):
            if line.startswith(key):
                v = line[len(key):].strip()
                if v in dat:
                    line = key + dat[v] + "\n"; n += 1
                elif v:
                    miss += 1
        if line.startswith("@ hint ") or line.startswith("@ narrate "):
            def sub2(m):
                global n, miss
                t = hints.get(m.group(2))
                if t is None: miss += 1; return m.group(0)
                n += 1; return f'{m.group(1)}="{t}"'
            line = re.sub(r'\b(text|line)="([^"]*)"', sub2, line)
            m = re.search(r'\bline=(\S+)\s*$', line)
            if m and '"' not in m.group(1):
                t = hints.get(m.group(1))
                if t is None: miss += 1
                else: line = line[:m.start(1)] + f'"{t}"\n'; n += 1
        out.append(line)
    f.write_text("".join(out), encoding="utf-8")
f = root / "voices" / "lines.txt"
if f.exists():
    out = []
    for line in f.read_text(encoding="utf-8").splitlines(keepends=True):
        if "|" in line and not line.startswith("#"):
            head, _, tail = line.partition("|")
            v = tail.strip()
            t = voces.get(v)
            if t is None: miss += 1
            else: line = f"{head}| {t}\n"; n += 1
        out.append(line)
    f.write_text("".join(out), encoding="utf-8")
print(f"traducidas {n}, sin traducción {miss}")
