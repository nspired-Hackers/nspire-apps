#!/usr/bin/env python3
"""Puts core.lua and each app together and makes the .tns files in apps/.
Needs Luna (https://github.com/ndless-nspire/Luna).   Run: python3 build.py <path to luna>"""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); luna = os.path.abspath(sys.argv[1])
APPS = {"fate": "Fate", "units": "Units", "cast": "Cast", "putt": "Putt", "pet": "Pocket_Pet", "hotseat": "Hot_Seat", "shop": "Shop", "circuits": "Circuits", "cram": "Cram"}
for src, name in APPS.items():
    lua = "platform.apilevel = \"2.7\"\n" + open(here + "/src/core.lua", encoding="utf-8").read() + "\n" + open(here + "/src/%s.lua" % src, encoding="utf-8").read()
    tmp = here + "/apps/%s.lua" % src; open(tmp, "w", encoding="utf-8").write(lua)
    out = here + "/apps/%s/%s.tns" % (name, name); os.makedirs(os.path.dirname(out), exist_ok=True)
    subprocess.run([luna, tmp, out], check=True, stdout=subprocess.DEVNULL); os.remove(tmp)
    assert open(out, "rb").read(7) == b"*TIMLP0"; print(name, os.path.getsize(out), "bytes")
