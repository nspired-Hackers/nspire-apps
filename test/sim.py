"""A small TI-Nspire Lua simulator: enough of the calculator to run and photograph the apps on a computer."""
import os
from lupa import lua51
from PIL import Image, ImageDraw, ImageFont

FONTS = "/usr/share/fonts/truetype/dejavu/"
def _font(family, style, px):
    name = {"serif": "DejaVuSerif", "sansserif": "DejaVuSans"}.get(family, "DejaVuSans")
    suf = {"b": "-Bold", "i": "-Oblique" if name == "DejaVuSans" else "-Italic", "bi": "-BoldOblique" if name == "DejaVuSans" else "-BoldItalic"}.get(style, "")
    try: return ImageFont.truetype(FONTS + name + suf + ".ttf", px)
    except OSError: return ImageFont.load_default(px)      # no DejaVu fonts here (Windows, macOS): widths differ a little
_fc = {}
def font(family, style, size, scale=1):
    k = (family, style, size, scale)
    if k not in _fc: _fc[k] = _font(family, style, max(4, round(size * 1.18 * scale)))
    return _fc[k]

def utf(s): return str(s).encode('latin-1').decode('utf-8', 'replace')

PRELUDE = r'''
on = {}
platform = { apilevel = "2.7", window = {} }
function platform.window:width() return 318 end
function platform.window:height() return 212 end
function platform.window:invalidate() SIM_DIRTY = true end
function platform.isDeviceModeRendering() return true end
timer = {}
function timer.start(s) SIM_TIMER = s end
function timer.stop() SIM_TIMER = nil end
function timer.getMilliSecCounter() return py_now() end
var = {}
local store = {}
function var.store(k, v) store[k] = v end
function var.recall(k) return store[k] end
SIM_STORE = store
toolpalette = {}
function toolpalette.register(m) SIM_MENU = m end
cursor = { set = function() end, show = function() end, hide = function() end }
clipboard = { addText = function(t) SIM_CLIP = t end, getText = function() return SIM_CLIP end }
function sim_step() end
local gc = {}
SIM_GC = gc
local fam, sty, siz = "sansserif", "r", 9
function gc:setColorRGB(r, g, b) py_draw("color", r, g, b) end
function gc:setFont(f, s, z) local of, os_, oz = fam, sty, siz; fam, sty, siz = f, s, z; py_draw("font", f, s, z); return of, os_, oz end
function gc:getStringWidth(s) return py_strw(tostring(s), fam, sty, siz) end
function gc:getStringHeight(s) return math.floor(siz * 1.45 + 0.5) end
function gc:drawString(s, x, y, v) py_draw("text", tostring(s), x, y, v or "top") end
function gc:fillRect(x, y, w, h) py_draw("frect", x, y, w, h) end
function gc:drawRect(x, y, w, h) py_draw("rect", x, y, w, h) end
function gc:drawLine(a, b, c, d) py_draw("line", a, b, c, d) end
function gc:fillArc(x, y, w, h, s, e) py_draw("farc", x, y, w, h, s, e) end
function gc:drawArc(x, y, w, h, s, e) py_draw("arc", x, y, w, h, s, e) end
function gc:setPen(t, s) py_draw("pen", t or "thin", s or "smooth") end
function gc:clipRect(op, x, y, w, h) py_draw("clip", op, x or 0, y or 0, w or 0, h or 0) end
function gc:fillPolygon(t) py_draw("fpoly", unpack(t)) end
function gc:drawPolyLine(t) py_draw("poly", unpack(t)) end
function sim_paint() SIM_DIRTY = false; fam, sty, siz = "sansserif", "r", 9; on.paint(gc) end
function sim_key(name, ...) local f = on[name]; if f then f(...) end end
'''

class Sim:
    def __init__(self, script_path, scale=2):
        self.t = 1000; self.scale = scale; self.ops = []; self.frames = 0
        self.lua = lua51.LuaRuntime(unpack_returned_tuples=True, encoding="latin-1")
        g = self.lua.globals()
        g.py_now = lambda: self.t
        g.py_draw = lambda *a: self.ops.append(a)
        g.py_strw = lambda s, f, st, z: font(f, st, z).getlength(utf(s))
        self.lua.execute(PRELUDE)
        src = open(script_path, encoding="latin-1").read()
        self.lua.execute(src)
        self.lua.eval("on.construction")()
        self.step(3)
    def step(self, n=1, dt=60):
        g = self.lua.globals()
        for _ in range(n):
            self.t += dt
            g.sim_step()
            if g.SIM_TIMER and g.on.timer: g.on.timer()
            if g.SIM_DIRTY: self.paint()
    def run(self, ms): self.step(max(1, ms // 60))
    def paint(self):
        self.ops = []; self.lua.globals().sim_paint(); self.frames += 1
    def key(self, name, *a):
        self.lua.globals().sim_key(name, *a); self.step(2)
    # What the CX and CX II keypad can send without digging through a symbol menu
    KEYS = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,+-*/^()=")
    REAL = {"/": "\u00f7", "*": "\u00d7", "-": "\u2212"}           # the fancy versions some keys may send instead
    def type(self, text, fancy=False):
        bad = set(text) - self.KEYS
        assert not bad, "the keypad has no key for " + " ".join(sorted(bad))
        if fancy: text = [self.REAL.get(c, c).encode("utf-8").decode("latin-1") for c in text]
        for ch in text: self.lua.globals().sim_key("charIn", ch)
        self.step(2)
    def ev(self, code): return self.lua.eval(code)
    def texts(self):
        return [o[1] for o in self.ops if o[0] == "text"]
    def has(self, s): return any(s in t for t in self.texts())
    def render(self, path=None):
        if self.lua.globals().SIM_DIRTY or not self.ops: self.paint()
        k = self.scale
        img = Image.new("RGB", (318 * k, 212 * k), "white"); d = ImageDraw.Draw(img)
        col = (0, 0, 0); f = ("sansserif", "r", 9); pen = 1; saved = None; clip = None
        def P(v): return int(round(v * k))
        for o in self.ops:
            op = o[0]
            if op == "color": col = tuple(int(max(0, min(255, c))) for c in o[1:4])
            elif op == "font": f = (o[1], o[2], o[3])
            elif op == "pen": pen = {"thin": 1, "medium": 2, "thick": 3}.get(o[1], 1)
            elif op == "text": d.text((P(o[2]), P(o[3]) + k), utf(o[1]), fill=col, font=font(f[0], f[1], f[2], k))
            elif op == "frect":
                if o[3] > 0 and o[4] > 0: d.rectangle([P(o[1]), P(o[2]), P(o[1] + o[3]) - 1, P(o[2] + o[4]) - 1], fill=col)
            elif op == "rect": d.rectangle([P(o[1]), P(o[2]), P(o[1] + o[3]), P(o[2] + o[4])], outline=col, width=max(1, k * pen // 2))
            elif op == "line": d.line([P(o[1]), P(o[2]), P(o[3]), P(o[4])], fill=col, width=max(1, k * pen * 2 // 3))
            elif op in ("farc", "arc"):
                x, y, w, h, s, e = o[1:7]
                if w <= 0 or h <= 0: continue
                box = [P(x), P(y), P(x + w), P(y + h)]
                if op == "farc": d.pieslice(box, -(s + e), -s, fill=col) if e < 360 else d.ellipse(box, fill=col)
                else: d.arc(box, -(s + e), -s, fill=col, width=max(1, k * pen * 2 // 3))
            elif op in ("fpoly", "poly"):
                pts = [(P(o[i]), P(o[i + 1])) for i in range(1, len(o) - 1, 2)]
                if op == "fpoly": d.polygon(pts, fill=col)
                else: d.line(pts, fill=col, width=max(1, k * pen * 2 // 3))
            elif op == "clip":
                if o[1] == "set":
                    saved = img.copy(); clip = (P(o[2]), P(o[3]), P(o[2] + o[4]), P(o[3] + o[5]))
                elif saved is not None:
                    region = img.crop(clip); saved.paste(region, clip[:2]); img = saved; d = ImageDraw.Draw(img); saved = None
        if path: img.save(path)
        return img
