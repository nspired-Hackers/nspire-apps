-- Units : type a measurement, see it in everything else.   65 mph    5 ft 11 in    lbf*ft/s to W    3 cups + 2 tbsp
local C, W = U.C, U.W
C.bg = { 14, 26, 30 }; C.card = { 26, 46, 52 }; C.sel = { 38, 70, 78 }; C.line = { 60, 100, 108 }; C.dim = { 160, 192, 196 }; C.acc = { 64, 214, 190 }; C.accText = { 4, 34, 30 }
-- dimensions: length mass time current temperature amount light data angle people
local D = { m = 1, g = 2, s = 3, A = 4, K = 5, mol = 6, cd = 7, bit = 8, rad = 9 }
local ND = 9
local units, cats = {}, {}
local function zero() local t = {}; for i = 1, ND do t[i] = 0 end return t end
local function base(sym, f) local d = zero(); d[D[sym]] = 1; return { f = f or 1, d = d } end
for k in pairs(D) do units[k] = base(k) end
units.g.f = 1e-3                                   -- kilograms inside
local PRE = { Q = 1e30, R = 1e27, Y = 1e24, Z = 1e21, E = 1e18, P = 1e15, T = 1e12, G = 1e9, M = 1e6, k = 1e3, h = 100, da = 10, d = 0.1, c = 0.01, m = 1e-3, u = 1e-6, n = 1e-9, p = 1e-12, f = 1e-15, a = 1e-18, z = 1e-21, y = 1e-24, ["\194\181"] = 1e-6,
  quetta = 1e30, ronna = 1e27, yotta = 1e24, zetta = 1e21, exa = 1e18, peta = 1e15, tera = 1e12, giga = 1e9, mega = 1e6, kilo = 1e3, hecto = 100, deca = 10, deci = 0.1, centi = 0.01, milli = 1e-3, micro = 1e-6, nano = 1e-9, pico = 1e-12, femto = 1e-15, atto = 1e-18, Ki = 1024, Mi = 1024 ^ 2, Gi = 1024 ^ 3, Ti = 1024 ^ 4, Pi = 1024 ^ 5 }
local okpre = {}
for w in ("m g s A K mol cd bit b B N J W Pa Hz V C F ohm S H T Wb L l lm lx Bq Gy Sv eV cal pc yr t bar P St Wh rad byte bytes bits meter meters metre metres gram grams liter liters litre litres watt watts volt volts amp amps joule joules newton newtons pascal hertz second seconds calorie calories ton tons tonne tonnes parsec parsecs bps Bps ly ohms farad farads"):gmatch("%S+") do okpre[w] = true end

local function find(s)
  if units[s] then return units[s] end
  for n = math.min(6, #s - 1), 1, -1 do
    local p, r = PRE[s:sub(1, n)], s:sub(n + 1)
    if p and okpre[r] and units[r] and (n > 2 or #r <= 4 or r == "byte") then return { f = units[r].f * p, d = units[r].d } end
    if p and n > 2 and units[r] and okpre[r] then return { f = units[r].f * p, d = units[r].d } end
  end
  local low = s:lower(); if units[low] then return units[low] end
  if #s > 3 and s:sub(-1) == "s" then return find(s:sub(1, -2)) end
  return units[s:upper()]
end
-- a unit expression: kg*m/s^2, lbf ft / s, m2, 1/s
local function uexp(s)
  s = s:gsub("\194\178", "^2"):gsub("\194\179", "^3"):gsub("\194\183", "*"):gsub("\195\151", "*"):gsub("%*%*", "^"):gsub("%s+per%s+", "/"):gsub("%s*([%*/%^%(%)])%s*", "%1"):gsub("^%s+", ""):gsub("%s+$", "")
  local p, f, d = 1, 1, zero()
  local function atom()
    if s:sub(p, p) == "(" then
      local depth, q = 1, p + 1
      while q <= #s and depth > 0 do local c = s:sub(q, q); if c == "(" then depth = depth + 1 elseif c == ")" then depth = depth - 1 end q = q + 1 end
      if depth > 0 then return nil end
      local u = uexp(s:sub(p + 1, q - 2)); p = q; return u
    end
    local a, b, num = s:find("^(%d+%.?%d*[eE]?[%+%-]?%d*)", p)
    if a then p = b + 1; local v = tonumber(num); return v and { f = v, d = zero() } end
    a, b = s:find("^[%a\128-\255%%\"'_][%a\128-\255_]*", p); if not a then return nil end
    p = b + 1
    -- names with spaces or digits (US gal, inH2O, nautical mile)
    local best, bp = find(s:sub(a, b)), p
    for q = math.min(#s, a + 22), b + 1, -1 do local w = s:sub(a, q); if units[w] then best = units[w]; bp = q + 1 break elseif units[w:lower()] then best = units[w:lower()]; bp = q + 1 break end end
    p = bp; return best
  end
  local sign = 1
  while p <= #s do
    local c = s:sub(p, p)
    if c == "*" or c == " " then sign = c == "*" and 1 or sign; p = p + 1 elseif c == "/" then sign = -1; p = p + 1 end
    local u = atom(); if not u then return nil end
    if u.off or u.inv then if p <= #s or f ~= 1 or sign < 0 then u = { f = u.f, d = u.d } else return u end end
    local a, b, e = s:find("^%^?%(?([%+%-]?%d+%.?%d*)%)?", p)
    if a then p = b + 1; e = tonumber(e) else e = 1 end
    e = e * sign; f = f * u.f ^ e; for i = 1, ND do d[i] = d[i] + u.d[i] * e end
    if s:sub(p, p) == " " and sign < 0 and not s:sub(p + 1):find("^[%*/]") then sign = -1 end
  end
  return { f = f, d = d }
end
U.uexp = uexp
local function same(a, b) for i = 1, ND do if math.abs(a.d[i] - b.d[i]) > 1e-9 then return false end end return true end

-- the list: category | name=definition, first name is the one shown
local function def(cat, text)
  local c = { name = cat, list = {} }; cats[#cats + 1] = c
  for item in text:gmatch("%s*([^;]+)%s*;") do
    local names, d = item:match("^(.-)%s*=%s*(.+)$"); local u, show = nil, nil
    local flag, a, b = d:match("^(%a+):([%d%.%-/]+),?([%d%.%-]*)$")
    if flag == "off" then local n, m = a:match("^(%d+)/(%d+)$"); u = { f = n and n / m or tonumber(a), d = units.K.d, off = tonumber(b) }
    elseif flag == "inv" then u = { f = 0, d = nil, inv = true }
    else u = uexp(d) end
    if not u then error("bad unit " .. item) end
    for n in names:gmatch("[^,]+") do n = n:gsub("^%s+", ""):gsub("%s+$", ""); show = show or n; if not units[n] or units[n].f ~= u.f then units[n] = u end end
    c.list[#c.list + 1] = show
  end
  c.d = units[c.list[1]] or uexp(c.list[1])
end
units.kg = { f = 1, d = units.g.d }; units.km = { f = 1000, d = units.m.d }; units.cm = { f = 0.01, d = units.m.d }; units.mm = { f = 1e-3, d = units.m.d }
def("Length", "m,meter,metre=1 m; cm=0.01 m; mm=0.001 m; km,kilometer=1000 m; in,inch,inches,\"=0.0254 m; ft,foot,feet,'=0.3048 m; yd,yard=0.9144 m; mi,mile=1609.344 m; um,micron=1e-6 m; nm=1e-9 m; nmi,nautical mile=1852 m; mil,thou=2.54e-5 m; fathom=1.8288 m; furlong=201.168 m; chain=20.1168 m; rod=5.0292 m; league=4828.032 m; hand=0.1016 m; angstrom=1e-10 m; AU,au=149597870700 m; ly,lightyear,light year=9460730472580800 m; pc,parsec=3.0856775814913673e16 m; point,pt font=3.527777777777778e-4 m; cubit=0.4572 m; ")
def("Area", "m^2=1 m^2; km^2=1e6 m^2; cm^2=1e-4 m^2; mm^2=1e-6 m^2; in^2,sq in,sqin=0.00064516 m^2; ft^2,sq ft,sqft=0.09290304 m^2; yd^2,sq yd=0.83612736 m^2; mi^2,sq mi=2589988.110336 m^2; acre=4046.8564224 m^2; ha,hectare=10000 m^2; barn=1e-28 m^2; ")
def("Volume", "L,l,liter,litre=0.001 m^3; mL,ml,cc=1e-6 m^3; m^3=1 m^3; cm^3=1e-6 m^3; in^3,cu in=1.6387064e-5 m^3; ft^3,cu ft=0.028316846592 m^3; yd^3,cu yd=0.764554857984 m^3; gal,gallon,US gal=0.003785411784 m^3; qt,quart=9.46352946e-4 m^3; pint,pints=4.73176473e-4 m^3; cup=2.365882365e-4 m^3; fl oz,floz,fluid ounce=2.95735295625e-5 m^3; tbsp,tablespoon=1.478676478125e-5 m^3; tsp,teaspoon=4.92892159375e-6 m^3; UK gal,imperial gallon,impgal=0.00454609 m^3; UK pint=5.6826125e-4 m^3; bbl,oil barrel,barrel=0.158987294928 m^3; bushel=0.03523907016688 m^3; acre ft,acre foot=1233.48183754752 m^3; drop=5e-8 m^3; board foot=0.002359737216 m^3; ")
def("Mass", "kg,kilogram=1 kg; g,gram=0.001 kg; mg=1e-6 kg; ug,mcg=1e-9 kg; lb,lbs,lbm,pound,pounds=0.45359237 kg; oz,ounce=0.028349523125 kg; ton,short ton=907.18474 kg; t,tonne,metric ton=1000 kg; long ton=1016.0469088 kg; stone=6.35029318 kg; slug=14.593902937206364 kg; grain,gr=6.479891e-5 kg; carat,ct=2e-4 kg; troy oz,ozt=0.0311034768 kg; dram=0.0017718451953125 kg; u,amu,dalton,Da=1.6605390666e-27 kg; ")
def("Time", "s,sec,second=1 s; min,minute=60 s; hr,h,hour=3600 s; day,d=86400 s; week,wk=604800 s; month=2629746 s; yr,year=31556952 s; ms=0.001 s; us=1e-6 s; ns=1e-9 s; decade=315569520 s; century=3155695200 s; fortnight=1209600 s; ")
def("Temperature", "degC,C temp,celsius,\194\176C=off:1,273.15; degF,fahrenheit,\194\176F=off:5/9,255.3722222222222; K,kelvin=1 K; degR,rankine=off:5/9,0; ")
def("Speed", "m/s=1 m/s; km/h,kph,kmh=0.2777777777777778 m/s; mph,mi/h=0.44704 m/s; ft/s,fps=0.3048 m/s; knot,kn,kt,knots=0.5144444444444445 m/s; mach=340.29 m/s; c,speed of light=299792458 m/s; in/s,ips=0.0254 m/s; ft/min,fpm=0.00508 m/s; mm/s=0.001 m/s; km/s=1000 m/s; ")
def("Acceleration", "m/s^2=1 m/s^2; gee,g0,gravity=9.80665 m/s^2; ft/s^2=0.3048 m/s^2; Gal,galileo=0.01 m/s^2; ")
def("Force", "N,newton=1 kg*m/s^2; kN=1000 kg*m/s^2; lbf,pound force=4.4482216152605 kg*m/s^2; kgf,kilogram force,kp=9.80665 kg*m/s^2; ozf=0.27801385095378125 kg*m/s^2; dyn,dyne=1e-5 kg*m/s^2; kip=4448.2216152605 kg*m/s^2; gf=0.00980665 kg*m/s^2; pdl,poundal=0.138254954376 kg*m/s^2; ")
def("Pressure", "Pa,pascal=1 N/m^2; kPa=1000 N/m^2; MPa=1e6 N/m^2; GPa=1e9 N/m^2; bar=1e5 N/m^2; mbar=100 N/m^2; psi=6894.757293168361 N/m^2; ksi=6894757.293168361 N/m^2; psf=47.88025898033584 N/m^2; atm=101325 N/m^2; torr=133.32236842105263 N/m^2; mmHg=133.322387415 N/m^2; inHg=3386.388640341 N/m^2; inH2O=249.08891 N/m^2; ")
def("Energy", "J,joule=1 N*m; kJ=1000 N*m; MJ=1e6 N*m; Wh=3600 N*m; kWh=3.6e6 N*m; cal,calorie=4.184 N*m; kcal,Cal,food calorie=4184 N*m; BTU,Btu,btu=1055.05585262 N*m; eV=1.602176634e-19 N*m; erg=1e-7 N*m; ft lbf,ft*lbf=1.3558179483314004 N*m; therm=105505585.262 N*m; ton TNT,tTNT=4.184e9 N*m; ")
def("Torque", "N*m,Nm=1 N*m; ft*lb,ft lb,lbft,ftlb,lb ft=1.3558179483314004 N*m; in*lb,in lb,inlb,lb in=0.1129848290276167 N*m; oz*in,oz in,ozin=0.00706155181422604 N*m; kgf*cm,kg cm=0.0980665 N*m; kgf*m=9.80665 N*m; ")
def("Power", "W,watt=1 J/s; kW=1000 J/s; MW=1e6 J/s; hp,horsepower=745.6998715822702 J/s; PS,metric hp=735.49875 J/s; BTU/hr,BTU/h=0.2930710701722222 J/s; ft*lbf/s=1.3558179483314004 J/s; ton refrigeration,TR=3516.8528420667 J/s; ")
def("Angle", "rad,radian=1 rad; deg,degree,\194\176=0.017453292519943295 rad; grad,gon=0.015707963267948967 rad; turn,rev,revolution=6.283185307179586 rad; arcmin=2.908882086657216e-4 rad; arcsec=4.84813681109536e-6 rad; mrad=0.001 rad; ")
def("Rotation", "rpm,RPM=0.10471975511965977 rad/s; rad/s=1 rad/s; deg/s=0.017453292519943295 rad/s; rev/s,rps=6.283185307179586 rad/s; ")
def("Frequency", "Hz,hertz=1/s; kHz=1000/s; MHz=1e6/s; GHz=1e9/s; bpm=0.016666666666666666/s; ")
def("Data", "B,byte=8 bit; KB,kB=8000 bit; MB=8e6 bit; GB=8e9 bit; TB=8e12 bit; KiB=8192 bit; MiB=8388608 bit; GiB=8589934592 bit; TiB=8796093022208 bit; bit=1 bit; Mbit,Mb=1e6 bit; Gbit,Gb=1e9 bit; nibble=4 bit; ")
def("Data speed", "Mbps=1e6 bit/s; Gbps=1e9 bit/s; kbps=1000 bit/s; bps=1 bit/s; MB/s=8e6 bit/s; GB/s=8e9 bit/s; ")
def("Flow", "L/min,lpm=1.6666666666666667e-5 m^3/s; m^3/s=1 m^3/s; m^3/h=2.777777777777778e-4 m^3/s; gpm,gal/min=6.30901964e-5 m^3/s; cfm,CFM=4.719474432e-4 m^3/s; cfs=0.028316846592 m^3/s; mL/s=1e-6 m^3/s; ")
def("Density", "kg/m^3=1 kg/m^3; g/cm^3,g/cc,g/mL=1000 kg/m^3; lb/ft^3,pcf=16.018463373960138 kg/m^3; lb/in^3=27679.904710203125 kg/m^3; lb/gal=119.82642731689663 kg/m^3; slug/ft^3=515.3788183931961 kg/m^3; ")
def("Electric charge", "coulomb=1 A*s; mAh=3.6 A*s; Ah=3600 A*s; ")
def("Current", "A,amp,ampere=1 A; mA=0.001 A; uA=1e-6 A; kA=1000 A; ")
def("Voltage", "V,volt=1 W/A; mV=0.001 W/A; kV=1000 W/A; uV=1e-6 W/A; ")
def("Resistance", "ohm,\206\169=1 V/A; kohm,k\206\169=1000 V/A; Mohm,M\206\169=1e6 V/A; mohm=0.001 V/A; ")
def("Capacitance", "F,farad=1 A*s/V; mF=0.001 A*s/V; uF=1e-6 A*s/V; nF=1e-9 A*s/V; pF=1e-12 A*s/V; ")
def("Inductance", "H,henry=1 V*s/A; mH=0.001 V*s/A; uH=1e-6 V*s/A; ")
def("Magnetism", "tesla=1 V*s/m^2; gauss=1e-4 V*s/m^2; mT=0.001 V*s/m^2; ")
def("Viscosity", "Pa*s=1 N*s/m^2; cP,centipoise=0.001 N*s/m^2; poise=0.1 N*s/m^2; lbf*s/ft^2=47.88025898033584 N*s/m^2; ")
def("Kinematic viscosity", "m^2/s=1 m^2/s; cSt=1e-6 m^2/s; stokes=1e-4 m^2/s; ft^2/s=0.09290304 m^2/s; ")
def("Light", "lx,lux=1 cd/m^2; ft candle,fc=10.763910416709722 cd/m^2; ")
def("Fuel economy", "mpg,mi/gal=425143.70743027202 m^-2; km/L=1e6 m^-2; L/100km,L/100 km=inv:1; UK mpg=354006.18993464 m^-2; ")
def("Amount", "mol,mole=1 mol; mmol=0.001 mol; molecules=1.6605390671738466e-24 mol; ")
def("Odd ones: length", "smoot=1.7018 m; banana=0.18 m; football field=109.728 m; marathon=42195 m; Eiffel tower,eiffel=330 m; school bus=12 m; TI-Nspire,nspire=0.2 m; credit card=0.0856 m; beard second=5e-9 m; ")
def("Odd ones: mass", "elephant=5400 kg; bowling ball=6.8 kg; paperclip=0.001 kg; penny=0.0025 kg; jug of milk=3.9 kg; ")
def("Odd ones: time", "moment=90 s; jiffy=0.01 s; dog year=4508136 s; microcentury=3155.6952 s; movie=7200 s; ")
def("Odd ones: volume", "Olympic pool,olympic pool=2500 m^3; bathtub=0.3 m^3; soda can=3.55e-4 m^3; shot=4.436e-5 m^3; ")
for _, w in ipairs({ "\"", "'" }) do units[w] = units[w] or find(w) end
units.C = units.degC; units.F0 = nil; local FARAD = units.F
units["L/100km"].d = units.mpg.d; units["L/100 km"].d = units.mpg.d

local function base_of(v, u) if u.inv then return 1e8 / v / 1 elseif u.off then return v * u.f + u.off end return v * u.f end
local function out_of(b, u) if u.inv then return 1e8 / b elseif u.off then return (b - u.off) / u.f end return b / u.f end
function U.fmt(v)
  if v ~= v or v == math.huge or v == -math.huge then return "none" end
  local a = math.abs(v); if a == 0 then return "0" end
  local s
  if a >= 1e9 or a < 1e-4 then s = string.format("%.6g", v):gsub("e%+?(%-?)0*(%d)", "e%1%2") return s end
  local dec = U.clamp(6 - math.floor(math.log10(a)), 0, 9); s = string.format("%." .. dec .. "f", v); if s:find("%.") then s = s:gsub("0+$", ""):gsub("%.$", "") end
  local i, f = s:match("^(%-?%d+)(.*)$"); i = i:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(%-?),", "%1"); return i .. f
end
local function num(s) local n = tonumber(s); if n then return n end local w, a, b = s:match("^(%d+)%s+(%d+)/(%d+)$"); if w then return w + a / b end a, b = s:match("^(%d+)/(%d+)$"); if a then return a / b end end
-- "3 ft 6 in to cm" -> { v = value in base units, u = unit, to = unit }
function U.read(line)
  line = line:gsub("\226\136\146", "-"):gsub("(%d),(%d%d%d)", "%1%2"):gsub("^%s+", ""):gsub("%s+$", "")
  local left, to = line:match("^(.-)%s+to%s+(.+)$"); if not left then left, to = line:match("^(.-)%s+in%s+([%a/%*%^%d%s]+)$"); if left and (not left:find("%a") or not uexp(to)) then left = nil end end
  if not left then left, to = line:match("^(.-)%s*[=\226>]+%s*(.+)$") end
  left = left or line
  local tot, u0, pos, op = nil, nil, 1, 1
  left = left .. " "
  while true do
    local a, b = left:find("^%s*[%+&,]?%s*", pos); pos = b + 1; if pos > #left then break end
    local neg = 1; if left:sub(pos, pos) == "-" then neg = -1; pos = pos + 1; pos = select(2, left:find("^%s*", pos)) + 1 end
    local v; local x, y, n = left:find("^(%d+%s+%d+/%d+)", pos); if not x then x, y, n = left:find("^(%d+/%d+)", pos) end
    if not x then x, y, n = left:find("^(%d*%.?%d+[eE][%+%-]?%d+)", pos) end
    if not x then x, y, n = left:find("^(%d+%.?%d*)", pos) end; if not x then x, y, n = left:find("^(%.%d+)", pos) end
    if x then v = num(n); pos = y + 1 else v = 1 end
    -- the unit runs until the next plain number that starts a new part
    local q = pos
    while q <= #left do
      local s_, e_ = left:find("[%s%+%-\"'][%s%+%-]*%.?%d", q); if not s_ then q = #left + 1 break end
      local lead = left:sub(pos, s_):gsub("%s+$", ""); if lead ~= "" and uexp(lead) and not left:sub(s_, e_):find("^%-%d") then q = left:sub(s_, s_):find("[\"']") and s_ + 1 or s_ break end q = e_ + 1
    end
    local us = left:sub(pos, q - 1):gsub("^%s+", ""):gsub("%s+$", ""); pos = q
    if us == "" and u0 and math.abs(u0.f - 0.3048) < 1e-9 and same(u0, units.m) then us = "in" end   -- 5 ft 11
    if us == "" then return nil, "Add a unit, like 65 mph" end
    local u = uexp(us); if not u then return nil, "I do not know \"" .. us .. "\"" end
    if u0 and not same(u, u0) then return nil, "Those do not add up" end
    tot = (tot or 0) + base_of(v * neg, (u.off and tot) and { f = u.f, d = u.d } or u); u0 = u0 or u
  end
  if not u0 then return nil, "Type a number and a unit" end
  local t; if to then t = uexp(to); if not t then return nil, "I do not know \"" .. to .. "\"" end; if not same(t, u0) then return nil, "Those measure different things" end end
  return { v = tot, u = u0, to = t, toName = to }
end
local function matches(u) local r = {}; for _, c in ipairs(cats) do local w = units[c.list[1]] or uexp(c.list[1]); if same(w, u) then r[#r + 1] = c end end return r end
U.cats, U.matches, U.unit = cats, matches, function(n) return units[n] or uexp(n) end
U.convert = function(v, a, b) return out_of(base_of(v, U.unit(a)), U.unit(b)) end

local S = U.load("units", { hist = {} })
local main = { title = "Units", text = "65 mph", top = 0, sel = 0, live = true, hint = "tab: browse   up/down: scroll   enter: copy   esc: clear" }
function main:open() self:work() end
function main:work()
  self.top = 0; self.sel = 0; self.rows = {}; self.err = nil; self.big = nil
  if self.text:gsub("%s", "") == "" then return end
  local r, e = U.read(self.text); if not r then self.err = e return end
  if r.to then self.big = { U.fmt(out_of(r.v, r.to)), r.toName } end
  local ms = matches(r.u); self.kind = ms[1] and ms[1].name or "Something new"
  for _, c in ipairs(ms) do
    if #ms > 1 then self.rows[#self.rows + 1] = { head = c.name } end
    for _, n in ipairs(c.list) do self.rows[#self.rows + 1] = { n = n, v = U.fmt(out_of(r.v, U.unit(n))) } end
  end
  if #ms == 0 then
    local s = {}; local N = { "m", "kg", "s", "A", "K", "mol", "cd", "bit", "rad" }; for i = 1, ND do if r.u.d[i] ~= 0 then s[#s + 1] = N[i] .. (r.u.d[i] ~= 1 and "^" .. r.u.d[i] or "") end end
    self.rows = { { n = #s > 0 and table.concat(s, "*") or "(just a number)", v = U.fmt(r.v) } }
  end
end
function main:char(c) if #self.text < 60 then if self.fresh then self.text = ""; self.fresh = nil end self.text = self.text .. c; self:work() end end
function main:del() self.fresh = nil; self.text = self.text:gsub("[%z\1-\127\194-\244][\128-\191]*$", ""); self:work() end
function main:esc() self.text = ""; self:work() end
function main:arrow(k)
  if k == "left" or k == "right" then k = k == "left" and "up" or "down"; for _ = 1, 5 do self:arrow(k) end return end
  local n = #self.rows; if n == 0 then return end
  repeat self.sel = self.sel + (k == "up" and -1 or 1); if self.sel < 1 then self.sel = n elseif self.sel > n then self.sel = 1 end until not self.rows[self.sel].head
end
function main:enter()
  local r = self.rows and self.rows[self.sel]
  if r and r.v then clipboard.addText((r.v:gsub(",", ""))); U.toast("Copied " .. r.v)
  elseif not self.err and self.text ~= "" then for i, h in ipairs(S.hist) do if h == self.text then table.remove(S.hist, i) break end end table.insert(S.hist, 1, self.text); S.hist[13] = nil; U.save("units", S); self.fresh = true; U.toast("Saved to recent") end
end
function main:paint(gc)
  U.box(gc, 6, 26, W - 12, 26, 7, C.card); gc:setFont("sansserif", "b", 12)
  local s = self.text; while #s > 1 and gc:getStringWidth(s .. "|") > W - 36 do s = s:sub(2) end
  if s == "" then U.text(gc, "Try  5 ft 11 in  or  3 cups to mL", 16, 30, C.line, 12) end
  U.text(gc, s .. (math.floor(U.now() / 450) % 2 == 0 and "|" or ""), 16, 30, C.text, 12, "b")
  local y0 = 56
  if self.big then gc:setFont("sansserif", "b", 16); U.text(gc, U.fit(gc, "= " .. self.big[1] .. " " .. self.big[2], W - 24), W / 2, 55, C.acc, 16, "b", 0); y0 = 80 end
  if self.err then U.text(gc, self.err, W / 2, 104, C.dim, 11, "r", 0) return end
  if not self.rows then return end
  local vis = math.floor((196 - y0) / 17)
  if self.sel > 0 then if self.sel <= self.top then self.top = math.max(0, self.sel - 1) elseif self.sel > self.top + vis then self.top = self.sel - vis end end
  for i = self.top + 1, math.min(#self.rows, self.top + vis) do
    local r, y = self.rows[i], y0 + (i - self.top - 1) * 17
    if r.head then U.text(gc, r.head:upper(), 14, y + 4, C.acc, 7, "b")
    else
      if i == self.sel then U.box(gc, 6, y, W - 18, 17, 5, C.sel) end
      U.text(gc, r.v, 176, y + 1, C.text, 11, "b", 1); U.text(gc, r.n, 186, y + 1, C.dim, 11)
    end
  end
  if #self.rows > vis then local h = 196 - y0; U.rect(gc, W - 5, y0 + (h - 24) * self.top / (#self.rows - vis), 3, 24, C.line) end
end
function main:tab()
  U.go(U.menu("Browse", function()
    local r = {}
    if #S.hist > 0 then r[1] = { text = "RECENT", head = true }; for _, h in ipairs(S.hist) do r[#r + 1] = { text = h, act = function() U.back(); main.text = h; main:work() end } end end
    r[#r + 1] = { text = "EVERY KIND OF UNIT", head = true }
    for _, c in ipairs(cats) do r[#r + 1] = { text = c.name, right = #c.list, act = function()
      U.go(U.menu(c.name, function() local q = {}; for _, n in ipairs(c.list) do q[#q + 1] = { text = n, act = function() U.back(); U.back(); main.text = "1 " .. n; main:work() end } end return q end)) end } end
    return r
  end))
end
main.right = function() return main.kind and not main.err and main.text ~= "" and main.kind or nil end
function U.start() U.go(main) end
