-- Fate : dice with any number of sides, a wheel, coins, a name picker and a team maker.
local C, W = U.C, U.W
C.bg = { 26, 20, 40 }; C.card = { 46, 36, 68 }; C.sel = { 74, 58, 108 }; C.line = { 96, 80, 132 }; C.dim = { 186, 176, 210 }; C.acc = { 255, 190, 60 }
local S = U.load("fate", { sides = 6, count = 2, add = 0, coins = 1, teams = 2, wheel = { "Pizza", "Tacos", "Burgers", "Sushi", "Noodles", "Leftovers" }, names = { "Ana", "Ben", "Cy", "Dee", "Eli", "Fay" } })
local function keep() U.save("fate", S) end
local HUE = { { 239, 83, 80 }, { 255, 167, 38 }, { 255, 213, 79 }, { 102, 187, 106 }, { 38, 198, 218 }, { 66, 165, 245 }, { 171, 99, 235 }, { 236, 94, 160 } }

-- ---- dice ----
local function face(gc, x, y, r, sides, v)
  local ink = { 40, 28, 60 }
  if sides == 6 then
    U.box(gc, x - r, y - r, 2 * r, 2 * r, r / 3, { 250, 248, 255 })
    local d, p = r * 0.52, math.max(1.6, r / 6)
    local on_ = { { 0 }, { 1, -1 }, { 1, 0, -1 }, { 1, -1, 2, -2 }, { 1, -1, 2, -2, 0 }, { 1, -1, 2, -2, 3, -3 } }
    local at = { [0] = { 0, 0 }, [1] = { -d, -d }, [-1] = { d, d }, [2] = { d, -d }, [-2] = { -d, d }, [3] = { -d, 0 }, [-3] = { d, 0 } }
    for _, k in ipairs(on_[v]) do U.disc(gc, x + at[k][1], y + at[k][2], p, ink) end
    return
  end
  local n = ({ [2] = 24, [4] = 3, [8] = 4, [10] = 4, [12] = 5, [20] = 6 })[sides] or 8
  local pts = {}
  for i = 0, n do local a = -math.pi / 2 + i * 2 * math.pi / n; pts[#pts + 1] = x + math.cos(a) * r * 1.12; pts[#pts + 1] = y + math.sin(a) * r * 1.12 end
  U.poly(gc, pts, HUE[sides % 8 + 1])
  local size = r > 22 and (v > 99 and 12 or 16) or (r > 13 and (v > 99 and 9 or 11) or 7)
  U.text(gc, v, x, y - size * 0.72 + (n == 3 and r * 0.18 or 0), ink, size, "b", 0)
end
local dice = { title = "Dice", live = true, t = 9 }
dice.hint = "enter: roll   up/down: sides   left/right: dice   s: any sides   +/-: bonus"
local COMMON = { 2, 3, 4, 6, 8, 10, 12, 20, 30, 100 }
function dice:open() if not self.v then self:roll(); self.t = 9 end end
function dice:roll() self.v = {}; for i = 1, S.count do self.v[i] = U.rnd(1, S.sides) end self.t = 0; keep() end
function dice:enter() self:roll(); self.log = nil end
function dice:arrow(k)
  if k == "left" or k == "right" then S.count = U.clamp(S.count + (k == "right" and 1 or -1), 1, 30)
  else
    local n
    if k == "up" then for _, s in ipairs(COMMON) do if s > S.sides then n = s break end end else for _, s in ipairs(COMMON) do if s < S.sides then n = s end end end
    S.sides = n or S.sides
  end
  self:roll(); self.t = 9
end
function dice:char(c)
  if c == "+" then S.add = U.clamp(S.add + 1, -99, 99) elseif c == "-" or c == "\226\136\146" then S.add = U.clamp(S.add - 1, -99, 99)
  elseif c:lower() == "s" then U.ask("How many sides?", "", function(t) local n = tonumber(t); if n and n >= 2 and n <= 1000 and n % 1 == 0 then S.sides = n; dice:roll() else U.toast("Pick 2 to 1000", "bad") end end, "Any whole number from 2 to 1000. A 7 sided die? Sure.")
  elseif c:lower() == "n" then U.ask("How many dice?", "", function(t) local n = tonumber(t); if n and n >= 1 and n <= 30 and n % 1 == 0 then S.count = n; dice:roll() else U.toast("Pick 1 to 30", "bad") end end) end
  keep()
end
function dice:tick(dt) self.t = self.t + dt end
function dice:paint(gc)
  local n = S.count; local cols = n <= 5 and n or n <= 12 and 6 or n <= 21 and 7 or 10
  local rows = math.ceil(n / cols); local cell = math.min(300 / cols, 112 / rows, 58); local r = cell * 0.4
  local sum = 0
  for i = 1, n do
    local q, c = math.floor((i - 1) / cols), (i - 1) % cols
    local inrow = q == rows - 1 and n - q * cols or cols
    local x = W / 2 + (c - (inrow - 1) / 2) * cell; local y = 84 + (q - (rows - 1) / 2) * cell
    local v = self.v[i]; local roll = self.t < 0.35 + i * 0.03
    if roll then v = U.rnd(1, S.sides); y = y - math.abs(math.sin(self.t * 14 + i)) * 10 end
    face(gc, x, y, r, S.sides, v); sum = sum + self.v[i]
  end
  local done = self.t > 0.38 + n * 0.03
  U.text(gc, done and tostring(sum + S.add) or "...", W / 2, 142, C.acc, 24, "b", 0)
  local what = n .. "d" .. S.sides .. (S.add ~= 0 and string.format("%+d", S.add) or "")
  if S.sides == 2 then what = what .. "  (coin flips, basically)" end
  U.text(gc, what .. "    average " .. U.round(n * (S.sides + 1) / 2 + S.add, 1) .. "    most " .. n * S.sides + S.add, W / 2, 178, C.dim, 9, "r", 0)
end

-- ---- wheel ----
local wheel = { title = "Wheel", live = true, a = 0, v = 0, hint = "enter: spin   e: edit the choices" }
function wheel:enter() if self.v <= 0 then self.v = 9 + math.random() * 7; self.win = nil end end
function wheel:tick(dt)
  if self.v > 0 then
    self.a = (self.a + self.v * dt) % (2 * math.pi); self.v = self.v - (1.2 + self.v * 0.55) * dt
    if self.v <= 0 then local n = #S.wheel; self.win = math.floor(((math.pi / 2 - self.a) % (2 * math.pi)) / (2 * math.pi / n)) + 1; self.t = 0 end
  end
  if self.t then self.t = self.t + dt end
end
function wheel:paint(gc)
  local n, cx, cy, R = #S.wheel, 96, 110, 80; local st = 360 / n
  U.disc(gc, cx, cy, R + 4, { 250, 248, 255 })
  for i = 1, n do
    U.col(gc, HUE[(i - 1) % 8 + 1]); if n % 8 == 1 and i == n and n > 1 then U.col(gc, { 210, 210, 220 }) end
    gc:fillArc(cx - R, cy - R, 2 * R, 2 * R, math.floor(math.deg(self.a) + (i - 1) * st + 0.5), math.ceil(st))
  end
  for i = 1, n do local a = self.a + (i - 0.5) * math.rad(st); U.text(gc, i, cx + math.cos(a) * R * 0.72, cy - math.sin(a) * R * 0.72 - 9, { 40, 28, 60 }, n > 14 and 9 or 12, "b", 0) end
  U.disc(gc, cx, cy, 10, { 250, 248, 255 }); U.poly(gc, { cx - 9, 22, cx + 9, 22, cx, 40, cx - 9, 22 }, { 255, 255, 255 })
  local first = 1; if self.win and n > 9 then first = U.clamp(self.win - 4, 1, n - 8) end
  for i = first, math.min(n, first + 8) do
    local y = 28 + (i - first) * 16; local w = self.win == i
    if w then U.box(gc, 190, y - 1, 122, 16, 5, C.acc) end
    U.disc(gc, 198, y + 7, 4, HUE[(i - 1) % 8 + 1]); gc:setFont("sansserif", "b", 9)
    U.text(gc, i .. "  " .. U.fit(gc, S.wheel[i], 88), 207, y, w and C.accText or C.text, 9, "b")
  end
  if self.win then gc:setFont("sansserif", "b", 12); U.text(gc, U.fit(gc, S.wheel[self.win] .. "!", 124), 251, 178, C.acc, 12, "b", 0) end
end
local function editor(title, key, least)
  return U.menu(title, function()
    local r = { { text = "Add one", right = "+", act = function() U.ask("Add to the list", "", function(t) for one in (t .. ","):gmatch("%s*([^,]-)%s*,") do if one ~= "" and #S[key] < 30 then table.insert(S[key], one) end end keep() end, "Tip: put commas between them to add several at once.") end },
      { text = "Clear the list", act = function() U.yes("Clear the list?", "This removes every entry", function() S[key] = least == 2 and { "Yes", "No" } or {}; keep() end) end }, { text = "TAP ONE TO REMOVE IT", head = true } }
    for i, n in ipairs(S[key]) do r[#r + 1] = { text = n, act = function() if #S[key] > least then table.remove(S[key], i); keep() else U.toast("Keep at least " .. least, "bad") end end } end
    return r
  end)
end
function wheel:char(c) if c:lower() == "e" then self.win = nil; U.go(editor("Wheel choices", "wheel", 2)) end end

-- ---- coins ----
local coin = { title = "Coins", live = true, t = 9, v = { true }, hint = "enter: flip   left/right: how many" }
function coin:open() self:flip(); self.t = 9 end
function coin:flip() self.v = {}; for i = 1, S.coins do self.v[i] = U.rnd(0, 1) == 1 end self.t = 0; keep() end
function coin:enter() self:flip() end
function coin:arrow(k) S.coins = U.clamp(S.coins + ((k == "right" or k == "up") and 1 or -1), 1, 20); self:flip(); self.t = 9 end
function coin:tick(dt) self.t = self.t + dt end
function coin:paint(gc)
  local n = S.coins; local cols = n <= 5 and n or n <= 10 and 5 or 7; local rows = math.ceil(n / cols); local cell = math.min(300 / cols, 120 / rows, 90); local r = cell * 0.42; local h = 0
  for i = 1, n do
    local q, c = math.floor((i - 1) / cols), (i - 1) % cols; local inrow = q == rows - 1 and n - q * cols or cols
    local x, y = W / 2 + (c - (inrow - 1) / 2) * cell, 88 + (q - (rows - 1) / 2) * cell
    local up, sq = self.v[i], 1; local T = 0.7 + i * 0.05
    if self.t < T then sq = math.abs(math.cos(self.t * 18 + i)); up = math.floor(self.t * 18 / math.pi + 0.5) % 2 == 0; y = y - math.sin(self.t / T * math.pi) * 26 end
    U.oval(gc, x, y, r, math.max(2, r * sq), { 184, 126, 20 }); U.oval(gc, x, y, r * 0.86, math.max(1, r * 0.86 * sq), up and { 255, 206, 84 } or { 238, 178, 60 })
    if sq > 0.6 then U.text(gc, up and "H" or "T", x, y - (r > 20 and 18 or 8), { 120, 76, 8 }, r > 20 and 24 or 11, "b", 0) end
    if self.v[i] then h = h + 1 end
  end
  if self.t > 0.75 + n * 0.05 then U.text(gc, n == 1 and (self.v[1] and "Heads" or "Tails") or h .. " heads, " .. n - h .. " tails", W / 2, 158, C.acc, 16, "b", 0) end
end

-- ---- names and teams ----
local pick = { title = "Pick a name", live = true, i = 1, t = 9, hint = "enter: pick   e: edit names   o: take the winner out" }
function pick:open() self.goal = nil; self.done = nil; self.i = 1 end
pick.again = pick.open
function pick:enter() if #S.names < 2 then U.toast("Add some names first", "bad") return end self.goal = U.rnd(1, #S.names); self.t = 0; self.done = nil end
function pick:tick(dt)
  if self.goal and not self.done then
    self.t = self.t + dt; self.i = math.floor(U.now() / (60 + self.t * 90)) % #S.names + 1
    if self.t > 1.5 then self.i = self.goal; self.done = true end
  end
end
function pick:char(c) c = c:lower(); if c == "e" then self.goal = nil; self.done = nil; self.i = 1; U.go(editor("Names", "names", 0)) elseif c == "o" and self.done then U.toast(table.remove(S.names, self.goal) .. " is out"); self.goal = nil; self.done = nil; self.i = 1; keep() end end
function pick:paint(gc)
  U.box(gc, 24, 62, W - 48, 64, 12, self.done and C.acc or C.card); gc:setFont("sansserif", "b", 24)
  U.text(gc, U.fit(gc, S.names[self.i] or "No names yet", W - 70), W / 2, 74, self.done and C.accText or C.text, 24, "b", 0)
  U.text(gc, #S.names .. " names in the hat", W / 2, 140, C.dim, 10, "r", 0)
end
local team = { title = "Teams", hint = "enter: shuffle   left/right: how many teams   e: edit names" }
function team:open() self:enter() end
function team:enter() self.o = U.shuffle({ unpack(S.names) }) end
function team:arrow(k) S.teams = U.clamp(S.teams + ((k == "right" or k == "up") and 1 or -1), 2, 6); keep() end
team.again = team.open
function team:char(c) if c:lower() == "e" then U.go(editor("Names", "names", 0)) end end
function team:paint(gc)
  local n = S.teams; local cols = n <= 3 and n or n == 4 and 2 or 3; local rows = math.ceil(n / cols); local w, h = (W - 8) / cols, 172 / rows
  for t = 1, n do
    local x, y = 4 + (t - 1) % cols * w, 24 + math.floor((t - 1) / cols) * h
    U.box(gc, x + 3, y + 2, w - 6, h - 4, 7, C.card); U.box(gc, x + 3, y + 2, w - 6, 18, 7, HUE[t]); U.text(gc, "Team " .. t, x + w / 2, y + 3, C.accText, 10, "b", 0)
    local k, room = 0, math.floor((h - 26) / 14)
    for i = t, #self.o, n do k = k + 1; if k <= room then gc:setFont("sansserif", "r", 10); U.text(gc, U.fit(gc, self.o[i], w - 20), x + w / 2, y + 8 + k * 14, C.text, 10, "r", 0) end end
  end
end
function U.start()
  U.go(U.menu("Fate", { { text = "Dice", sub = "Any number of sides, up to 30 at once", act = function() U.go(dice) end }, { text = "Wheel", sub = "Spin for your own list of choices", act = function() U.go(wheel) end },
    { text = "Coins", sub = "Flip 1 to 20", act = function() U.go(coin) end }, { text = "Pick a name", sub = "Who goes first?", act = function() U.go(pick) end }, { text = "Teams", sub = "Split everyone up fairly", act = function() U.go(team) end } }, { hint = "arrows: move   enter: choose" }))
end
