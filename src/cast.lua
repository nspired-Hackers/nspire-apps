-- Cast : a fishing game. Cast, wait for the bite, then keep the line tight without snapping it.
local C, W, H = U.C, U.W, U.H
C.bg = { 12, 32, 52 }; C.card = { 20, 48, 74 }; C.sel = { 34, 76, 112 }; C.line = { 62, 110, 148 }; C.dim = { 160, 192, 216 }; C.acc = { 255, 202, 74 }; C.accText = { 44, 28, 0 }
-- name, spot, depth from-to (0 top, 1 bottom), size cm from-to, value, how rare (big = common), fight, colour, lure it likes
local FISH = {
  { "Bluegill", 1, 0.05, 0.5, 8, 24, 4, 30, 0.7, { 88, 150, 190 }, 1 }, { "Sunfish", 1, 0.05, 0.4, 8, 20, 5, 26, 0.7, { 240, 160, 60 }, 1 }, { "Perch", 1, 0.3, 0.8, 12, 35, 7, 18, 0.9, { 150, 170, 60 }, 2 },
  { "Bass", 1, 0.4, 1, 20, 60, 14, 10, 1.3, { 86, 130, 70 }, 2 }, { "Catfish", 1, 0.8, 1, 30, 90, 20, 6, 1.6, { 110, 100, 100 }, 1 }, { "Golden Koi", 1, 0.2, 0.7, 30, 70, 90, 1.4, 1.5, { 255, 176, 40 }, 3 },
  { "Trout", 2, 0.1, 0.6, 18, 55, 12, 26, 1.2, { 180, 150, 130 }, 2 }, { "Chub", 2, 0.2, 0.9, 12, 40, 8, 26, 0.9, { 150, 150, 160 }, 1 }, { "Pike", 2, 0.3, 0.9, 40, 120, 26, 10, 1.8, { 110, 140, 70 }, 2 },
  { "Salmon", 2, 0.05, 0.5, 45, 110, 34, 9, 2.0, { 236, 130, 110 }, 3 }, { "River Eel", 2, 0.8, 1, 40, 110, 30, 7, 1.7, { 80, 90, 70 }, 1 }, { "Sturgeon", 2, 0.85, 1, 90, 260, 130, 1.3, 2.8, { 130, 136, 150 }, 3 },
  { "Clownfish", 3, 0.3, 0.8, 6, 14, 18, 24, 0.8, { 255, 120, 40 }, 1 }, { "Parrotfish", 3, 0.3, 0.9, 25, 70, 28, 18, 1.5, { 60, 210, 190 }, 2 }, { "Snapper", 3, 0.4, 1, 30, 90, 36, 14, 1.9, { 240, 90, 80 }, 3 },
  { "Barracuda", 3, 0.05, 0.4, 60, 160, 58, 8, 2.4, { 170, 186, 200 }, 2 }, { "Mahi Mahi", 3, 0.05, 0.5, 60, 170, 80, 5, 2.7, { 120, 220, 80 }, 3 }, { "Reef Shark", 3, 0.5, 1, 100, 220, 210, 1.3, 3.4, { 140, 150, 164 }, 3 },
  { "Lanternfish", 4, 0.3, 1, 4, 14, 30, 24, 0.9, { 90, 200, 255 }, 4 }, { "Squid", 4, 0.3, 0.9, 30, 120, 60, 16, 2.0, { 236, 150, 170 }, 3 }, { "Tuna", 4, 0.05, 0.4, 80, 250, 130, 10, 3.1, { 70, 96, 150 }, 3 },
  { "Anglerfish", 4, 0.8, 1, 20, 100, 170, 6, 2.4, { 120, 80, 70 }, 4 }, { "Marlin", 4, 0.05, 0.3, 150, 420, 340, 2.4, 3.8, { 60, 90, 200 }, 3 }, { "Old Tentacles", 4, 0.9, 1, 400, 900, 1200, 0.6, 4.6, { 170, 70, 160 }, 4 },
}
local SPOT = { { "Otter Pond", 0, { 122, 196, 232 }, { 44, 120, 140 }, { 18, 58, 70 } }, { "Cold River", 180, { 160, 200, 214 }, { 50, 116, 150 }, { 20, 50, 82 } }, { "Coral Reef", 900, { 134, 214, 240 }, { 30, 160, 184 }, { 10, 70, 112 } }, { "The Deep", 3500, { 34, 40, 78 }, { 20, 46, 92 }, { 6, 10, 28 } } }
local ROD = { { "Stick", 0, 1 }, { "Fiberglass rod", 90, 1.7 }, { "Carbon rod", 600, 2.7 }, { "Titanium rod", 2600, 4.2 } }
local REEL = { { "Hand line", 0, 1 }, { "Spinning reel", 70, 1.45 }, { "Bait caster", 480, 2 }, { "Power winch", 2200, 2.8 } }
local LURE = { { "Worm", 0, "Small fish and bottom feeders" }, { "Spinner", 60, "Hunters: bass, pike, barracuda" }, { "Fresh shrimp", 420, "The big and the picky" }, { "Glow squid", 1800, "Things that live in the dark" } }
local JUNK = { "an old boot", "a soggy math test", "somebody's TI-83", "a tin can", "seaweed. Lots of it" }
local S = U.load("cast", { cash = 0, spot = 1, spots = 1, rod = 1, reel = 1, lures = { true }, lure = 1, log = {}, n = 0, best = 0 })
local function keep() U.save("cast", S) end

local function fishArt(gc, x, y, len, c, dir, name)
  local h = len * 0.36; local d = dir or 1
  if name == "Squid" or name == "Old Tentacles" then
    for i = -2, 2 do U.line(gc, x - d * len * 0.05, y + i * h * 0.14, x - d * len * 0.62, y + i * h * 0.3 + math.sin(U.now() / 200 + i) * 3, c, "medium") end
    U.oval(gc, x + d * len * 0.18, y, len * 0.34, h * 0.55, c)
  else
    local thin = (name == "River Eel" or name == "Barracuda" or name == "Pike") and 0.55 or 1; h = h * thin
    U.poly(gc, { x - d * len * 0.3, y, x - d * len * 0.56, y - h * 0.55, x - d * len * 0.48, y, x - d * len * 0.56, y + h * 0.55, x - d * len * 0.3, y }, U.mix(c, { 0, 0, 0 }, 0.25))
    U.poly(gc, { x - d * len * 0.1, y - h * 0.3, x + d * len * 0.02, y - h * (name == "Reef Shark" and 1.1 or 0.82), x + d * len * 0.16, y - h * 0.3, x - d * len * 0.1, y - h * 0.3 }, U.mix(c, { 0, 0, 0 }, 0.25))
    U.oval(gc, x, y, len * 0.4, h * 0.5, c); U.oval(gc, x + d * len * 0.02, y + h * 0.2, len * 0.28, h * 0.24, U.mix(c, { 255, 255, 255 }, 0.4))
    if name == "Clownfish" then for _, k in ipairs({ -0.12, 0.14 }) do U.rect(gc, x + d * len * k - 2, y - h * 0.42, len * 0.06 + 1, h * 0.84, { 255, 255, 255 }) end end
    if name == "Marlin" then U.line(gc, x + d * len * 0.36, y, x + d * len * 0.68, y - 2, U.mix(c, { 0, 0, 0 }, 0.3), "medium") end
    if name == "Anglerfish" or name == "Lanternfish" then U.line(gc, x + d * len * 0.2, y - h * 0.4, x + d * len * 0.5, y - h * 0.8, c); U.disc(gc, x + d * len * 0.5, y - h * 0.8, math.max(2, len * 0.05), { 180, 255, 240 }) end
  end
  U.disc(gc, x + d * len * 0.26, y - h * 0.08, math.max(1.5, len * 0.045), { 255, 255, 255 }); U.disc(gc, x + d * len * 0.275, y - h * 0.08, math.max(1, len * 0.022), { 0, 0, 0 })
end

local TOPW, BED = 74, 194            -- water surface and lake bed
local G = { live = true, title = nil }
local function newFish()
  local tot, pool = 0, {}
  for i, f in ipairs(FISH) do if f[2] == S.spot then local w = f[8]; pool[#pool + 1] = { i, w }; tot = tot + w end end
  local r = math.random() * tot; local id = pool[1][1]
  for _, p in ipairs(pool) do r = r - p[2]; if r <= 0 then id = p[1] break end end
  local f = FISH[id]; local k = math.random() ^ 1.6; local cm = f[5] + (f[6] - f[5]) * k
  local d = U.rnd(0, 1) * 2 - 1
  return { id = id, cm = cm, x = d > 0 and 60 - U.rnd(0, 40) or W + U.rnd(0, 40), y = TOPW + 12 + (f[3] + (f[4] - f[3]) * math.random()) * (BED - TOPW - 20), v = d * (14 + math.random() * 22), len = U.clamp(12 + cm * 0.14, 12, 58), ph = math.random() * 6 }
end
function G:open() self.st = "idle"; self.fish = {}; for i = 1, 7 do self.fish[i] = newFish(); self.fish[i].x = U.rnd(90, W - 10) end self.t = 0 end
G.hint = function()
  if G.st == "power" then return "enter: let go!" elseif G.st == "wait" then return "up/down: depth   left: reel in a bit   esc: pull it out" elseif G.st == "bite" then return "ENTER NOW!" elseif G.st == "fight" then return "tap enter to reel, ease off when it turns red" elseif G.st == "got" then return "enter: sell it   k: just log it and let it go" end
  return "enter: cast   l: change lure   s: shop   b: fish book   esc: map"
end
local RX, RY = 74, 40                 -- rod tip
function G:enter()
  local s = self.st
  if s == "idle" then self.st = "power"; self.t = 0
  elseif s == "power" then local p = self.p; self.st = "fly"; self.t = 0; self.tx = 100 + p * 205; self.lx, self.ly = RX, RY
  elseif s == "bite" then self.st = "fight"; self.ten = 0.35; self.dist = 1; self.slack = 0; self.rush = 0; self.t = 0
  elseif s == "fight" then self.ten = self.ten + 0.075 + 0.03 * self.f[9] / ROD[S.rod][3]; self.dist = self.dist - 0.034 * REEL[S.reel][3] / (0.65 + self.f[9] * 0.35)
  elseif s == "got" then S.cash = S.cash + self.price; U.toast("Sold for $" .. self.price, "good"); self:again_() keep()
  elseif s == "junk" then self:again_() end
end
function G:again_() self.st = "idle"; self.hook = nil end
function G:esc() if self.st == "idle" then U.back() elseif self.st == "wait" or self.st == "power" then self:again_() elseif self.st == "got" then self:enter() elseif self.st == "junk" then self:again_() end end
function G:arrow(k)
  if self.st ~= "wait" then if self.st == "fight" and (k == "left" or k == "down") then self:enter() end return end
  if k == "down" then self.want = math.min(BED - 4, self.want + 9) elseif k == "up" then self.want = math.max(TOPW + 6, self.want - 9) elseif k == "left" then self.lx = math.max(96, self.lx - 7) end
end
function G:char(c)
  c = c:lower()
  if self.st == "got" and c == "k" then U.toast("Off it goes", "good"); self:again_()
  elseif self.st == "idle" then if c == "s" then U.go(SHOP()) elseif c == "b" then U.go(BOOK()) elseif c == "l" then repeat S.lure = S.lure % 4 + 1 until S.lures[S.lure]; U.toast(LURE[S.lure][1]); keep() end end
end
function G:lose(msg) U.toast(msg, "bad"); for i, f in ipairs(self.fish) do if f == self.hook then self.fish[i] = newFish() end end self:again_() end
function G:tick(dt)
  self.t = self.t + dt; local s = self.st
  for i, f in ipairs(self.fish) do
    if f ~= self.hook then
      f.x = f.x + f.v * dt; f.y = f.y + math.sin(self.t * 1.3 + f.ph) * 3 * dt
      if f.x < -30 and f.v < 0 or f.x > W + 40 and f.v > 0 or f.x < 70 and f.v < 0 and math.random() < 0.05 then if f.x < 80 and f.x > -30 then f.v = -f.v else self.fish[i] = newFish() end end
    end
  end
  if s == "power" then self.p = 0.5 - 0.5 * math.cos(self.t * 3.2)
  elseif s == "fly" then
    local k = math.min(1, self.t / 0.6); self.lx = RX + (self.tx - RX) * k; self.ly = RY + (TOPW - RY) * k - math.sin(k * math.pi) * 34
    if k >= 1 then self.st = "wait"; self.want = TOPW + 40; self.ly = TOPW; self.t = 0; self.wait = 0; self.junk = 9 + math.random() * 26 end
  elseif s == "wait" then
    self.ly = self.ly + U.clamp(self.want - self.ly, -60 * dt, 34 * dt); self.wait = self.wait + dt
    if self.wait > self.junk and self.ly > BED - 16 then self.st = "junk"; self.jk = JUNK[U.rnd(1, #JUNK)] return end
    for _, f in ipairs(self.fish) do
      local d = FISH[f.id]; local dx, dy = self.lx - f.x, self.ly - f.y
      local r = 34 + (d[11] == S.lure and 26 or 0)
      if dx * dx + dy * dy * 3 < r * r then
        if not f.like then f.like = math.random() < (d[11] == S.lure and 0.9 or (d[2] == 4 and 0.25 or 0.42)) and 1 or -1 end
        if f.like == 1 then
          local n = math.max(1, math.sqrt(dx * dx + dy * dy)); f.x = f.x + dx / n * 34 * dt; f.y = f.y + dy / n * 34 * dt; if dx * f.v < 0 and math.abs(dx) > 6 then f.v = -f.v end
          if n < 7 then self.st = "bite"; self.t = 0; self.hook = f; self.f = d return end
        end
      else f.like = nil end
    end
  elseif s == "bite" then if self.t > 1.15 then self:lose("Too slow, it got away") end
  elseif s == "fight" then
    local f, h = self.f, self.hook
    if self.rush <= 0 and math.random() < dt * 0.55 then self.rush = 0.5 + math.random() * 0.7 end
    self.rush = self.rush - dt; local pull = self.rush > 0 and 1 or 0.2
    self.ten = self.ten - 0.42 * dt + pull * 0.34 * f[9] / ROD[S.rod][3] * dt; self.dist = self.dist + pull * 0.045 * f[9] / REEL[S.reel][3] * dt
    if self.ten < 0.06 then self.ten = math.max(0, self.ten); self.slack = self.slack + dt else self.slack = math.max(0, self.slack - dt) end
    if self.ten >= 1 then self:lose("Snap! The line broke") return end
    if self.slack > 1.6 then self:lose("Too much slack, it shook loose") return end
    if self.dist > 1.35 then self:lose("It ran off with all your line") return end
    local k = U.clamp(self.dist, 0, 1.3); local sx = self.hx or h.x; self.hx = sx
    h.x = 92 + (sx - 92) * k + math.sin(self.t * 5) * (self.rush > 0 and 9 or 3); h.y = TOPW + 8 + (h.y0 and h.y0 or h.y - TOPW) * 0 + (BED - TOPW - 30) * 0.55 * k + math.cos(self.t * 4) * 4
    self.lx, self.ly = h.x, h.y
    if self.dist <= 0 then
      self.st = "got"; self.t = 0; self.hx = nil; S.n = S.n + 1; local cm = U.round(h.cm, 1)
      self.price = math.max(1, math.floor(2.5 * f[7] * (0.6 + 0.9 * (h.cm - f[5]) / (f[6] - f[5])) + 0.5)); S.best = math.max(S.best, self.price)
      local id = f[1]; self.new = not S.log[id]; self.rec = S.log[id] and cm > S.log[id]; if not S.log[id] or cm > S.log[id] then S.log[id] = cm end
      self.cm = cm; for i, q in ipairs(self.fish) do if q == h then self.fish[i] = newFish() end end; keep()
    end
  end
  if s ~= "fight" and self.st ~= "fight" then self.hx = nil end
end
function G:paint(gc)
  local p = SPOT[S.spot]; local night = S.spot == 4
  U.rect(gc, 0, 0, W, TOPW, p[3])
  if night then for i = 1, 14 do U.rect(gc, (i * 53) % W, (i * 29) % 60, 1, 1, { 230, 230, 255 }) end U.disc(gc, 270, 24, 10, { 244, 240, 214 }) else U.disc(gc, 278, 22, 11, { 255, 236, 150 }); for i = 0, 1 do local x = (self.t * 3 + i * 170) % (W + 80) - 40; U.oval(gc, x, 20 + i * 14, 20, 5, { 255, 255, 255 }); U.oval(gc, x + 10, 17 + i * 14, 12, 5, { 255, 255, 255 }) end end
  if S.spot <= 2 then for i = 0, 7 do U.oval(gc, i * 48 + 12, TOPW, 34, 14 + (i * 7) % 9, S.spot == 1 and { 74, 146, 92 } or { 92, 124, 130 }) end end
  local n = 8; for i = 0, n - 1 do U.rect(gc, 0, TOPW + i * (H - TOPW) / n, W, (H - TOPW) / n + 1, U.mix(p[4], p[5], i / (n - 1))) end
  for i = 0, 10 do U.oval(gc, i * 33, BED + 8, 26, 9 + (i * 5) % 7, S.spot == 3 and { 214, 190, 140 } or { 46, 52, 48 }) end
  if S.spot == 3 then for i = 0, 5 do local x = 70 + i * 46; for j = -1, 1 do U.line(gc, x, BED, x + j * 9, BED - 16 - (i * 7) % 9, i % 2 == 0 and { 255, 110, 130 } or { 255, 180, 80 }, "thick") end end
  else for i = 0, 6 do local x = 84 + i * 36; U.line(gc, x, BED, x + math.sin(self.t + i) * 5, BED - 18 - (i * 5) % 11, night and { 40, 80, 110 } or { 40, 128, 84 }, "medium") end end
  for _, f in ipairs(self.fish) do local d = FISH[f.id]; if f ~= self.hook or self.st ~= "got" then local c = f == self.hook and d[10] or U.mix(d[10], p[5], 0.5); fishArt(gc, f.x, f.y, f.len, c, f.v > 0 and 1 or -1, d[1]) end end
  -- pier and otter
  U.rect(gc, 0, 64, 62, 7, { 146, 98, 58 }); for i = 0, 3 do U.rect(gc, 6 + i * 15, 71, 4, 28, { 112, 74, 42 }) end
  local fur, belly = { 122, 82, 54 }, { 226, 196, 160 }
  U.oval(gc, 16, 58, 13, 5, fur); U.oval(gc, 32, 48, 11, 16, fur); U.oval(gc, 35, 51, 7, 11, belly); U.disc(gc, 34, 29, 10, fur); U.disc(gc, 27, 21, 3, fur); U.disc(gc, 41, 21, 3, fur); U.oval(gc, 38, 32, 6, 5, belly)
  U.disc(gc, 34, 27, 1.5, { 0, 0, 0 }); U.disc(gc, 41, 27, 1.5, { 0, 0, 0 }); U.disc(gc, 40, 31, 1.8, { 40, 24, 20 }); U.oval(gc, 34, 20, 14, 3, { 230, 200, 110 }); U.oval(gc, 34, 16, 8, 5, { 230, 200, 110 })
  local bend = self.st == "fight" and self.ten * 9 or 0
  U.line(gc, 40, 52, RX, RY + bend, { 90, 56, 30 }, "medium")
  if self.st ~= "idle" and self.st ~= "power" and self.st ~= "got" and self.st ~= "junk" and self.lx then
    U.line(gc, RX, RY + bend, self.lx, self.ly, self.st == "fight" and self.ten > 0.75 and { 255, 120, 100 } or { 236, 240, 244 })
    if self.st ~= "fight" then U.disc(gc, self.lx, self.ly, 3, ({ { 240, 130, 140 }, { 230, 230, 240 }, { 255, 160, 120 }, { 130, 255, 210 } })[S.lure]) end
  end
  U.box(gc, W - 78, 4, 74, 17, 8, { 0, 0, 0 }); U.text(gc, "$" .. S.cash, W - 41, 5, C.acc, 10, "b", 0)
  U.text(gc, p[1], 92, 4, night and C.text or { 14, 44, 66 }, 10, "b")
  local s = self.st
  if s == "idle" then U.text(gc, "Lure: " .. LURE[S.lure][1], 92, 18, night and C.dim or { 30, 66, 90 }, 9)
  elseif s == "power" then U.box(gc, 92, 28, 120, 14, 7, { 255, 255, 255 }); U.box(gc, 94, 30, math.max(10, 116 * self.p), 10, 5, U.mix({ 95, 208, 138 }, { 255, 90, 80 }, self.p))
  elseif s == "bite" then U.disc(gc, self.lx, self.ly - 20, 11, { 255, 80, 70 }); U.text(gc, "!", self.lx, self.ly - 32, { 255, 255, 255 }, 16, "b", 0); U.text(gc, "BITE! Press enter!", W / 2 + 40, 40, { 255, 255, 255 }, 16, "b", 0)
  elseif s == "fight" then
    U.box(gc, 88, 24, 222, 38, 8, { 0, 0, 0 }); U.text(gc, "LINE", 96, 28, C.dim, 7, "b"); U.bar(gc, 124, 29, 178, 9, self.ten, self.ten > 0.75 and { 255, 80, 70 } or self.ten > 0.5 and { 255, 190, 60 } or { 95, 208, 138 })
    U.text(gc, "FISH", 96, 45, C.dim, 7, "b"); U.bar(gc, 124, 46, 178, 9, 1 - self.dist, { 90, 190, 255 })
    if self.rush > 0 then U.text(gc, "It's running!", self.lx, self.ly + 14, { 255, 220, 120 }, 10, "b", 0) end
  elseif s == "got" or s == "junk" then
    U.box(gc, 66, 34, 240, 150, 12, C.card)
    if s == "junk" then U.text(gc, "You caught...", 186, 60, C.dim, 11, "r", 0); U.para(gc, self.jk, 80, 88, 212, C.text, 12, "b", 0); U.text(gc, "Better luck next cast.", 186, 140, C.dim, 10, "r", 0)
    else
      fishArt(gc, 186, 92, U.clamp(70 + self.cm * 0.25, 70, 150), self.f[10], 1, self.f[1])
      U.text(gc, self.f[1], 186, 38, C.acc, 16, "b", 0); U.text(gc, self.cm .. " cm", 186, 130, C.text, 12, "b", 0)
      U.text(gc, self.new and "New in your book!" or self.rec and "Your biggest yet!" or "Best: " .. S.log[self.f[1]] .. " cm", 186, 146, (self.new or self.rec) and C.good or C.dim, 10, "b", 0); U.text(gc, "Worth $" .. self.price, 186, 162, C.acc, 11, "b", 0)
    end
  end
end
function BOOK()
  return U.menu("Fish book", function()
    local r, last = {}, 0
    for _, f in ipairs(FISH) do if f[2] ~= last then last = f[2]; r[#r + 1] = { text = SPOT[last][1]:upper(), head = true } end
      local b = S.log[f[1]]; r[#r + 1] = { text = b and f[1] or "???", dim = not b, dot = b and f[10] or { 50, 70, 90 }, right = b and b .. " cm", sub = b and ("Likes: " .. LURE[f[11]][1] .. "    Around $" .. math.floor(f[7] * 2.5)) or ("Lives " .. (f[4] <= 0.5 and "near the top" or f[3] >= 0.8 and "at the bottom" or "in the middle")), act = function() end } end
    return r
  end, { hint = "Biggest catch of each kind.   esc: back", right = function() local n = 0; for _ in pairs(S.log) do n = n + 1 end return n .. " / " .. #FISH end })
end
function SHOP()
  local function gear(r, list, key, what)
    r[#r + 1] = { text = what, head = true }; local i = S[key]; local nx = list[i + 1]
    r[#r + 1] = { text = list[i][1], sub = "You have this one", right = "Yours", rc = C.good, act = function() end }
    if nx then r[#r + 1] = { text = nx[1], sub = key == "rod" and "Stronger line, bigger fish" or "Reels in faster", right = "$" .. nx[2], act = function() if S.cash >= nx[2] then S.cash = S.cash - nx[2]; S[key] = i + 1; keep(); U.toast("Got the " .. nx[1], "good") else U.toast("Not enough money", "bad") end end } end
  end
  return U.menu("Tackle shop", function()
    local r = {}; gear(r, ROD, "rod", "ROD"); gear(r, REEL, "reel", "REEL"); r[#r + 1] = { text = "LURES", head = true }
    for i, l in ipairs(LURE) do r[#r + 1] = { text = l[1], sub = l[3], right = S.lures[i] and (S.lure == i and "In use" or "Use") or "$" .. l[2], rc = S.lures[i] and C.good, act = function()
      if S.lures[i] then S.lure = i elseif S.cash >= l[2] then S.cash = S.cash - l[2]; S.lures[i] = true; S.lure = i else U.toast("Not enough money", "bad") end keep() end } end
    return r
  end, { right = function() return "$" .. S.cash end })
end
function U.start()
  U.go(U.menu("Cast", function()
    local r = { { text = "WHERE TO?", head = true } }
    for i, p in ipairs(SPOT) do local open = i <= S.spots
      r[#r + 1] = { text = p[1], dim = not open, dot = p[4], sub = open and "Go fishing" or (i == S.spots + 1 and "Unlock this spot" or "Unlock the one before it first"), right = open and ">" or "$" .. p[2], act = function()
        if open then S.spot = i; keep(); U.go(G) elseif i == S.spots + 1 and S.cash >= p[2] then S.cash = S.cash - p[2]; S.spots = i; keep(); U.toast(p[1] .. " is open!", "good") else U.toast("Not yet", "bad") end end } end
    r[#r + 1] = { text = "Tackle shop", act = function() U.go(SHOP()) end }; r[#r + 1] = { text = "Fish book", act = function() U.go(BOOK()) end }
    return r
  end, { right = function() return "$" .. S.cash end, hint = "Your catch is saved with the document" }))
end
U.fishing = G; U.castState = S
