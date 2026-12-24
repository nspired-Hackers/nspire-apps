-- Shop : the numbers you look up while making things. Screws, drills, sheet metal, 3D printing and a few calculators.
local C, W, H = U.C, U.W, U.H
C.bg = { 32, 32, 30 }; C.card = { 52, 52, 48 }; C.sel = { 82, 78, 66 }; C.line = { 104, 102, 94 }; C.dim = { 196, 194, 182 }; C.acc = { 255, 176, 46 }; C.accText = { 44, 28, 0 }
local S = U.load("shop", { last = {} })
-- ISO metric: size, coarse pitch, fine pitch, clearance close / normal / loose (ISO 273), cap head width, hex key (ISO 4762), nut width (ISO 4032)
local M = { { 1.6, 0.35, 0.2, 1.7, 1.8, 2, 3, 1.5, 3.2 }, { 2, 0.4, 0.25, 2.2, 2.4, 2.6, 3.8, 1.5, 4 }, { 2.5, 0.45, 0.35, 2.7, 2.9, 3.1, 4.5, 2, 5 }, { 3, 0.5, 0.35, 3.2, 3.4, 3.6, 5.5, 2.5, 5.5 }, { 4, 0.7, 0.5, 4.3, 4.5, 4.8, 7, 3, 7 }, { 5, 0.8, 0.5, 5.3, 5.5, 5.8, 8.5, 4, 8 }, { 6, 1, 0.75, 6.4, 6.6, 7, 10, 5, 10 },
  { 8, 1.25, 1, 8.4, 9, 10, 13, 6, 13 }, { 10, 1.5, 1.25, 10.5, 11, 12, 16, 8, 16 }, { 12, 1.75, 1.25, 13, 13.5, 14.5, 18, 10, 18 }, { 14, 2, 1.5, 15, 15.5, 16.5, 21, 12, 21 }, { 16, 2, 1.5, 17, 17.5, 18.5, 24, 14, 24 }, { 20, 2.5, 1.5, 21, 22, 24, 30, 17, 30 }, { 24, 3, 2, 25, 26, 28, 36, 19, 36 }, { 30, 3.5, 2, 31, 33, 35, 45, 22, 46 } }
-- drills: number and letter sizes in inches
local DR, D = {}, {}
for i, v in ipairs({ 0.228, 0.221, 0.213, 0.209, 0.2055, 0.204, 0.201, 0.199, 0.196, 0.1935, 0.191, 0.189, 0.185, 0.182, 0.18, 0.177, 0.173, 0.1695, 0.166, 0.161, 0.159, 0.157, 0.154, 0.152, 0.1495, 0.147, 0.144, 0.1405, 0.136, 0.1285, 0.12, 0.116, 0.113, 0.111, 0.11, 0.1065, 0.104, 0.1015, 0.0995, 0.098, 0.096, 0.0935, 0.089, 0.086, 0.082, 0.081, 0.0785, 0.076, 0.073, 0.07, 0.067, 0.0635, 0.0595, 0.055, 0.052, 0.0465, 0.043, 0.042, 0.041, 0.04 }) do D["#" .. i] = v; DR[#DR + 1] = { "#" .. i, v } end
for i, v in ipairs({ 0.234, 0.238, 0.242, 0.246, 0.25, 0.257, 0.261, 0.266, 0.272, 0.277, 0.281, 0.29, 0.295, 0.302, 0.316, 0.323, 0.332, 0.339, 0.348, 0.358, 0.368, 0.377, 0.386, 0.397, 0.404, 0.413 }) do local n = string.char(64 + i); D[n] = v; DR[#DR + 1] = { n, v } end
local function frac(n, d) while n % 2 == 0 do n = n / 2; d = d / 2 end return n .. "/" .. d end
for i = 1, 64 do local n = i == 64 and "1" or frac(i, 64); D[n] = i / 64; DR[#DR + 1] = { n, i / 64 } end
for w = 1, 32 do D["1 " .. frac(w, 32)] = 1 + w / 32 end D["1 1/64"] = 65 / 64; D["57/64"] = 57 / 64
for i = 10, 130 do DR[#DR + 1] = { U.round(i / 10, 1) .. " mm", i / 254 } end
table.sort(DR, function(a, b) return a[2] < b[2] end)
-- inch: name, diameter, threads per inch, tap drill (about 75% thread), close and free clearance drills
local I = { { "#2-56", 0.086, 56, "#50", "#43", "#38" }, { "#4-40", 0.112, 40, "#43", "#32", "#30" }, { "#6-32", 0.138, 32, "#36", "#27", "#25" }, { "#8-32", 0.164, 32, "#29", "#18", "#16" }, { "#10-24", 0.19, 24, "#25", "#9", "#7" }, { "#10-32", 0.19, 32, "#21", "#9", "#7" }, { "1/4-20", 0.25, 20, "#7", "F", "H" }, { "1/4-28", 0.25, 28, "#3", "F", "H" }, { "5/16-18", 0.3125, 18, "F", "P", "Q" }, { "5/16-24", 0.3125, 24, "I", "P", "Q" }, { "3/8-16", 0.375, 16, "5/16", "W", "X" }, { "3/8-24", 0.375, 24, "Q", "W", "X" },
  { "7/16-14", 0.4375, 14, "U", "29/64", "15/32" }, { "7/16-20", 0.4375, 20, "25/64", "29/64", "15/32" }, { "1/2-13", 0.5, 13, "27/64", "33/64", "17/32" }, { "1/2-20", 0.5, 20, "29/64", "33/64", "17/32" }, { "5/8-11", 0.625, 11, "17/32", "41/64", "21/32" }, { "5/8-18", 0.625, 18, "37/64", "41/64", "21/32" }, { "3/4-10", 0.75, 10, "21/32", "49/64", "25/32" }, { "3/4-16", 0.75, 16, "11/16", "49/64", "25/32" }, { "1-8", 1, 8, "7/8", "1 1/64", "1 1/32" } }
local GAUGE = { { "Steel", { [3] = 0.2391, [4] = 0.2242, [5] = 0.2092, [6] = 0.1943, [7] = 0.1793, [8] = 0.1644, [9] = 0.1495, [10] = 0.1345, [11] = 0.1196, [12] = 0.1046, [13] = 0.0897, [14] = 0.0747, [15] = 0.0673, [16] = 0.0598, [17] = 0.0538, [18] = 0.0478, [19] = 0.0418, [20] = 0.0359, [21] = 0.0329, [22] = 0.0299, [23] = 0.0269, [24] = 0.0239, [25] = 0.0209, [26] = 0.0179, [27] = 0.0164, [28] = 0.0149, [29] = 0.0135, [30] = 0.012 } }, { "Aluminum", {} }, { "Copper wire (AWG)", {} } }
for n = 0, 36 do local t = 0.005 * 92 ^ ((36 - n) / 39); if n >= 3 and n <= 30 then GAUGE[2][2][n] = t end GAUGE[3][2][n] = t end
U.shop = { M = M, I = I, D = D, DR = DR, GAUGE = GAUGE }
local f = function(v, n) return (string.format("%." .. (n or 2) .. "f", v):gsub("(%.%d-)0+$", "%1"):gsub("%.$", "")) end
local function near(v) local b, r = 1e9; for _, d in ipairs(DR) do if math.abs(d[2] - v) < b then b = math.abs(d[2] - v); r = d end end return r end

-- a drawn cap screw with its card of numbers
local function screw(gc, x, y, d, len, head, col)
  U.box(gc, x - head / 2, y, head, d * 0.95, 3, { 120, 124, 132 }); U.box(gc, x - head / 2, y, head * 0.5, d * 0.95, 3, { 150, 154, 162 }); U.rect(gc, x - d * 0.28, y + 3, d * 0.56, d * 0.36, { 60, 62, 68 })
  U.rect(gc, x - d / 2, y + d * 0.95, d, len, { 134, 138, 146 }); for i = 0, math.floor(len / 5) - 1 do U.line(gc, x - d / 2, y + d * 0.95 + i * 5 + 4, x + d / 2, y + d * 0.95 + i * 5 + 1, { 84, 86, 94 }) end
end
local function card(gc, rows, x, y, w, gap) for i, r in ipairs(rows) do local yy = y + (i - 1) * (gap or 19); if i % 2 == 1 then U.box(gc, x - 6, yy - 1, w + 12, (gap or 19) - 1, 4, C.card) end U.text(gc, r[1], x, yy + 1, C.dim, 10); U.text(gc, r[2], x + w, yy, r[3] or C.text, 11, "b", 1) end end
local function METRIC(i)
  local s = { i = i or 4, hint = "left/right: size   f: coarse or fine thread", fine = false }
  function s:arrow(k) self.i = U.clamp(self.i + ((k == "right" or k == "down") and 1 or -1), 1, #M) end
  function s:char(c) if c:lower() == "f" then self.fine = not self.fine end end
  s.title = "Metric screws"
  function s:paint(gc)
    local m = M[self.i]; local p = self.fine and m[3] or m[2]; U.text(gc, "M" .. m[1], 52, 26, C.acc, 24, "b", 0); U.text(gc, "x " .. p .. " mm " .. (self.fine and "fine" or "coarse"), 52, 56, C.dim, 9, "r", 0)
    local d = 9 + self.i * 0.9; screw(gc, 52, 80, d, 72, d * 1.7)
    local tap = m[1] - p; local n = near(tap / 25.4)
    card(gc, { { "Tap drill", f(tap) .. " mm", C.acc }, { "Nearest drill", n[1] }, { "Hole, close fit", f(m[4]) .. " mm" }, { "Hole, normal fit", f(m[5]) .. " mm", C.good }, { "Hole, loose fit", f(m[6]) .. " mm" }, { "Cap head width", f(m[7]) .. " mm" }, { "Hex key", f(m[8]) .. " mm" }, { "Nut, across flats", f(m[9]) .. " mm" } }, 116, 28, 188, 20.5)
  end
  return s
end
local function INCH()
  local s = { i = 7, title = "Inch screws", hint = "left/right: size" }
  function s:arrow(k) self.i = U.clamp(self.i + ((k == "right" or k == "down") and 1 or -1), 1, #I) end
  function s:paint(gc)
    local m = I[self.i]; U.text(gc, m[1], 52, 30, C.acc, 16, "b", 0); U.text(gc, f(m[2], 4) .. " in wide", 52, 54, C.dim, 9, "r", 0); local d = 9 + self.i * 0.65; screw(gc, 52, 80, d, 72, d * 1.7)
    local function q(n) return n .. "  (" .. string.format("%.4f", D[n]) .. ")" end; local eng = (m[2] - D[m[4]]) / (1.299038 / m[3]) * 100
    card(gc, { { "Tap drill", q(m[4]), C.acc }, { "In millimeters", f(D[m[4]] * 25.4) .. " mm" }, { "Thread engagement", math.floor(eng + 0.5) .. "%" }, { "Hole, close fit", q(m[5]), C.good }, { "Hole, free fit", q(m[6]) }, { "Threads per inch", m[3] }, { "Pitch", f(25.4 / m[3], 3) .. " mm" } }, 116, 30, 188, 23)
  end
  return s
end
local function DRILLS()
  local s = { title = "Drill finder", text = "", hint = "type a size: 5.1    0.201 in    13/64    n7 for #7    up/down: next", i = 1 }
  local function find(v) local b = 1e9; for i, d in ipairs(DR) do if math.abs(d[2] - v) < b then b = math.abs(d[2] - v); s.i = i end end s.v = v end find(5 / 25.4); s.text = "5"
  function s:work() local t = self.text:gsub("%s*mm$", ""); local v; local up = self.text:upper():gsub("%s", ""):gsub("^NO?%.?(%d+)$", "#%1"); if D[up] then v = D[up] elseif D["#" .. up:gsub("#", "")] and up:find("#") then v = D[up] else local a, b = t:match("^(%d+)/(%d+)"); if a and tonumber(b) > 0 then v = a / b elseif tonumber((t:gsub("in$", ""):gsub("\"$", ""))) then v = tonumber((t:gsub("in$", ""):gsub("\"$", ""))); if not t:find("[in\"]") and v >= 0.5 then v = v / 25.4 end end end if v and v > 0 then find(v) end end
  function s:char(c) if #self.text < 12 then self.text = (self.fresh and "" or self.text) .. c; self.fresh = nil; self:work() end end function s:del() self.text = self.text:sub(1, -2); self:work() end
  function s:arrow(k) self.i = U.clamp(self.i + ((k == "down" or k == "right") and 1 or -1), 1, #DR); self.v = DR[self.i][2] end
  s.fresh = true
  function s:paint(gc)
    U.box(gc, 10, 28, 298, 26, 7, C.card); U.text(gc, self.text .. "|", 20, 32, C.text, 12, "b"); U.text(gc, self.v and f(self.v * 25.4, 3) .. " mm = " .. f(self.v, 4) .. " in" or "", 298, 33, C.dim, 10, "r", 1)
    for k = -3, 3 do local d = DR[self.i + k]; if d then local y = 118 + k * 19; if k == 0 then U.box(gc, 10, y - 1, 298, 19, 6, C.acc) end local c = k == 0 and C.accText or C.text; U.text(gc, d[1], 24, y, c, 11, "b"); U.text(gc, string.format("%.4f in", d[2]), 172, y, c, 11, "r", 1); U.text(gc, string.format("%.2f mm", d[2] * 25.4), 296, y, c, 11, "r", 1) end end
  end
  return s
end
local function GAUGES()
  local s = { title = "Gauges", k = 1, g = 16, hint = "up/down: gauge   left/right: material" }
  function s:arrow(k) if k == "left" then self.k = (self.k - 2) % 3 + 1 elseif k == "right" then self.k = self.k % 3 + 1 else self.g = self.g + (k == "down" and 1 or -1) end local lo, hi = self.k == 3 and 0 or 3, self.k == 3 and 36 or 30; self.g = U.clamp(self.g, lo, hi) end
  s.right = function() return GAUGE[s.k][1] end
  function s:paint(gc)
    local t = GAUGE[self.k][2]; for k = -3, 3 do local v = t[self.g + k]; if v then local y = 102 + k * 23; if k == 0 then U.box(gc, 8, y - 2, 196, 22, 6, C.acc) end local c = k == 0 and C.accText or C.text; U.text(gc, self.g + k .. " ga", 20, y, c, 12, "b"); U.text(gc, string.format("%.4f in", v), 132, y + 1, c, 10, "r", 1); U.text(gc, string.format("%.2f mm", v * 25.4), 198, y + 1, c, 10, "r", 1) end end
    local v = t[self.g]; local h = math.max(1, v * 25.4 * 6); if self.k == 3 then U.disc(gc, 262, 104, math.max(1.5, v * 25.4 * 4), { 226, 140, 80 }) else U.rect(gc, 222, 104 - h / 2, 84, h, self.k == 1 and { 140, 146, 156 } or { 206, 210, 216 }) end U.text(gc, self.k == 3 and "drawn 8x size" or "drawn 6x thick", 262, 168, C.dim, 9, "r", 0)
  end
  return s
end
local FITS = { { text = "HOLES AND PEGS (add to the hole's width)", head = true }, { text = "Snug, taps in", right = "0.10 mm" }, { text = "Slides by hand", right = "0.20 mm" }, { text = "Loose, never sticks", right = "0.40 mm" }, { text = "Print in place gap", right = "0.30 to 0.50 mm" }, { text = "Upright holes print small", right = "+0.2 mm" },
  { text = "HEAT SET INSERTS (typical, check yours)", head = true }, { text = "M2 insert hole", right = "3.2 mm" }, { text = "M2.5 insert hole", right = "3.6 mm" }, { text = "M3 insert hole", right = "4.0 mm" }, { text = "M4 insert hole", right = "5.6 mm" }, { text = "M5 insert hole", right = "6.4 mm" }, { text = "Wall around an insert", right = "2 mm or more" },
  { text = "GOOD HABITS (0.4 mm nozzle)", head = true }, { text = "Thinnest wall", right = "0.8 mm" }, { text = "Strong wall", right = "1.6 to 2.4 mm" }, { text = "Steepest overhang", right = "45 to 50 deg" }, { text = "Longest easy bridge", right = "10 to 20 mm" }, { text = "Raised text", right = "0.4 mm tall or more" }, { text = "Layer height", right = "25 to 75% of nozzle" }, { text = "Bottom edge chamfer", right = "0.4 mm" } }
-- a small form: fields you type into, results that follow
local function FORM(title, fields, calc, draw)
  local s = { title = title, sel = 1, hint = "up/down: field   type a number   del: erase", v = {} }; for i, q in ipairs(fields) do s.v[i] = (S.last[title] or {})[i] or tostring(q[2]) end
  local fresh = true
  function s:arrow(k) self.sel = (self.sel - 1 + ((k == "down" or k == "right") and 1 or -1)) % #fields + 1; fresh = true end s.enter = function() s:arrow("down") end s.tab = s.enter
  function s:char(c) if c:find("^[%d%.%-]$") then self.v[self.sel] = (fresh and "" or self.v[self.sel]) .. c; fresh = false; S.last[title] = self.v; U.save("shop", S) end end
  function s:del() fresh = false; self.v[self.sel] = self.v[self.sel]:sub(1, -2) end
  function s:paint(gc)
    for i, q in ipairs(fields) do local y = 28 + (i - 1) * 24; U.text(gc, q[1], 12, y + 3, i == self.sel and C.acc or C.dim, 10, i == self.sel and "b" or "r"); U.box(gc, 128, y, 62, 20, 5, i == self.sel and C.sel or C.card); U.text(gc, self.v[i] .. (i == self.sel and "|" or ""), 182, y + 2, C.text, 11, "b", 1); if q[3] then U.text(gc, q[3], 194, y + 4, C.dim, 9) end end
    local n = {}; for i = 1, #fields do n[i] = tonumber(self.v[i]); if not n[i] then U.text(gc, "Fill in every field", W / 2, 160, C.dim, 11, "r", 0) return end end
    local r = calc(n); if type(r) == "string" then U.text(gc, r, W / 2, 160, C.bad, 11, "r", 0) return end
    local y = 34 + #fields * 24; card(gc, r, 14, y, draw and 176 or 288, 19); if draw then draw(gc, n) end
  end
  U.shopForms = U.shopForms or {}; U.shopForms[title] = calc; return s
end
local MENU
MENU = { { text = "LOOK IT UP", head = true }, { text = "Metric screws", sub = "Tap drills, holes, hex keys, M1.6 to M30", act = function() U.go(METRIC()) end }, { text = "Inch screws", sub = "#2-56 to 1-8, coarse and fine", act = function() U.go(INCH()) end }, { text = "Drill finder", sub = "Number, letter, fraction or mm: what is closest?", act = function() U.go(DRILLS()) end }, { text = "Gauges", sub = "Steel, aluminum and wire", act = function() U.go(GAUGES()) end }, { text = "3D printing", sub = "Fits, inserts and good starting points", act = function() for _, r in ipairs(FITS) do r.act = function() end end U.go(U.menu("3D printing", FITS, { hint = "Starting points. Your printer gets the last word" })) end },
  { text = "WORK IT OUT", head = true },
  { text = "Speeds and feeds", sub = "Spindle rpm and feed", act = function() U.go(FORM("Speeds and feeds", { { "Tool diameter", 6, "mm" }, { "Surface speed", 100, "m/min" }, { "Teeth", 2 }, { "Chip per tooth", 0.05, "mm" } }, function(n) if n[1] <= 0 then return "The tool needs a size" end local rpm = n[2] * 1000 / math.pi / n[1]; return { { "Spindle", f(rpm, 0) .. " rpm", C.acc }, { "Feed", f(rpm * n[3] * n[4], 0) .. " mm/min", C.acc }, { "Feed", f(rpm * n[3] * n[4] / 25.4, 1) .. " in/min" } } end)) end },
  { text = "Bolt circle", sub = "Where every hole goes", act = function() U.go(FORM("Bolt circle", { { "Circle diameter", 50, "mm" }, { "Holes", 5 }, { "First hole at", 90, "deg" }, { "Show hole", 1 } }, function(n) if n[2] < 1 or n[2] > 60 or n[2] % 1 ~= 0 then return "Pick 1 to 60 holes" end local a = math.rad(n[3] + (n[4] - 1) * 360 / n[2]); return { { "X", string.format("%.3f", n[1] / 2 * math.cos(a) + 0), C.acc }, { "Y", string.format("%.3f", n[1] / 2 * math.sin(a) + 0), C.acc }, { "Hole to hole", n[2] > 1 and string.format("%.3f", n[1] * math.sin(math.pi / n[2])) or "none" } } end, function(gc, n) U.ring(gc, 260, 130, 44, C.line); if n[2] >= 1 and n[2] <= 60 and n[2] % 1 == 0 then for i = 1, n[2] do local a = math.rad(n[3] + (i - 1) * 360 / n[2]); U.disc(gc, 260 + 44 * math.cos(a), 130 - 44 * math.sin(a), n[2] > 20 and 2 or 5, i == n[4] and C.acc or C.text) end end end)) end },
  { text = "Right triangle", sub = "Two sides in, everything out", act = function() U.go(FORM("Right triangle", { { "Base", 30 }, { "Height", 40 } }, function(n) if n[1] <= 0 or n[2] <= 0 then return "Sides must be above zero" end return { { "Long side", f(math.sqrt(n[1] ^ 2 + n[2] ^ 2), 4), C.acc }, { "Base angle", f(math.deg(math.atan2(n[2], n[1])), 2) .. " deg" }, { "Other angle", f(math.deg(math.atan2(n[1], n[2])), 2) .. " deg" }, { "Area", f(n[1] * n[2] / 2, 3) } } end, function(gc, n) local k = 82 / math.max(n[1], n[2]); local a, b = n[1] * k, n[2] * k; U.poly(gc, { 216, 176, 216 + a, 176, 216 + a, 176 - b, 216, 176 }, C.acc) end)) end },
  { text = "Metal weight", sub = "Plate or bar", act = function() U.go(FORM("Metal weight", { { "Length", 100, "mm" }, { "Width", 50, "mm" }, { "Thickness", 3, "mm" } }, function(n) local v = n[1] * n[2] * n[3] / 1e6; return { { "Steel", f(v * 7.85, 3) .. " kg", C.acc }, { "Aluminum 6061", f(v * 2.7, 3) .. " kg" }, { "Brass", f(v * 8.5, 3) .. " kg" }, { "PLA, solid", f(v * 1.24, 3) .. " kg" } } end)) end } }
function U.start() U.go(U.menu("Shop", MENU, { hint = "arrows: move   enter: open" })) end
