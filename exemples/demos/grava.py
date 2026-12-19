#!/usr/bin/env python3
"""Grava les demos en format asciicast v2 i en text pla (només biblioteca estàndard).

Ús: python3 grava.py CARPETA_DESTI [DEMO...]      (sense DEMO, totes)
Crea CARPETA_DESTI/<sistema>/<demo>.cast i .txt; <sistema> és l'ID d'/etc/os-release.
"""
import fcntl
import json
import os
import pathlib
import pty
import re
import struct
import sys
import termios
import time

AQUI = pathlib.Path(__file__).resolve().parent
COLUMNES, FILES = 92, 26


def sistema() -> dict:
    dades = {}
    for linia in pathlib.Path("/etc/os-release").read_text(encoding="utf-8").splitlines():
        clau, _, valor = linia.partition("=")
        dades[clau] = valor.strip('"')
    return dades


def grava(demo: str, desti: pathlib.Path, info: dict) -> int:
    pid, fd = pty.fork()
    if pid == 0:
        os.environ["TERM"] = "xterm-256color"
        os.execv("/bin/bash", ["bash", str(AQUI / "demo.sh"), "--auto", demo])
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", FILES, COLUMNES, 0, 0))
    inici, events, pendent = time.monotonic(), [], b""
    while True:
        try:
            bloc = os.read(fd, 65536)
        except OSError:
            break
        if not bloc:
            break
        pendent += bloc
        try:
            text, pendent = pendent.decode("utf-8"), b""
        except UnicodeDecodeError as error:  # caràcter partit entre dues lectures
            text, pendent = pendent[: error.start].decode("utf-8"), pendent[error.start:]
        events.append([round(time.monotonic() - inici, 3), "o", text])
    codi = os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])
    cap = {"version": 2, "width": COLUMNES, "height": FILES, "title": f"{demo} · {info['PRETTY_NAME']}"}
    with open(desti / f"{demo}.cast", "w", encoding="utf-8") as sortida:
        for element in [cap, *events]:
            sortida.write(json.dumps(element, ensure_ascii=False) + "\n")
    pla = re.sub(r"\x1b\[[0-9;]*m", "", "".join(e[2] for e in events)).replace("\r\n", "\n")
    (desti / f"{demo}.txt").write_text(pla.strip() + "\n", encoding="utf-8")
    print(f"{demo}: {events[-1][0]:.0f} s, codi {codi}", flush=True)
    return codi


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__, file=sys.stderr)
        return 2
    info = sistema()
    desti = pathlib.Path(sys.argv[1]).resolve() / info["ID"]
    desti.mkdir(parents=True, exist_ok=True)
    demos = sys.argv[2:] or sorted(p.stem for p in AQUI.glob("*.demo"))
    return max(grava(demo, desti, info) for demo in demos)


if __name__ == "__main__":
    sys.exit(main())
