"""Mutador mínimo: cambia un operador o número de la lógica pura y comprueba
que alguna prueba falle. Trabaja sobre una copia; no toca el proyecto.

Uso: python3 herramientas/mutador.py
"""
import pathlib, re, shutil, subprocess, sys, tempfile

RAIZ = pathlib.Path(__file__).resolve().parent.parent
ARCHIVOS = ["lib/calculo/entradas.dart", "lib/calculo/preparacion.dart",
            "lib/ajuste/ajuste.dart", "lib/temporizador/cronometro.dart"]
PRUEBAS = ["test/calculo", "test/ajuste", "test/temporizador"]
CAMBIOS = [(r" \+ ", " - "), (r" - ", " + "), (r" \* ", " / "), (r" / ", " * "),
           (r" < ", " <= "), (r" <= ", " < "), (r" > ", " >= "), (r" >= ", " > "),
           (r" == ", " != "), (r" && ", " || "), (r" \|\| ", " && "),
           (r"\bmin\(", "max("), (r"\bmax\(", "min("),
           (r"(?<![\w.])(\d+)(?![\w.])", lambda m: str(int(m[1]) + 1))]

def mutantes(texto):
    for patron, nuevo in CAMBIOS:
        for m in re.finditer(patron, texto):
            linea = texto[texto.rfind("\n", 0, m.start()) + 1:m.start()]
            if "//" in linea or linea.lstrip().startswith("import"):
                continue
            cambio = nuevo(m) if callable(nuevo) else nuevo
            yield (texto.count("\n", 0, m.start()) + 1, m[0], cambio,
                   texto[:m.start()] + cambio + texto[m.end():])

with tempfile.TemporaryDirectory() as t:
    copia = pathlib.Path(t) / "app"
    shutil.copytree(RAIZ, copia, ignore=shutil.ignore_patterns("build", ".git", "android", "graphify-out"))
    vivos = total = 0
    for a in ARCHIVOS:
        original = (copia / a).read_text()
        for linea, viejo, nuevo, texto in mutantes(original):
            (copia / a).write_text(texto)
            try:
                murio = subprocess.run(["flutter", "test", "--no-pub", *PRUEBAS], cwd=copia,
                                       capture_output=True, timeout=60).returncode != 0
            except subprocess.TimeoutExpired:
                murio = True
            total += 1
            if not murio:
                vivos += 1
                print(f"VIVO {a}:{linea} {viejo!r} -> {nuevo!r}", flush=True)
        (copia / a).write_text(original)
    print(f"{total - vivos} de {total} mutantes detectados")
