-- Circuits : wire up batteries, resistors, LEDs, bulbs and switches and watch the current. Plus a logic gate lab.
local C, W, H = U.C, U.W, U.H
C.bg = { 16, 36, 34 }; C.card = { 28, 56, 52 }; C.sel = { 44, 84, 78 }; C.line = { 70, 118, 110 }; C.dim = { 164, 204, 196 }; C.acc = { 255, 214, 74 }; C.accText = { 40, 32, 0 }
local NX, NY, SX, SY, X0, Y0 = 9, 5, 34, 32, 23, 38
local S = U.load("circ", { parts = {}, logic = "A * B" })
local KIND = { w = { "Wire" }, b = { "Battery", "V", { 1.5, 3, 4.5, 5, 6, 9, 12, 24 }, 9 }, r = { "Resistor", "ohm", { 10, 47, 100, 220, 330, 470, 1000, 2200, 4700, 10000, 47000, 100000 }, 330 }, l = { "LED" }, p = { "Bulb", "ohm", { 5, 10, 20, 50 }, 20 }, s = { "Switch" } }
local LEDC = { { 255, 70, 60 }, { 90, 230, 90 }, { 90, 150, 255 }, { 255, 220, 80 } }; local LEDV = { 1.9, 2.1, 3, 2 }
local function key(x, y, d) return x .. "," .. y .. "," .. d end           -- d 0: goes right, 1: goes down
local parts = S.parts
local function keep() S.parts = parts; U.save("circ", S) end
local function ends(k) local x, y, d = k:match("(%d+),(%d+),(%d)"); x, y, d = tonumber(x), tonumber(y), tonumber(d); return x, y, d, x + (d == 0 and 1 or 0), y + (d == 1 and 1 or 0) end
local function si(v, u) local a = math.abs(v); if a < 1e-9 then return "0 " .. u end if a >= 1e6 then return U.round(v / 1e6, 2) .. " M" .. u elseif a >= 1000 then return U.round(v / 1000, 2) .. " k" .. u elseif a >= 1 then return U.round(v, 2) .. " " .. u elseif a >= 1e-3 then return U.round(v * 1e3, 1) .. " m" .. u end return U.round(v * 1e6, 1) .. " u" .. u end

-- Solve every node voltage. Each part is a conductance g plus a source current from its own voltage e.
function U.solve(P)
  local id, n, list = {}, 0, {}
  for k, p in pairs(P) do
    local x, y, _, x2, y2 = ends(k); local a, b = x .. "," .. y, x2 .. "," .. y2
    for _, q in ipairs({ a, b }) do if not id[q] then n = n + 1; id[q] = n end end
    list[#list + 1] = { p = p, a = id[a], b = id[b], k = k }
  end
  local comp = {}; for i = 1, n do comp[i] = i end
  local function root(i) while comp[i] ~= i do i = comp[i] end return i end
  for _, e in ipairs(list) do if not (e.p.t == "s" and not e.p.on) and not e.p.dead then comp[root(e.a)] = root(e.b) end end
  local v = {}
  for pass = 1, 24 do
    local A = {}; for i = 1, n do A[i] = {}; for j = 1, n + 1 do A[i][j] = 0 end end
    for i = 1, n do if root(i) == i then A[i][i] = 1 end end
    for _, e in ipairs(list) do
      local p, g, s = e.p, 0, 0                                                -- current a to b = g * (va - vb) + s
      if p.t == "w" then g = 500 elseif p.t == "s" then g = p.on and 500 or 0 elseif p.t == "r" or p.t == "p" then g = 1 / p.v elseif p.t == "b" then g = 1 / 0.2; s = (p.f and -1 or 1) * p.v * g
      elseif p.t == "l" then if not p.dead then if e.on then g = 1 / 12; s = (p.f and 1 or -1) * LEDV[p.v] * g else g = 1e-8 end end end
      e.g, e.s = g, s; local a, b = e.a, e.b
      A[a][a] = A[a][a] + g; A[b][b] = A[b][b] + g; A[a][b] = A[a][b] - g; A[b][a] = A[b][a] - g; A[a][n + 1] = A[a][n + 1] - s; A[b][n + 1] = A[b][n + 1] + s
    end
    for c = 1, n do
      local m = c; for i = c + 1, n do if math.abs(A[i][c]) > math.abs(A[m][c]) then m = i end end A[c], A[m] = A[m], A[c]
      if math.abs(A[c][c]) > 1e-13 then for i = c + 1, n do local f = A[i][c] / A[c][c]; if f ~= 0 then for j = c, n + 1 do A[i][j] = A[i][j] - f * A[c][j] end end end end
    end
    for i = n, 1, -1 do local s = A[i][n + 1]; for j = i + 1, n do s = s - A[i][j] * v[j] end v[i] = math.abs(A[i][i]) > 1e-13 and s / A[i][i] or 0 end
    local same = true
    for _, e in ipairs(list) do if e.p.t == "l" and not e.p.dead then local d = (v[e.a] - v[e.b]) * (e.p.f and -1 or 1); local on_ = d > LEDV[e.p.v] - 1e-9; if on_ ~= (e.on or false) then e.on = on_; same = false end end end
    if same then break end
  end
  local out = {}; for _, e in ipairs(list) do local d = v[e.a] - v[e.b]; out[e.k] = { v = d, i = e.g * d + e.s, va = v[e.a], vb = v[e.b] } end
  return out
end
local R, short = {}, nil
local function run()
  for _ = 1, 6 do
    R = U.solve(parts); short = nil; local again
    for k, p in pairs(parts) do local q = R[k]; if p.t == "b" and math.abs(q.i) > 8 then short = true elseif p.t == "l" and not p.dead and math.abs(q.i) > 0.06 then p.dead = true; again = true; U.toast("Pop! That LED needed a resistor", "bad") end end
    if not again then break end
  end
end
local B = { live = true, x = 3, y = 2, d = 0, t = 0, title = "Circuits" }
B.hint = function() local p = parts[key(B.x, B.y, B.d)]; return p and (p.t == "s" and "enter: flip the switch   del: remove   tab: menu" or p.t == "w" and "del: remove   tab: menu   or press another part's letter" or "+/-: value   f: turn around   del: remove   tab: menu") or "w wire  b battery  r resistor  l LED  p bulb  s switch   tab: menu" end
B.right = function() local p = parts[key(B.x, B.y, B.d)]; if short then return "Short circuit!" end return p and KIND[p.t][1] or nil end
function B:arrow(k)
  -- hop to the nearest gap between dots in that direction
  local cx, cy = self.x + (self.d == 0 and 0.5 or 0), self.y + (self.d == 1 and 0.5 or 0); local dx, dy = k == "left" and -1 or k == "right" and 1 or 0, k == "up" and -1 or k == "down" and 1 or 0; local best, b = 1e9
  for x = 0, NX - 1 do for y = 0, NY - 1 do for d = 0, 1 do if (d == 0 and x < NX - 1) or (d == 1 and y < NY - 1) then
    local ex, ey = x + (d == 0 and 0.5 or 0) - cx, y + (d == 1 and 0.5 or 0) - cy; local f, s = ex * dx + ey * dy, math.abs(ex * dy) + math.abs(ey * dx)
    if f > 0.1 then local c = f + s * 2.1 + (d ~= self.d and 0.24 or 0); if c < best then best, b = c, { x, y, d } end end end end end end
  if b then self.x, self.y, self.d = unpack(b) end
end
function B:put(t) local k = key(self.x, self.y, self.d); local o = parts[k]; if o and o.t == t and t ~= "l" then o.f = not o.f or nil elseif o and o.t == "l" and t == "l" then o.v = o.v % 4 + 1; o.dead = nil else parts[k] = { t = t, v = t == "l" and 1 or KIND[t][4], on = t == "s" and true or nil } end run(); keep() end
function B:char(c)
  c = c:lower(); local k = key(self.x, self.y, self.d); local p = parts[k]
  if KIND[c] then self:put(c)
  elseif p and c == "f" then p.f = not p.f or nil; run(); keep()
  elseif p and (c == "+" or c == "-" or c == "\226\136\146") and KIND[p.t][3] then local L = KIND[p.t][3]; local i = 1; for j, v in ipairs(L) do if v == p.v then i = j end end p.v = L[U.clamp(i + (c == "+" and 1 or -1), 1, #L)]; run(); keep()
  elseif p and c == "v" and KIND[p.t][3] then U.ask("Value in " .. KIND[p.t][2], "", function(t) local m = ({ k = 1e3, K = 1e3, M = 1e6 })[t:sub(-1)]; local v = tonumber(m and t:sub(1, -2) or t); if v and v > 0 then p.v = v * (m or 1); run(); keep() else U.toast("Type a number above zero", "bad") end end, "4700 or 4.7k both work") end
end
function B:del() parts[key(self.x, self.y, self.d)] = nil; run(); keep() end
function B:enter() local p = parts[key(self.x, self.y, self.d)]; if not p then U.go(U.menu("Put here", { { text = "Wire", sub = "w", act = function() U.back(); self:put("w") end }, { text = "Battery", sub = "b", act = function() U.back(); self:put("b") end }, { text = "Resistor", sub = "r", act = function() U.back(); self:put("r") end }, { text = "LED", sub = "l   press l again to change color", act = function() U.back(); self:put("l") end }, { text = "Bulb", sub = "p", act = function() U.back(); self:put("p") end }, { text = "Switch", sub = "s", act = function() U.back(); self:put("s") end } })) elseif p.t == "s" then p.on = not p.on; run(); keep() elseif p.dead then p.dead = nil; run(); U.toast("Fresh LED") elseif KIND[p.t][3] then self:char("v") elseif p.t == "l" then self:put("l") end end
function B:click(mx, my) local best, b = 1e9; for x = 0, NX - 1 do for y = 0, NY - 1 do for d = 0, 1 do if (d == 0 and x < NX - 1) or (d == 1 and y < NY - 1) then local ex, ey = X0 + (x + (d == 0 and 0.5 or 0)) * SX - mx, Y0 + (y + (d == 1 and 0.5 or 0)) * SY - my; local q = ex * ex + ey * ey; if q < best then best, b = q, { x, y, d } end end end end end local same = b[1] == self.x and b[2] == self.y and b[3] == self.d; self.x, self.y, self.d = unpack(b); if same then self:enter() end end
function B:tick(dt) self.t = self.t + dt end
function B:paint(gc)
  for x = 0, NX - 1 do for y = 0, NY - 1 do U.disc(gc, X0 + x * SX, Y0 + y * SY, 1.6, C.line) end end
  local cx, cy = X0 + (self.x + (self.d == 0 and 0.5 or 0)) * SX, Y0 + (self.y + (self.d == 1 and 0.5 or 0)) * SY; U.box(gc, cx - (self.d == 0 and 17 or 10), cy - (self.d == 0 and 10 or 16), self.d == 0 and 34 or 20, self.d == 0 and 20 or 32, 6, C.sel)
  for k, p in pairs(parts) do
    local x, y, d, x2, y2 = ends(k); local a, b, c, e = X0 + x * SX, Y0 + y * SY, X0 + x2 * SX, Y0 + y2 * SY; local mx, my = (a + c) / 2, (b + e) / 2; local q = R[k] or { i = 0, v = 0 }
    local ux, uy = (c - a) / (d == 0 and SX or SY), (e - b) / (d == 0 and SX or SY); local L = d == 0 and SX or SY; local wire = { 214, 224, 220 }
    local function at(s, o) return a + ux * s - uy * (o or 0), b + uy * s + ux * (o or 0) end
    local function ln(s1, o1, s2, o2, col, pen) local p1, p2 = at(s1, o1); local p3, p4 = at(s2, o2); U.line(gc, p1, p2, p3, p4, col, pen) end
    if p.t == "w" then ln(0, 0, L, 0, wire, "medium")
    elseif p.t == "r" then ln(0, 0, 7, 0, wire, "medium"); ln(L - 7, 0, L, 0, wire, "medium"); local z = {}; for i = 0, 6 do local s = 7 + i * (L - 14) / 6; local px, py = at(s, (i == 0 or i == 6) and 0 or (i % 2 == 1 and -5 or 5)); z[#z + 1] = px; z[#z + 1] = py end gc:setPen("medium", "smooth"); U.col(gc, { 240, 180, 110 }); gc:drawPolyLine(z); gc:setPen("thin", "smooth")
    elseif p.t == "b" then local m = L / 2; ln(0, 0, m - 3, 0, wire, "medium"); ln(m + 3, 0, L, 0, wire, "medium"); local f = p.f and -1 or 1; ln(m + 3 * f, -9, m + 3 * f, 9, { 255, 110, 100 }, "medium"); ln(m - 3 * f, -5, m - 3 * f, 5, { 170, 200, 255 }, "thick")
    elseif p.t == "l" then local m = L / 2; local col = p.dead and { 90, 90, 90 } or LEDC[p.v]; local br = p.dead and 0 or U.clamp(math.abs(q.i) / 0.02, 0, 1); if br > 0.02 then U.disc(gc, mx, my, 9 + br * 6, U.mix(C.bg, col, 0.25 + br * 0.4)) end ln(0, 0, m - 6, 0, wire, "medium"); ln(m + 6, 0, L, 0, wire, "medium"); local f = p.f and -1 or 1; local p1, p2 = at(m - 6 * f, -7); local p3, p4 = at(m - 6 * f, 7); local p5, p6 = at(m + 6 * f, 0); U.poly(gc, { p1, p2, p3, p4, p5, p6, p1, p2 }, U.mix(U.mix(col, { 0, 0, 0 }, 0.45), col, br)); ln(m + 6 * f, -7, m + 6 * f, 7, wire, "medium"); if p.dead then ln(m - 7, -7, m + 7, 7, C.bad, "medium"); ln(m - 7, 7, m + 7, -7, C.bad, "medium") end
    elseif p.t == "p" then local br = U.clamp(q.i * q.i * p.v / 2, 0, 1); if br > 0.01 then U.disc(gc, mx, my, 10 + br * 7, U.mix(C.bg, { 255, 230, 120 }, 0.2 + br * 0.45)) end ln(0, 0, L / 2 - 8, 0, wire, "medium"); ln(L / 2 + 8, 0, L, 0, wire, "medium"); U.disc(gc, mx, my, 8, U.mix({ 90, 100, 96 }, { 255, 240, 160 }, br)); U.ring(gc, mx, my, 8, wire); U.line(gc, mx - 5, my - 5, mx + 5, my + 5, { 60, 50, 20 }); U.line(gc, mx - 5, my + 5, mx + 5, my - 5, { 60, 50, 20 })
    elseif p.t == "s" then ln(0, 0, 8, 0, wire, "medium"); ln(L - 8, 0, L, 0, wire, "medium"); ln(8, 0, L - 8, p.on and 0 or -10, p.on and C.good or C.bad, "medium"); for _, s in ipairs({ 8, L - 8 }) do local px, py = at(s); U.disc(gc, px, py, 2.6, wire) end end
    if math.abs(q.i) > 2e-5 and not p.dead then local dir = q.i > 0 and 1 or -1; local sp = 8 + 16 * U.clamp((math.log10(math.abs(q.i)) + 4) / 4, 0, 1.4); for i = 0, 1 do local s = ((self.t * sp * dir + i * L / 2) % L); if p.t == "w" or s < 6 or s > L - 6 then local px, py = at(s); U.disc(gc, px, py, 2.2, short and C.bad or C.acc) end end end
  end
  for x = 0, NX - 1 do for y = 0, NY - 1 do local n = 0; for _, k in ipairs({ key(x, y, 0), key(x, y, 1), key(x - 1, y, 0), key(x, y - 1, 1) }) do if parts[k] then n = n + 1 end end if n > 2 then U.disc(gc, X0 + x * SX, Y0 + y * SY, 3, { 214, 224, 220 }) end end end
  local p = parts[key(self.x, self.y, self.d)]; U.rect(gc, 0, 178, W, 20, C.card)
  if p and R[key(self.x, self.y, self.d)] then local q = R[key(self.x, self.y, self.d)]; local v, i = math.abs(q.v), math.abs(q.i); if p.t == "w" then U.text(gc, "Current " .. si(i, "A") .. "      Voltage here " .. si(math.abs(q.va - (self.gnd or 0)), "V"), W / 2, 180, C.text, 10, "b", 0) else local val = KIND[p.t][3] and si(p.v, KIND[p.t][2]) or p.t == "l" and (p.dead and "burnt out" or ({ "red", "green", "blue", "yellow" })[p.v]) or (p.on and "closed" or "open"); U.text(gc, val, 10, 180, C.acc, 11, "b"); U.text(gc, si(v, "V"), 124, 180, C.text, 11, "b", 0); U.text(gc, si(i, "A"), 194, 180, C.text, 11, "b", 0); U.text(gc, si(v * i, "W"), 308, 180, C.dim, 11, "b", 1) end
  else U.text(gc, next(parts) and "Move onto a part to measure it" or "Start with a battery: press b", W / 2, 180, C.dim, 10, "r", 0) end
end
local function load_(t) parts = {}; for k, v in pairs(t) do local p = {}; for a, b in pairs(v) do p[a] = b end parts[k] = p end run(); keep() end
local function w(t, list) for q in list:gmatch("%S+") do t[q] = { t = "w" } end return t end
local EX = {
  { "Light an LED", "A battery, a switch, a resistor and an LED", w({ ["2,1,1"] = { t = "b", v = 9, f = true }, ["3,0,0"] = { t = "s", on = true }, ["5,0,0"] = { t = "r", v = 330 }, ["6,1,1"] = { t = "l", v = 1 } }, "2,0,0 2,0,1 4,0,0 6,0,1 2,2,1 6,2,1 2,3,0 3,3,0 4,3,0 5,3,0") },
  { "Series and parallel", "Two bulbs in a row, two side by side", w({ ["1,1,1"] = { t = "b", v = 6, f = true }, ["3,0,1"] = { t = "p", v = 20 }, ["3,2,1"] = { t = "p", v = 20 }, ["5,1,1"] = { t = "p", v = 20 }, ["7,1,1"] = { t = "p", v = 20 } }, "1,0,0 2,0,0 3,0,0 4,0,0 5,0,0 6,0,0 1,0,1 1,2,1 3,1,1 5,0,1 5,2,1 7,0,1 7,2,1 1,3,0 2,3,0 3,3,0 4,3,0 5,3,0 6,3,0") },
  { "Voltage divider", "Two resistors split the battery", w({ ["2,1,1"] = { t = "b", v = 9, f = true }, ["5,0,1"] = { t = "r", v = 1000 }, ["5,2,1"] = { t = "r", v = 2200 } }, "2,0,1 2,0,0 3,0,0 4,0,0 5,1,1 2,2,1 2,3,0 3,3,0 4,3,0") },
  { "Do not do this", "What a short circuit looks like", w({ ["2,1,1"] = { t = "b", v = 9, f = true }, ["6,1,1"] = { t = "p", v = 20 }, ["4,1,1"] = { t = "s" } }, "2,0,1 2,0,0 3,0,0 4,0,0 5,0,0 6,0,1 4,0,1 4,2,1 6,2,1 2,2,1 2,3,0 3,3,0 4,3,0 5,3,0") } }
U.circ = { EX = EX, load = load_, B = B, run = run }

-- ---- logic lab ----
local LG = { title = "Logic lab", text = S.logic, inp = { A = false, B = false, C = false, D = false }, live = true, hint = "* and    + or    ^ xor    - not    1 to 4: flip an input    tab: ready made" }
local function parse(s)
  s = s:upper():gsub("%s*NAND%s*", "~&"):gsub("%s*AND%s*", "&"):gsub("%s*XOR%s*", "^"):gsub("%s*NOR%s*", "~|"):gsub("%s*OR%s*", "|"):gsub("%-", "!"):gsub("NOT%s*", "!"):gsub("%s", ""):gsub("%*", "&"):gsub("%+", "|"); local p = 1
  local expr
  local function atom() local c = s:sub(p, p); p = p + 1; if c == "!" or (c == "~" and not s:sub(p, p):find("[&|]")) then local a = atom(); return a and { "NOT", a } elseif c == "(" then local e = expr(1); if s:sub(p, p) ~= ")" then return nil end p = p + 1; return e elseif c:find("^[A-D]$") then return { c } end end
  local OP = { ["|"] = { 1, "OR" }, ["~|"] = { 1, "NOR" }, ["^"] = { 2, "XOR" }, ["&"] = { 3, "AND" }, ["~&"] = { 3, "NAND" } }
  function expr(lv) local a = atom(); while a do local o = s:sub(p, p + 1); if not OP[o] then o = s:sub(p, p) end if not OP[o] or OP[o][1] < lv then break end p = p + #o; local b = expr(OP[o][1] + 1); if not b then return nil end a = { OP[o][2], a, b } end return a end
  local e = expr(1); if p <= #s then return nil end return e
end
local function ev(e, m) local o = e[1]; if #o == 1 then return m[o] end local a = ev(e[2], m); if o == "NOT" then return not a end local b = ev(e[3], m); if o == "AND" then return a and b elseif o == "OR" then return a or b elseif o == "XOR" then return a ~= b elseif o == "NAND" then return not (a and b) end return not (a or b) end
U.logic = function(s, m) local e = parse(s); if not e then return nil end return ev(e, m) end
function LG:open() self:work() end
function LG:work() self.e = parse(self.text); self.vars = {}; for _, n in ipairs({ "A", "B", "C", "D" }) do if self.text:upper():gsub("NAND", ""):gsub("AND", ""):find(n) then self.vars[#self.vars + 1] = n end end if self.e then S.logic = self.text; keep() end end
function LG:char(c) if c:find("^[1-4]$") then local n = ("ABCD"):sub(tonumber(c), tonumber(c)); self.inp[n] = not self.inp[n] elseif #self.text < 48 then self.text = self.text .. c; self:work() end end
function LG:del() self.text = self.text:sub(1, -2); self:work() end
function LG:tab() local L = { { "Half adder: sum", "A ^ B" }, { "Half adder: carry", "A * B" }, { "Full adder: sum", "A ^ B ^ C" }, { "Full adder: carry", "A*B + C*(A^B)" }, { "2 to 1 selector", "A*-C + B*C" }, { "Majority of three", "A*B + B*C + A*C" }, { "XOR from NANDs", "(A nand (A nand B)) nand (B nand (A nand B))" }, { "Same or not", "-(A ^ B)" } }; local r = {}; for _, q in ipairs(L) do r[#r + 1] = { text = q[1], sub = q[2], act = function() U.back(); self.text = q[2]; self:work() end } end U.go(U.menu("Ready made", r)) end
local GC = { AND = { 90, 180, 255 }, OR = { 255, 170, 80 }, XOR = { 200, 130, 255 }, NOT = { 255, 110, 120 }, NAND = { 80, 210, 200 }, NOR = { 240, 210, 90 } }
function LG:paint(gc)
  U.box(gc, 6, 26, 306, 24, 7, C.card); local z = #self.text > 26 and 9 or 12; gc:setFont("sansserif", "b", z); U.text(gc, U.fit(gc, self.text, 290) .. (math.floor(U.now() / 450) % 2 == 0 and "|" or ""), 14, z == 9 and 31 or 29, C.text, z, "b")
  if not self.e then U.text(gc, "Not finished yet: use A B C D with * + ^ - ( )", W / 2, 110, C.dim, 10, "r", 0) return end
  local n = #self.vars; local rows = 2 ^ n; local tw = n * 17 + 34; local tx = 312 - tw; local rh = rows > 8 and 8.4 or 15
  for i, v in ipairs(self.vars) do U.text(gc, v, tx + i * 17 - 6, 53, C.acc, 9, "b", 0) end U.text(gc, "out", tx + tw - 14, 53, C.acc, 9, "b", 0)
  for r = 0, rows - 1 do local m, now = {}, true; for i, v in ipairs(self.vars) do m[v] = math.floor(r / 2 ^ (n - i)) % 2 == 1; if m[v] ~= self.inp[v] then now = false end end local y = 66 + r * rh; if now then U.box(gc, tx - 2, y + 0.5, tw + 2, rh, 3, C.sel) end for i, v in ipairs(self.vars) do U.text(gc, m[v] and 1 or 0, tx + i * 17 - 6, y - (rh < 10 and 1.5 or 0), m[v] and C.text or C.line, rh < 10 and 7 or 10, "b", 0) end local o = ev(self.e, m); U.text(gc, o and 1 or 0, tx + tw - 14, y - (rh < 10 and 1.5 or 0), o and C.good or C.bad, rh < 10 and 7 or 10, "b", 0) end
  -- the gates, drawn right to left
  local function depth(e) if #e[1] == 1 then return 0 end return 1 + math.max(depth(e[2]), e[3] and depth(e[3]) or 0) end local function leaves(e) if #e[1] == 1 then return 1 end return leaves(e[2]) + (e[3] and leaves(e[3]) or 0) end
  local dw = tx - 14; local D = depth(self.e); local step = math.min(52, (dw - 48) / math.max(1, D)); local lh = 120 / leaves(self.e); local ln = 0; local bw = math.min(34, step - 8)
  local function draw(e, d) local x = dw - 26 - d * step; local val = ev(e, self.inp); local y; local c = val and C.acc or C.line
    if #e[1] == 1 then y = 66 + (ln + 0.5) * lh; ln = ln + 1; local lx = math.max(12, dw - 26 - D * step); U.line(gc, lx, y, x + bw / 2 + 4, y, c, "medium"); U.disc(gc, lx, y, math.min(8, lh / 2), val and C.acc or C.card); U.text(gc, e[1], lx, y - 7, val and C.accText or C.text, 9, "b", 0) return y end
    local y1 = draw(e[2], d + 1); local y2 = e[3] and draw(e[3], d + 1); y = y2 and (y1 + y2) / 2 or y1
    for i, q in ipairs({ y1, y2 }) do local v = ev(e[i + 1], self.inp) and C.acc or C.line; local iy = y2 and y + (i == 1 and -4 or 4) or y; U.line(gc, x - step + bw / 2, q, x - bw / 2 - 3, q, v, "medium"); U.line(gc, x - bw / 2 - 3, q, x - bw / 2 - 3, iy, v, "medium"); U.line(gc, x - bw / 2 - 3, iy, x - bw / 2, iy, v, "medium") end
    U.box(gc, x - bw / 2, y - 9, bw, 18, 5, GC[e[1]]); U.text(gc, e[1], x, y - 6, { 16, 30, 30 }, 7, "b", 0) return y end
  local y = draw(self.e, 0); local o = ev(self.e, self.inp); U.line(gc, dw - 26 + bw / 2, y, dw - 2, y, o and C.acc or C.line, "medium"); if o then U.disc(gc, dw + 1, y, 9, U.mix(C.bg, C.good, 0.4)) end U.disc(gc, dw + 1, y, 6, o and C.good or { 60, 84, 78 })
end
function B:tab()
  local r = { { text = "Logic lab", sub = "Type AND, OR, NOT and see the gates", act = function() U.go(LG) end }, { text = "Clear the board", act = function() U.yes("Clear the board?", "Every part is removed", function() load_({}); U.back() end) end }, { text = "EXAMPLES", head = true } }
  for _, e in ipairs(EX) do r[#r + 1] = { text = e[1], sub = e[2], act = function() load_(e[3]); U.back() end } end
  U.go(U.menu("Circuits", r))
end
function U.start() if not next(parts) then load_(EX[1][3]) end run(); U.go(B) end
U.logicLab = LG
