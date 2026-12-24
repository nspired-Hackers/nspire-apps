"""Runs an app in the simulator. Needs: pip install lupa pillow"""
import os, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
from sim import Sim
def load(name, scale=2):
    p = "/tmp/_%s.lua" % name
    open(p, "w", encoding="latin-1").write(open(here + "/../src/core.lua", encoding="latin-1").read() + "\n" + open(here + "/../src/%s.lua" % name, encoding="latin-1").read())
    s = Sim(p, scale=scale); s.name = name
    s.up = lambda n=1: [s.key("arrowKey", "up") for _ in range(n)]; s.down = lambda n=1: [s.key("arrowKey", "down") for _ in range(n)]
    s.left = lambda n=1: [s.key("arrowKey", "left") for _ in range(n)]; s.right = lambda n=1: [s.key("arrowKey", "right") for _ in range(n)]
    s.enter = lambda: s.key("enterKey"); s.esc = lambda: s.key("escapeKey"); s.tab = lambda: s.key("tabKey"); s.click = lambda x, y: s.key("mouseDown", x, y)
    return s
