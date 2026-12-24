"""Compila la versión web en build/web, lista para GitHub Pages y sin conexión.

Uso: python3 herramientas/publicar_web.py /nombre-del-repositorio/
"""
import hashlib, json, pathlib, subprocess, sys

base = sys.argv[1] if len(sys.argv) > 1 else "/vertido/"
subprocess.run(["flutter", "build", "web", "--release", "--base-href", base,
                "--no-web-resources-cdn"], check=True)
sitio = pathlib.Path("build/web")
sobra = (".symbols", ".map", ".last_build_id", "sin_conexion.js", "NOTICES")
archivos = sorted(a for a in sitio.rglob("*") if a.is_file() and not a.name.endswith(sobra)
                  # Variantes del motor que esta app no usa.
                  and not {"webparagraph", "chromium"} & set(a.parts)
                  and not a.name.startswith(("skwasm", "wimp")))
huella = hashlib.sha256(b"".join(a.read_bytes() for a in archivos)).hexdigest()[:12]
lista = ["./"] + [a.relative_to(sitio).as_posix() for a in archivos]
sw = sitio / "sin_conexion.js"
texto = sw.read_text()
for viejo, nuevo in (("'desarrollo'", f"'{huella}'"), ("ARCHIVOS = []", f"ARCHIVOS = {json.dumps(lista)}")):
    assert viejo in texto
    texto = texto.replace(viejo, nuevo)
sw.write_text(texto)
(sitio / ".nojekyll").touch()
peso = sum(a.stat().st_size for a in archivos) / 1e6
print(f"{len(lista)} archivos sin conexión, {peso:.1f} MB, versión {huella}")
