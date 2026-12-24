"""Checks every app in the simulator.   pip install lupa pillow pint   then   python3 run_tests.py"""
import random, sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from play import load
bad = []
def ok(name, good, note=""):
    print("PASS" if good else "FAIL", name, note)
    if not good: bad.append(name)
random.seed(7)

# ---- Units against pint, an independent units library ----
import pint
u = pint.UnitRegistry(); s = load("units"); L = s.lua
MAP = {"L": "liter", "mL": "milliliter", "degC": None, "degF": None, "K": None, "degR": None, "C": None, "nmi": "nautical_mile", "point": None, "hand": "hand", "cubit": None, "pc": "parsec", "AU": "astronomical_unit", "ly": "light_year", "chain": "66*foot", "rod": "16.5*foot", "furlong": "660*foot", "fathom": "6*foot",
  "gal": "gallon", "fl oz": "fluid_ounce", "UK gal": "imperial_gallon", "UK pint": "imperial_pint", "bbl": "oil_barrel", "acre ft": "43560*foot**3", "acre": "43560*foot**2", "yd^3": "yard**3", "drop": None, "board foot": "144*inch**3", "mil": "thou",
  "lb": "pound", "ton": "short_ton", "t": "metric_ton", "long ton": "long_ton", "grain": "grain", "troy oz": "troy_ounce", "dram": "dram", "u": "atomic_mass_constant", "min": "minute", "hr": "hour", "yr": None, "month": None, "decade": None, "century": None,
  "mph": "mile/hour", "knot": "knot", "mach": None, "c": "speed_of_light", "gee": "standard_gravity", "Gal": "cm/s**2", "ozf": "ounce_force", "kip": "kip", "gf": "gram_force", "pdl": "poundal", "psf": "pound_force/foot**2", "ksi": "kpsi", "inHg": "inHg", "inH2O": "inH2O", "cal": "calorie", "kcal": "kilocalorie", "BTU": "Btu", "therm": None, "ton TNT": "ton_TNT", "ft lbf": "foot*pound_force",
  "ft*lb": "foot*pound_force", "in*lb": "inch*pound_force", "oz*in": "ounce_force*inch", "hp": "hp", "PS": "metric_horsepower", "BTU/hr": "Btu/hour", "ton refrigeration": "refrigeration_ton", "deg": "degree", "grad": "gon", "rpm": "rpm", "rev/s": "revolution/second", "bpm": None, "B": "byte", "KB": "kilobyte", "MB": "megabyte", "GB": "gigabyte", "TB": "terabyte", "Mbit": "megabit", "Gbit": "gigabit", "nibble": "4*bit",
  "Mbps": "megabit/s", "Gbps": "gigabit/s", "kbps": "kilobit/s", "bps": "bit/s", "MB/s": "megabyte/s", "GB/s": "gigabyte/s", "L/min": "liter/minute", "gpm": "gallon/minute", "cfm": "foot**3/minute", "cfs": "foot**3/second", "mL/s": "ml/s", "lb/ft^3": "pound/foot**3", "lb/in^3": "pound/inch**3", "lb/gal": "pound/gallon", "slug/ft^3": "slug/foot**3", "mAh": "milliampere*hour", "Ah": "ampere*hour", "V": "volt", "ohm": "ohm", "kohm": "kiloohm", "Mohm": "megaohm", "mohm": "milliohm", "F": "farad", "H": "henry", "gauss": "1e-4*tesla", "cP": "centipoise", "cSt": "centistokes", "ft candle": "foot_candle", "lx": "lux", "mpg": "mile/gallon", "UK mpg": "mile/imperial_gallon", "km/L": "km/liter", "L/100km": None, "molecules": "particle", "hand": "4*inch", "day": "day", "league": "3*mile", "week": "week", "oz": "ounce", "carat": "carat", "coulomb": "coulomb", "dyn": "dyne", "cup": "cup", "Hz": "1/s", "kHz": "1000/s", "MHz": "1e6/s", "GHz": "1e9/s"}
checked = worst = 0; skipped = []; wrong = []
for c in L.eval("U.cats").values():
    names = list(c["list"].values()); ref = names[0]
    if c["name"].startswith("Odd ones") or c["name"] == "Temperature": continue
    def val(n):
        e = MAP.get(n, n)
        try: return None if e is None else u(str(e).replace("^", "**"))
        except Exception: return None
    r = val(ref); rows = []
    for n in names:
        q = val(n)
        if q is None or r is None: skipped.append(n); continue
        try: want = (1 * q).to_base_units().magnitude / (1 * r).to_base_units().magnitude
        except Exception as e: skipped.append(n); continue
        got = L.globals().U.convert(1, n, ref); err = abs(got / want - 1); checked += 1; worst = max(worst, err)
        if err > 2e-5: wrong.append((n, got, want))
ok("units: %d conversions match pint" % checked, checked > 200 and not wrong, "worst difference %.1e %s" % (worst, wrong))
print("     not in pint, checked by hand:", ", ".join(skipped))
def read(t):
    r = L.eval("function(t) local r,e=U.read(t); if not r then return nil,e end return r.v end")(t); return r if not isinstance(r, tuple) else r[0]
for t, want in {"5'11\"": 1.8034, "5 ft 11 in": 1.8034, "65 mph": 29.0576, "3 cups + 2 tbsp": 0.000739338, "72 degF": 295.372, "1 1/2 in": 0.0381, "2.5e3 mm": 2.5, "10 km/h": 2.77778, "12 lbf*ft": 16.26982, "9.81 m/s^2": 9.81, "5 kg*m/s^2": 5, "1,250 ft": 381, "-40 degC": 233.15, "6 lb 4 oz": 2.834952, "100 kPa": 1e5, "3 MB": 2.4e7, "7 N/mm^2": 7e6, "20 in": 0.508, "4 m2": 4, "1 US gal": 0.003785412, "12 blorps": None, "5 ft + 3 lb": None}.items():
    g = read(t); ok("units: reads " + t, (g is None) if want is None else g is not None and abs(g / want - 1) < 1e-5, g)
cv = L.globals().U.convert
ok("units: temperatures", all(abs(a - b) < 1e-6 for a, b in [(cv(212, "degF", "degC"), 100), (cv(-40, "degC", "degF"), -40), (cv(0, "K", "degC"), -273.15), (cv(100, "degC", "degR"), 671.67)]))
ok("units: fuel economy flips over", abs(cv(30, "mpg", "L/100km") - 7.840486) < 1e-5 and abs(cv(7.840486, "L/100km", "mpg") - 30) < 1e-4)

# ---- Circuits ----
s = load("circuits"); L = s.lua
def cur(k): return L.eval("function(k) return U.solve(U.circ_now())[k].i end")(k)
L.execute("function U.circ_now() return TESTP end")
def solve(p): L.execute("TESTP = " + p); return lambda k: L.eval("U.solve(TESTP)")[k]
r = solve('{["0,0,0"]={t="b",v=9},["1,0,1"]={t="r",v=1000},["0,1,0"]={t="r",v=2000},["0,0,1"]={t="w"}}')
ok("circuits: series current", abs(abs(r("1,0,1").i) - 9 / 3000.202) < 1e-7, r("1,0,1").i); ok("circuits: divider voltage", abs(abs(r("0,1,0").v) - 6) < 2e-3)
r = solve('{["0,0,0"]={t="b",v=6},["0,0,1"]={t="w"},["1,0,1"]={t="w"},["0,1,0"]={t="r",v=100},["0,1,1"]={t="w"},["1,1,1"]={t="w"},["0,2,0"]={t="r",v=50}}')
ok("circuits: parallel branches", abs(abs(r("0,1,0").i) * 2 - abs(r("0,2,0").i)) < 1e-4 and abs(abs(r("0,0,0").i) - abs(r("0,1,0").i) - abs(r("0,2,0").i)) < 1e-9)
f = '{["0,0,0"]={t="b",v=9},["1,0,1"]={t="r",v=330},["0,1,0"]={t="l",v=1%s},["0,0,1"]={t="w"}}'
a, b = abs(solve(f % "")("0,1,0").i), abs(solve(f % ",f=true")("0,1,0").i)
ok("circuits: an LED only works one way", max(a, b) > 0.019 and min(a, b) < 1e-6, (a, b))
L.execute("U.circ.load(U.circ.EX[1][3])"); ok("circuits: the first example lights up", 0.015 < abs(L.eval('U.solve(U.circ.EX[1][3])["6,1,1"].i')) < 0.03)
ok("circuits: bulbs side by side are brighter", abs(L.eval('U.solve(U.circ.EX[2][3])["5,1,1"].i')) > 1.9 * abs(L.eval('U.solve(U.circ.EX[2][3])["3,0,1"].i')))
lg = L.globals().U.logic; T = lambda **k: L.table_from({n: bool(k.get(n)) for n in "ABCD"})
good = all(bool(lg(t, T(A=i & 1, B=i & 2, C=i & 4))) == bool(w(bool(i & 1), bool(i & 2), bool(i & 4))) for i in range(8) for t, w in {"A & B | C": lambda a, b, c: a and b or c, "A | B & C": lambda a, b, c: a or b and c, "A ^ B ^ C": lambda a, b, c: a ^ b ^ c, "!(A & B) | C": lambda a, b, c: not (a and b) or c, "(A ~& (A ~& B)) ~& (B ~& (A ~& B))": lambda a, b, c: a ^ b, "not a and b": lambda a, b, c: (not a) and b}.items())
ok("circuits: logic gates", good); ok("circuits: half typed logic is not an error", lg("A & (", T()) is None)

# ---- Shop ----
s = load("shop"); L = s.lua
eng = [(m[1], (m[2] - L.eval("U.shop.D")[m[4]]) / (1.299038 / m[3]) * 100) for m in L.eval("U.shop.I").values()]
ok("shop: every inch tap drill gives 60 to 85% thread", all(60 <= e <= 85 for _, e in eng), "%.0f to %.0f%%" % (min(e for _, e in eng), max(e for _, e in eng)))
ok("shop: inch holes are bigger than the screw", all(L.eval("U.shop.D")[m[6]] > L.eval("U.shop.D")[m[5]] > m[2] for m in L.eval("U.shop.I").values()))
ok("shop: metric holes grow in order", all(m[1] < m[4] < m[5] < m[6] for m in L.eval("U.shop.M").values()))
ok("shop: known wire sizes", abs(L.eval("U.shop.GAUGE[3][2][12]") - 0.0808) < 1e-4 and abs(L.eval("U.shop.GAUGE[3][2][24]") - 0.0201) < 1e-4 and abs(L.eval("U.shop.GAUGE[2][2][16]") - 0.0508) < 1e-4)

# ---- Putt: every hole can be finished, and no ball ever leaves the course ----
s = load("putt"); r = [(i, s.ev("U.putt.holes[%d][2]" % i), s.ev("U.putt.solve(%d,500)" % i)) for i in range(1, 19)]
ok("putt: all 18 holes can be done in par or better", all(0 < g <= p for _, p, g in r), [g for _, _, g in r])

# ---- Hot Seat: play whole games with random moves ----
for g in ("DOTS", "CHECK", "MANC", "SHIPS", "DRAW"):
    ends = 0
    for n in range(4):
        s = load("hotseat"); s.lua.execute("U.go(U.hot.%s())" % g); G = s.lua.globals()
        for step in range(60000):
            if s.lua.eval("U.top().hint and type(U.top().hint)=='string' and U.top().hint:find('play again')~=nil"): ends += 1; break
            if g == "SHIPS" and step < 40: G.sim_key("charIn", "r")
            if g == "DRAW": s.run(300); G.sim_key(random.choice(["tabKey", "backspaceKey"]))
            if g == "CHECK": s.lua.execute("local g=U.checkers; local L={}; if g.pick then for _,m in ipairs(g.pick.m) do L[#L+1]={m[1],m[2]} end else for y=1,8 do for x=1,8 do local v=g.b[y][x]; if v>0 and (v-1)%2+1==g.turn and #g:moves(x,y)>0 then L[#L+1]={x,y} end end end end local c=L[math.random(#L)]; g.cx,g.cy=c[1],c[2]"); G.sim_key("enterKey"); continue
            G.sim_key("arrowKey", random.choice(["up", "down", "left", "right"]))
            if random.random() < .6: G.sim_key("enterKey")
            if g == "MANC": s.step(4, 110)
    ok("hot seat: %s games finish" % g, ends == 4, "%d of 4" % ends)

# ---- Fate ----
s = load("fate"); s.enter(); s.type("s"); s.type("7"); s.enter(); tally = {}
s.right(8)
for _ in range(400):
    s.lua.globals().sim_key("enterKey")
    top = s.lua.eval("U.top()").v
    for v in top.values(): tally[v] = tally.get(v, 0) + 1
ok("fate: a 7 sided die is fair", sorted(tally) == list(range(1, 8)) and max(tally.values()) / min(tally.values()) < 1.25, tally)

# ---- everything an app asks for can be typed on the CX keypad (sim.type refuses anything else) ----
s = load("units"); L = s.lua; names = [n for c in s.lua.eval("U.cats").values() for n in c["list"].values()]; fail = []
for fancy in (False, True):
    for n in names:
        s.esc()
        try: s.type("2 " + n, fancy)
        except AssertionError as e: fail.append((n, str(e))); continue
        if s.ev("U.top().err") or not s.ev("#U.top().rows"): fail.append((n, s.ev("U.top().err")))
ok("keypad: all %d units can be typed" % len(names), not fail, fail[:8])
for line, want in {"5 ft 11 in": 1.8034, "5 ft 11": 1.8034, "6 ft 2 to cm": 1.8796, "3 cups + 2 tbsp": 0.000739338, "10 kg per m^3": 10, "9.81 m/s^2": 9.81, "lbf*ft/s to W": 1.355818}.items():
    for fancy in (False, True):
        s.esc(); s.type(line, fancy); g = read(s.ev("U.top().text")); ok("keypad: units reads %s%s" % (line, " (math symbols)" if fancy else ""), g and abs(g / want - 1) < 1e-5, g)
s = load("circuits"); lg = s.lua.globals().U.logic; T = lambda **k: s.lua.table_from({n: bool(k.get(n)) for n in "ABCD"}); fail = []
s.lua.execute("U.go(U.logicLab)"); s.tab()
for r in list(s.ev("U.top().rows").values()) or []:
    s.lua.execute("U.logicLab.text=''")
    try: s.lua.globals().U.back(); s.type(r["sub"].replace("^", "^"))
    except AssertionError as e: fail.append((r["sub"], str(e)))
    if s.ev("U.logicLab.text") != r["sub"] or not s.ev("U.logicLab.e ~= nil"): fail.append((r["sub"], s.ev("U.logicLab.text")))
    s.lua.execute("U.go(U.logicLab)")
ok("keypad: every ready made circuit can be typed", not fail, fail)
same = [("A*B + C*(A^B)", "A & B | C & (A ^ B)"), ("-(A^B)", "!(A ^ B)"), ("A nand B", "!(A & B)"), ("A nor B", "!(A | B)"), ("A and not B or C", "A & !B | C"), ("A xor B", "A ^ B"), ("(A nand (A nand B)) nand (B nand (A nand B))", "A ^ B")]
ok("keypad: logic words and keys mean the same as the symbols", all(bool(lg(a, T(A=i & 1, B=i & 2, C=i & 4))) == bool(lg(b, T(A=i & 1, B=i & 2, C=i & 4))) and lg(a, T()) is not None for a, b in same for i in range(8)))
s = load("shop"); s.down(2); s.enter(); s.down(0); hits = {}
for t, want in {"5.1": 0.2008, "0.201 in": 0.201, "13/64": 0.2031, "n7": 0.201, "n 29": 0.136, "F": 0.257, "1/4 in": 0.25}.items():
    s.lua.execute("U.top().text='' U.top().fresh=nil"); s.type(t); hits[t] = (round(s.ev("U.top().v"), 4), want)
ok("keypad: drill finder", all(abs(a - b) < 6e-4 for a, b in hits.values()), hits)
s = load("cram"); n0 = s.ev("0"); s.up(); s.enter(); s.type("Physics"); s.enter(); s.enter()
for a, b in (("Force", "m a"), ("Work", "F d")): s.type(a); s.enter(); s.type(b); s.enter()
s.esc(); ok("keypad: cram cards go in one side at a time", s.has("2 CARDS") and s.has("Force") and s.has("m a"), s.texts()[:12])

# ---- saving, and random button mashing on everything ----
for name in ("fate", "units", "cast", "putt", "pet", "hotseat", "shop", "circuits", "cram"):
    s = load(name); G = s.lua.globals(); n = 0
    try:
        for n in range(6000):
            k = random.random()
            if k < .42: G.sim_key("arrowKey", random.choice(["up", "down", "left", "right"]))
            elif k < .70: G.sim_key("enterKey")
            elif k < .76: G.sim_key("escapeKey")
            elif k < .79: G.sim_key("tabKey")
            elif k < .82: G.sim_key("backspaceKey")
            elif k < .94: G.sim_key("charIn", random.choice(list("abcdefklmnoprsvwyz0123456789+-=/*^.&|!() '\"")))
            else: G.sim_key("mouseDown", random.randint(0, 317), random.randint(0, 211)); G.sim_key("mouseMove", random.randint(0, 317), random.randint(0, 211))
            s.step(1, random.choice([30, 60, 120]))
        ok(name + ": 6000 random presses", True)
    except Exception as e: ok(name + ": 6000 random presses", False, "%d %s" % (n, str(e)[:300]))
    # reopen the document: what was stored must load again
    try:
        t = load(name)
        for k, v in s.lua.eval("SIM_STORE").items(): t.lua.eval("SIM_STORE")[k] = v
        src = open("/tmp/_%s.lua" % name, encoding="latin-1").read(); t.lua.execute("on = {}\n" + src); t.lua.eval("on.construction")(); t.step(3); t.paint(); ok(name + ": reopens with its save", True)
    except Exception as e: ok(name + ": reopens with its save", False, str(e)[:300])
print("\n%s" % ("ALL PASS" if not bad else "FAILED: " + ", ".join(bad))); sys.exit(bool(bad))
