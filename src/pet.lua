-- Pocket Pet : raise one of six animals. How you treat it decides what it grows into.
local C, W, H = U.C, U.W, U.H
C.bg = { 44, 36, 60 }; C.card = { 62, 50, 84 }; C.sel = { 92, 74, 122 }; C.line = { 116, 98, 148 }; C.dim = { 200, 188, 220 }; C.acc = { 255, 160, 190 }; C.accText = { 60, 14, 34 }
local KIND = { { "Otter", { 140, 96, 64 }, { 232, 204, 170 } }, { "Cat", { 240, 160, 80 }, { 255, 236, 210 } }, { "Axolotl", { 255, 170, 190 }, { 255, 222, 230 } }, { "Dino", { 110, 190, 110 }, { 220, 240, 180 } }, { "Robot", { 150, 170, 190 }, { 90, 230, 230 } }, { "Ghost", { 235, 235, 250 }, { 205, 205, 235 } } }
local TRAIT = { "loves snacks more than anything", "sleeps a lot and knocks things over", "is always happy to see you", "is loud and a bit clumsy", "enjoys math. Really", "likes the dark and terrible jokes" }
-- name, price, hunger, fun, energy, clean
local FOOD = { { "Apple", 2, 16, 2, 4, 0 }, { "Fish", 4, 28, 4, 6, -4 }, { "Sandwich", 5, 34, 3, 6, -3 }, { "Pizza", 8, 42, 12, 4, -10 }, { "Salad", 5, 26, -2, 14, 0 }, { "Ice cream", 7, 14, 24, 6, -8 }, { "Cookie", 3, 10, 14, 5, -3 }, { "Sushi", 10, 40, 14, 10, 0 }, { "Energy drink", 9, 4, 8, 44, 0 }, { "Birthday cake", 20, 50, 40, 10, -14 } }
local HAT = { { "Party hat", 25 }, { "Cap", 30 }, { "Bow", 30 }, { "Beanie", 35 }, { "Glasses", 40 }, { "Headphones", 60 }, { "Chef hat", 70 }, { "Top hat", 90 }, { "Grad cap", 120 }, { "Crown", 300 } }
local ROOM = { { "Bedroom", 0, { 250, 214, 170 }, { 176, 124, 86 } }, { "Beach", 80, { 140, 214, 246 }, { 244, 222, 160 } }, { "Forest", 80, { 168, 220, 170 }, { 96, 148, 84 } }, { "Classroom", 120, { 220, 232, 226 }, { 190, 160, 120 } }, { "Space", 200, { 22, 20, 54 }, { 120, 116, 140 } }, { "Volcano lair", 260, { 92, 34, 44 }, { 60, 40, 46 } } }
local FORM = { { "Scholar", "raised on study time" }, { "Champion", "raised on games" }, { "Gourmet", "raised on good food" }, { "Rascal", "raised by... nobody really" }, { "Legend", "raised perfectly" } }
local S = U.load("pet", nil) or { album = {} }
local function keep() U.save("pet", S) end
local function hatch(kind, name) local a = S.album; S = { album = a, kind = kind, name = name, stage = 0, xp = 0, food = 70, fun = 70, zip = 80, clean = 90, cash = S.cash or 20, study = 0, play = 0, eat = 0, slip = 0, bond = 0, hat = 0, hats = S.hats or {}, room = S.room or 1, rooms = S.rooms or { true }, mess = 0 }; keep() end
local STAGE = { [0] = "Egg", "Baby", "Kid", "Teen" }
local NEED = { [0] = 5, 30, 90, 200 }

-- ---- the drawing: body size r, look direction d, mood ----
local function hat(gc, i, x, y, r)      -- x, y = top of the head
  if i == 1 then U.poly(gc, { x - r * 0.4, y, x + r * 0.4, y, x, y - r, x - r * 0.4, y }, { 90, 200, 255 }); U.disc(gc, x, y - r, r * 0.14, { 255, 230, 80 })
  elseif i == 2 then U.oval(gc, x, y, r * 0.6, r * 0.34, { 230, 60, 60 }); U.box(gc, x, y - r * 0.02, r, r * 0.18, 2, { 180, 40, 40 })
  elseif i == 3 then U.poly(gc, { x, y, x - r * 0.5, y - r * 0.32, x - r * 0.5, y + r * 0.32, x, y }, { 255, 90, 150 }); U.poly(gc, { x, y, x + r * 0.5, y - r * 0.32, x + r * 0.5, y + r * 0.32, x, y }, { 255, 90, 150 }); U.disc(gc, x, y, r * 0.14, { 255, 160, 200 })
  elseif i == 4 then U.oval(gc, x, y, r * 0.62, r * 0.44, { 90, 110, 200 }); U.box(gc, x - r * 0.66, y, r * 1.32, r * 0.24, 3, { 240, 240, 250 }); U.disc(gc, x, y - r * 0.44, r * 0.16, { 240, 240, 250 })
  elseif i == 5 then for _, k in ipairs({ -1, 1 }) do gc:setPen("medium", "smooth"); U.ring(gc, x + k * r * 0.32, y + r * 0.72, r * 0.26, { 30, 30, 40 }) end U.line(gc, x - r * 0.08, y + r * 0.72, x + r * 0.08, y + r * 0.72, { 30, 30, 40 }, "medium")
  elseif i == 6 then U.col(gc, { 40, 40, 56 }); gc:setPen("thick", "smooth"); gc:drawArc(x - r * 0.86, y - r * 0.1, r * 1.72, r * 1.6, 0, 180); gc:setPen("thin", "smooth"); for _, k in ipairs({ -1, 1 }) do U.oval(gc, x + k * r * 0.86, y + r * 0.72, r * 0.18, r * 0.28, { 255, 90, 90 }) end
  elseif i == 7 then U.box(gc, x - r * 0.4, y - r * 0.4, r * 0.8, r * 0.5, 2, { 250, 250, 250 }); for k = -1, 1 do U.disc(gc, x + k * r * 0.32, y - r * 0.5, r * 0.28, { 250, 250, 250 }) end
  elseif i == 8 then U.box(gc, x - r * 0.72, y - r * 0.06, r * 1.44, r * 0.16, 3, { 30, 30, 40 }); U.rect(gc, x - r * 0.42, y - r * 0.8, r * 0.84, r * 0.78, { 30, 30, 40 }); U.rect(gc, x - r * 0.42, y - r * 0.24, r * 0.84, r * 0.14, { 200, 50, 60 })
  elseif i == 9 then U.poly(gc, { x - r * 0.8, y - r * 0.16, x, y - r * 0.44, x + r * 0.8, y - r * 0.16, x, y + r * 0.1, x - r * 0.8, y - r * 0.16 }, { 34, 34, 60 }); U.line(gc, x, y - r * 0.16, x + r * 0.66, y + r * 0.3, { 255, 206, 74 }, "medium"); U.disc(gc, x + r * 0.66, y + r * 0.34, r * 0.1, { 255, 206, 74 })
  elseif i == 10 then U.poly(gc, { x - r * 0.5, y + r * 0.1, x - r * 0.56, y - r * 0.5, x - r * 0.26, y - r * 0.16, x, y - r * 0.6, x + r * 0.26, y - r * 0.16, x + r * 0.56, y - r * 0.5, x + r * 0.5, y + r * 0.1, x - r * 0.5, y + r * 0.1 }, { 255, 206, 60 }); U.disc(gc, x, y - r * 0.08, r * 0.1, { 230, 60, 90 }) end
end
local function pet(gc, k, x, y, r, o)       -- y = feet
  o = o or {}; local c, b, d = KIND[k][2], KIND[k][3], o.dir or 1; local dark = U.mix(c, { 0, 0, 0 }, 0.28); local t = U.now() / 1000
  local sq = o.sleep and 0.06 * math.sin(t * 2) or 0.03 * math.sin(t * 4); local bh = r * (0.92 + sq); local by = y - bh; local hy = by - r * 0.72 + sq * r * 2
  if k == 6 then
    y = y - 8 - math.sin(t * 2) * 4; by = y - r; hy = by - r * 0.3
    U.disc(gc, x, by - r * 0.2, r, c); U.rect(gc, x - r, by - r * 0.2, 2 * r, r * 0.95, c); for i = -1, 1 do U.disc(gc, x + i * r * 0.66, by + r * 0.75, r * 0.34, c) end
    U.oval(gc, x - r * 1.05, by + math.sin(t * 4) * 3, r * 0.26, r * 0.18, c); U.oval(gc, x + r * 1.05, by - math.sin(t * 4) * 3, r * 0.26, r * 0.18, c)
  else
    if k == 1 then U.oval(gc, x - d * r * 1.05, y - r * 0.24, r * 0.62, r * 0.2, dark) elseif k == 2 then U.line(gc, x - d * r * 0.7, y - r * 0.4, x - d * r * 1.3, y - r * (1.1 + 0.2 * math.sin(t * 3)), c, "thick")
    elseif k == 3 then U.poly(gc, { x - d * r * 0.5, y - r * 0.2, x - d * r * 1.6, y - r * 0.8, x - d * r * 1.4, y, x - d * r * 0.5, y - r * 0.2 }, dark) elseif k == 4 then U.poly(gc, { x - d * r * 0.4, y - r, x - d * r * 1.7, y - r * 0.1, x - d * r * 0.4, y, x - d * r * 0.4, y - r }, c); for i = 0, 2 do local sx, sy = x - d * r * (0.5 + i * 0.3), y - r * (1.1 - i * 0.3); U.poly(gc, { sx - 4, sy + 3, sx, sy - 6, sx + 4, sy + 3, sx - 4, sy + 3 }, { 240, 150, 70 }) end end
    for _, f in ipairs({ -1, 1 }) do U.oval(gc, x + f * r * 0.46, y - r * 0.08, r * 0.3, r * 0.16, dark) end
    if k == 5 then U.box(gc, x - r * 0.72, by - bh * 0.62, r * 1.44, bh * 1.5, 5, c); U.box(gc, x - r * 0.42, by - bh * 0.1, r * 0.84, r * 0.5, 3, { 40, 50, 66 }); for i = 0, 2 do U.disc(gc, x + (i - 1) * r * 0.24, by + r * 0.14, r * 0.07, math.floor(t * 3) % 3 == i and { 255, 230, 90 } or b) end
    else U.oval(gc, x, by, r * 0.76, bh, c); U.oval(gc, x + d * r * 0.06, by + bh * 0.18, r * 0.5, bh * 0.68, b) end
    for _, f in ipairs({ -1, 1 }) do U.oval(gc, x + f * r * 0.72, by - r * 0.06 + (o.hop and -r * 0.4 or 0), r * 0.17, r * 0.34, k == 5 and dark or c) end
    -- head
    if k == 1 then for _, f in ipairs({ -1, 1 }) do U.disc(gc, x + f * r * 0.66, hy - r * 0.5, r * 0.2, dark) end
    elseif k == 2 then for _, f in ipairs({ -1, 1 }) do U.poly(gc, { x + f * r * 0.2, hy - r * 0.6, x + f * r * 0.82, hy - r * 0.2, x + f * r * 0.72, hy - r * 1.14, x + f * r * 0.2, hy - r * 0.6 }, c) end
    elseif k == 3 then for _, f in ipairs({ -1, 1 }) do for i = -1, 1 do U.line(gc, x + f * r * 0.7, hy + i * r * 0.2, x + f * r * 1.24, hy + i * r * 0.44 - r * 0.2 + math.sin(t * 3 + i) * 2, { 230, 80, 120 }, "thick") end end
    elseif k == 5 then U.line(gc, x, hy - r * 0.6, x, hy - r * 1.05, dark, "medium"); U.disc(gc, x, hy - r * 1.08, r * 0.13, { 255, 90, 90 }) end
    if k == 5 then U.box(gc, x - r * 0.82, hy - r * 0.66, r * 1.64, r * 1.2, 6, c); U.box(gc, x - r * 0.64, hy - r * 0.44, r * 1.28, r * 0.78, 4, { 30, 40, 56 }) else U.oval(gc, x, hy, r * 0.86, r * 0.74, c); if k ~= 3 then U.oval(gc, x + d * r * 0.08, hy + r * 0.26, r * 0.46, r * 0.32, b) end end
  end
  local ink = k == 5 and b or { 30, 22, 34 }; local ey = hy - r * 0.08; local blink = (t + k) % 3.4 < 0.12
  for _, f in ipairs({ -1, 1 }) do
    local ex = x + f * r * 0.34 + d * r * 0.05
    if o.sleep or blink then U.line(gc, ex - r * 0.13, ey, ex + r * 0.13, ey, ink, "medium") elseif o.mood == "happy" then U.col(gc, ink); gc:setPen("medium", "smooth"); gc:drawArc(ex - r * 0.13, ey - r * 0.1, r * 0.26, r * 0.26, 0, 180); gc:setPen("thin", "smooth")
    else U.disc(gc, ex, ey, r * 0.13, ink); U.disc(gc, ex + r * 0.04, ey - r * 0.05, r * 0.045, { 255, 255, 255 }) end
    if o.mood ~= "sad" and k ~= 5 then U.oval(gc, x + f * r * 0.56 + d * r * 0.05, ey + r * 0.26, r * 0.12, r * 0.07, { 255, 150, 160 }) end
  end
  U.col(gc, ink); gc:setPen("medium", "smooth"); local mx, my = x + d * r * 0.06, hy + r * 0.22
  if o.eat and math.floor(t * 6) % 2 == 0 then U.oval(gc, mx, my + 1, r * 0.14, r * 0.14, ink) elseif o.mood == "sad" then gc:drawArc(mx - r * 0.14, my, r * 0.28, r * 0.2, 0, 180) else gc:drawArc(mx - r * 0.14, my - r * 0.1, r * 0.28, r * 0.2, 180, 180) end
  gc:setPen("thin", "smooth"); if k == 1 or k == 2 then U.oval(gc, mx, my - r * 0.12, r * 0.09, r * 0.06, { 70, 36, 40 }) end
  -- grown up looks
  if o.form == 1 and (o.hat or 0) ~= 5 then hat(gc, 5, x + d * r * 0.05, hy - r * 0.74, r) elseif o.form == 2 then U.box(gc, x - r * 0.8, hy - r * 0.5, r * 1.6, r * 0.18, 2, { 230, 60, 60 }) elseif o.form == 3 then U.poly(gc, { x - r * 0.4, by - r * 0.3, x + r * 0.4, by - r * 0.3, x, by + r * 0.4, x - r * 0.4, by - r * 0.3 }, { 250, 250, 250 }) elseif o.form == 4 then U.oval(gc, x + r * 0.34 + d * r * 0.05, ey, r * 0.2, r * 0.18, { 30, 30, 40 }); U.line(gc, x - r * 0.7, hy - r * 0.44, x + r * 0.7, hy - r * 0.02, { 30, 30, 40 })
  elseif o.form == 5 then for i = 0, 4 do local a = t + i * 1.257; U.disc(gc, x + math.cos(a) * r * 1.5, by - r * 0.4 + math.sin(a) * r * 0.9, 2.2, { 255, 226, 110 }) end end
  if (o.hat or 0) > 0 then hat(gc, o.hat, x + (o.hat == 5 and d * r * 0.05 or 0), hy - r * (k == 5 and 0.68 or 0.68), r) end
  return hy
end
local function egg(gc, k, x, y, r, w) local c = KIND[k][2]; U.oval(gc, x + w, y - r, r * 0.78, r, { 250, 244, 230 }); for i = 0, 4 do U.disc(gc, x + w + math.cos(i * 2.2) * r * 0.42, y - r + math.sin(i * 2.2) * r * 0.6, r * 0.13, c) end end
local function room(gc, i)
  local q = ROOM[i]; local t = U.now() / 1000; U.rect(gc, 0, 34, W, 96, q[3]); U.rect(gc, 0, 130, W, 44, q[4])
  if i == 1 then U.box(gc, 24, 46, 56, 42, 4, { 255, 255, 255 }); U.rect(gc, 28, 50, 48, 34, { 150, 210, 250 }); U.disc(gc, 62, 62, 7, { 255, 236, 140 }); U.rect(gc, 51, 50, 2, 34, { 255, 255, 255 }); U.box(gc, 236, 84, 70, 52, 5, { 126, 84, 58 }); U.box(gc, 230, 106, 80, 30, 6, { 120, 160, 230 }); U.box(gc, 236, 98, 30, 14, 5, { 255, 255, 255 }); U.oval(gc, 150, 154, 70, 13, { 220, 120, 120 }); U.oval(gc, 150, 154, 56, 9, { 240, 160, 150 })
  elseif i == 2 then U.disc(gc, 270, 58, 15, { 255, 236, 130 }); U.rect(gc, 0, 108, W, 22, { 60, 150, 210 }); for k = 0, 5 do U.oval(gc, (k * 64 + t * 8) % 340 - 10, 118, 16, 2, { 180, 226, 250 }) end U.line(gc, 40, 134, 48, 74, { 140, 96, 56 }, "thick"); for k = 0, 4 do U.line(gc, 48, 74, 48 + math.cos(k * 1.1 + 0.2) * 30, 72 - math.sin(k * 0.7) * 14 + k % 2 * 10, { 50, 150, 80 }, "thick") end
  elseif i == 3 then for k = 0, 6 do local x = k * 52 + 6; U.rect(gc, x - 4, 92, 8, 40, { 110, 78, 52 }); U.poly(gc, { x - 24, 104, x, 44 + k % 3 * 8, x + 24, 104, x - 24, 104 }, k % 2 == 0 and { 70, 140, 84 } or { 88, 160, 96 }) end for k = 0, 3 do U.disc(gc, 40 + k * 76, 146 + k % 2 * 12, 3, { 255, 220, 120 }) end
  elseif i == 4 then U.box(gc, 60, 44, 150, 56, 3, { 150, 104, 66 }); U.rect(gc, 64, 48, 142, 48, { 44, 96, 76 }); U.text(gc, "2 + 2 = fish", 135, 62, { 230, 244, 236 }, 11, "r", 0); U.disc(gc, 262, 62, 14, { 255, 255, 255 }); U.line(gc, 262, 62, 262, 53, { 30, 30, 30 }); U.line(gc, 262, 62, 269, 64, { 30, 30, 30 })
  elseif i == 5 then for k = 0, 26 do U.rect(gc, (k * 47) % W, 36 + (k * 31) % 90, 1 + k % 2, 1 + k % 2, { 255, 255, 255 }) end U.disc(gc, 256, 72, 20, { 230, 150, 90 }); U.oval(gc, 256, 74, 34, 5, { 250, 200, 140 }); for k = 0, 4 do U.oval(gc, 30 + k * 66, 150 + k % 2 * 10, 14, 4, { 92, 88, 112 }) end
  else for k = 0, 3 do local x = k * 90 + 20; U.poly(gc, { x - 50, 130, x, 56 + k % 2 * 16, x + 50, 130, x - 50, 130 }, { 66, 30, 40 }) end U.oval(gc, 90, 160, 50, 7, { 255, 120, 40 }); U.oval(gc, 90, 160, 36, 4, { 255, 200, 80 }); for k = 0, 5 do U.disc(gc, 30 + k * 52, 120 - (t * 20 + k * 30) % 80, 2, { 255, 150, 60 }) end end
end

local function mood() local low = math.min(S.food, S.fun, S.zip, S.clean); return low < 25 and "sad" or (S.food + S.fun + S.zip + S.clean > 290 and "happy" or "ok") end
local home = { live = true, sel = 1, x = 150, dir = 1, goal = 150, hint = "left/right: choose   enter: do it   p: pet it" }
local function add(k, v) S[k] = U.clamp(S[k] + v, 0, 100) end
local function grow(n)
  S.xp = S.xp + n; local need = NEED[S.stage]
  if need and S.xp >= need and S.stage < 4 then
    if S.stage < 3 then S.stage = S.stage + 1; home.party = 2; U.toast(S.stage == 1 and "It hatched!" or S.name .. " grew up a bit!", "good")
    else
      S.stage = 4; local a, m = 1, math.max(S.study, S.play, S.eat); if S.slip > 60 then a = 4 elseif S.bond > 40 and S.slip < 12 and math.min(S.study, S.play, S.eat) >= 0.55 * m then a = 5 elseif m == S.study then a = 1 elseif m == S.play then a = 2 else a = 3 end
      S.form = a; S.album[S.kind .. "-" .. a] = S.name; home.party = 3; U.toast("A " .. FORM[a][1] .. "! Saved in the album", "good")
    end
  end
  keep()
end
U.petGrow = grow
local function awake() if S.stage == 0 then U.toast("It is still an egg. Pet it!", "bad") return end if home.nap then U.toast("Shh, it is asleep", "bad") return end return true end

-- ---- minigames ----
local function finish(what, score, coins) S.cash = S.cash + coins; add("fun", what == "study" and -4 or 18); add("zip", -9); S[what] = S[what] + 3; S.bond = S.bond + 1; U.back(); U.toast("+" .. coins .. " coins", "good"); grow(4 + math.min(8, math.floor(coins / 3))) end
local function CATCH()
  local g = { live = true, x = 150, go = 1, t = 30, n = 0, miss = 0, drop = {}, nx = 0, title = "Snack Catch", hint = "left/right to move. Catch the food, dodge the bombs" }
  g.right = function() return g.n .. " caught" end
  function g:arrow(k) if k == "left" then self.go = -1 elseif k == "right" then self.go = 1 end self.gt = 0.22 end
  function g:move(x) self.x = U.clamp(x, 16, W - 16) end
  function g:tick(dt)
    self.t = self.t - dt; self.nx = self.nx - dt; if self.gt and self.gt > 0 then self.gt = self.gt - dt; self.x = U.clamp(self.x + self.go * 210 * dt, 16, W - 16) end
    if self.nx < 0 then self.nx = 0.5 + math.random() * 0.4 - (30 - self.t) * 0.008; self.drop[#self.drop + 1] = { x = U.rnd(20, W - 20), y = 20, v = 62 + (30 - self.t) * 2.4 + U.rnd(0, 26), bomb = math.random() < 0.24, c = ({ { 236, 80, 80 }, { 255, 190, 80 }, { 130, 210, 110 } })[U.rnd(1, 3)] } end
    for i = #self.drop, 1, -1 do local d = self.drop[i]; d.y = d.y + d.v * dt; if d.y > 152 and d.y < 182 and math.abs(d.x - self.x) < 21 then table.remove(self.drop, i); if d.bomb then self.t = self.t - 4; self.ouch = 0.5 else self.n = self.n + 1 end elseif d.y > 200 then table.remove(self.drop, i) end end
    self.ouch = (self.ouch or 0) - dt; if self.t <= 0 then finish("play", self.n, 2 + self.n) end
  end
  function g:paint(gc) U.rect(gc, 0, 20, W, 178, { 150, 206, 240 }); U.rect(gc, 0, 184, W, 14, { 110, 180, 110 }); for _, d in ipairs(self.drop) do if d.bomb then U.disc(gc, d.x, d.y, 8, { 40, 40, 50 }); U.line(gc, d.x + 4, d.y - 7, d.x + 8, d.y - 12, { 255, 160, 60 }, "medium") else U.disc(gc, d.x, d.y, 8, d.c); U.line(gc, d.x, d.y - 7, d.x + 3, d.y - 12, { 70, 110, 50 }, "medium") end end pet(gc, S.kind, self.x, 188, 14, { mood = self.ouch > 0 and "sad" or "happy", hat = S.hat, dir = self.go or 1 }); U.bar(gc, 60, 26, 198, 7, self.t / 30, C.acc) end
  return g
end
local function QUIZ()
  local g = { live = true, n = 0, ok = 0, title = "Study Time", hint = "type the answer, then enter   esc: stop", text = "" }
  local function new() local l = S.stage + math.floor(g.ok / 4); local a, b = U.rnd(2, 6 + l * 3), U.rnd(2, 6 + l * 2); local k = U.rnd(1, 4); if k == 1 then g.q, g.a = a .. " + " .. b * 3, a + b * 3 elseif k == 2 then g.q, g.a = a + b * 2 .. " - " .. b * 2, a elseif k == 3 then g.q, g.a = a .. " x " .. b, a * b else g.q, g.a = a * b .. " / " .. a, b end g.t = 12; g.text = "" end
  new(); g.right = function() return g.n + 1 .. " of 10" end
  local function mark(good) g.n = g.n + 1; if good then g.ok = g.ok + 1 end g.flash = { good, g.q .. " = " .. g.a, 1 }; if g.n >= 10 then finish("study", g.ok, 1 + g.ok * 2) else new() end end
  function g:char(c) if c:find("^[%d%-]$") and #self.text < 6 then self.text = self.text .. c end end
  function g:del() self.text = self.text:sub(1, -2) end
  function g:enter() if self.text ~= "" then mark(tonumber(self.text) == self.a) end end
  function g:tick(dt) self.t = self.t - dt; if self.flash then self.flash[3] = self.flash[3] - dt; if self.flash[3] <= 0 then self.flash = nil end end if self.t <= 0 then mark(false) end end
  function g:paint(gc) U.box(gc, 20, 30, 200, 84, 6, { 150, 104, 66 }); U.rect(gc, 26, 36, 188, 72, { 40, 90, 72 }); U.text(gc, self.q, 120, 42, { 240, 250, 244 }, 24, "b", 0); U.text(gc, "= " .. self.text .. (math.floor(U.now() / 400) % 2 == 0 and "_" or ""), 120, 76, C.acc, 16, "b", 0); pet(gc, S.kind, 262, 118, 20, { dir = -1, hat = S.hat, form = S.form, mood = self.flash and (self.flash[1] and "happy" or "sad") or "ok", hop = self.flash and self.flash[1] }); U.bar(gc, 26, 132, 266, 8, self.t / 12, C.acc); for i = 1, 10 do U.disc(gc, 40 + i * 22, 158, 5, i <= self.n and C.good or C.line) end if self.flash then U.text(gc, self.flash[2], 160, 174, self.flash[1] and C.good or C.bad, 11, "b", 0) end end
  return g
end
local function ECHO()
  local g = { live = true, seq = {}, title = "Copy Me", hint = "watch the arrows, then repeat them", st = "show", t = 0 }; local DIR = { "up", "right", "down", "left" }
  g.right = function() return "Round " .. #g.seq end
  local function more() g.seq[#g.seq + 1] = U.rnd(1, 4); g.st = "show"; g.t = -0.5; g.i = 1 end more()
  function g:arrow(k) if self.st ~= "you" then return end self.lit = k; self.lt = 0.2; if DIR[self.seq[self.i]] == k then self.i = self.i + 1; if self.i > #self.seq then more() end else finish("play", #self.seq, (#self.seq - 1) * 3 + 1) end end
  function g:tick(dt) self.t = self.t + dt; self.lt = (self.lt or 0) - dt; if self.st == "show" and self.t > #self.seq * 0.6 then self.st = "you"; self.i = 1 end end
  function g:paint(gc)
    local on_; if self.st == "show" and self.t > 0 and self.t % 0.6 < 0.42 then on_ = DIR[self.seq[math.floor(self.t / 0.6) + 1]] elseif self.lt > 0 then on_ = self.lit end
    local P = { up = { 159, 58, { 240, 90, 90 } }, right = { 215, 104, { 90, 170, 255 } }, down = { 159, 150, { 255, 206, 74 } }, left = { 103, 104, { 100, 210, 130 } } }
    for k, p in pairs(P) do U.disc(gc, p[1], p[2], 25, on_ == k and p[3] or U.mix(p[3], C.bg, 0.68)); local a = ({ up = 90, right = 0, down = 270, left = 180 })[k] * math.pi / 180; local q = {}; for _, z in ipairs({ 0, 2.4, -2.4, 0 }) do q[#q + 1] = p[1] + math.cos(a + z) * 12; q[#q + 1] = p[2] - math.sin(a + z) * 12 end U.poly(gc, q, { 255, 255, 255 }) end
    U.text(gc, self.st == "show" and "Watch..." or "Your turn!", 159, 95, C.text, 11, "b", 0); pet(gc, S.kind, 270, 184, 17, { dir = -1, hat = S.hat, mood = "happy", form = S.form, hop = self.lt > 0 }) end
  return g
end
local function HOP()
  local g = { live = true, y = 0, v = 0, d = 0, t = 0, ob = {}, nx = 1.2, title = "Hop Run", hint = "enter or up: jump" }
  g.right = function() return math.floor(g.d) .. " m" end
  function g:enter() if self.y <= 0 then self.v = 245 end end function g:arrow(k) if k == "up" then self:enter() end end g.click = g.enter
  function g:tick(dt) self.t = self.t + dt; local sp = 105 + self.t * 3.2; self.d = self.d + sp * dt / 14; self.y = self.y + self.v * dt; self.v = self.v - 640 * dt; if self.y <= 0 then self.y = 0; self.v = 0 end self.nx = self.nx - dt; if self.nx < 0 then self.nx = 0.95 + math.random() * 0.9; self.ob[#self.ob + 1] = { x = W + 10, h = U.rnd(12, 24) } end for i = #self.ob, 1, -1 do local o = self.ob[i]; o.x = o.x - sp * dt; if o.x < -20 then table.remove(self.ob, i) elseif math.abs(o.x - 60) < 13 and self.y < o.h - 4 then finish("play", self.d, 2 + math.floor(self.d / 14)) return end end end
  function g:paint(gc) U.rect(gc, 0, 20, W, 140, { 255, 206, 160 }); U.disc(gc, 250, 64, 20, { 255, 240, 190 }); for i = 0, 4 do U.oval(gc, 340 - (self.d * 4 + i * 90) % 440, 160, 60, 34 + i % 2 * 12, { 236, 160, 130 }) end U.rect(gc, 0, 160, W, 38, { 150, 100, 90 }); for i = 0, 8 do U.rect(gc, 330 - (self.d * 14 + i * 40) % 360, 166 + i % 3 * 9, 12, 2, { 120, 76, 70 }) end for _, o in ipairs(self.ob) do U.box(gc, o.x - 6, 160 - o.h, 12, o.h, 5, { 70, 150, 90 }); U.box(gc, o.x - 11, 160 - o.h * 0.7, 7, o.h * 0.35, 3, { 70, 150, 90 }) end pet(gc, S.kind, 60, 162 - self.y, 13, { mood = "happy", hat = S.hat, hop = self.y > 0 }) end
  return g
end
U.petGames = { CATCH = CATCH, QUIZ = QUIZ, ECHO = ECHO, HOP = HOP }

local function SHOPM()
  return U.menu("Shop", function()
    local r = { { text = "HATS", head = true } }
    for i, h in ipairs(HAT) do local own = S.hats[i]; r[#r + 1] = { text = h[1], right = own and (S.hat == i and "Wearing" or "Wear") or h[2] .. " coins", rc = own and C.good, act = function() if own then S.hat = S.hat == i and 0 or i elseif S.cash >= h[2] then S.cash = S.cash - h[2]; S.hats[i] = true; S.hat = i; S.bond = S.bond + 2; U.toast("Looking good!", "good") else U.toast("Not enough coins", "bad") end keep() end } end
    r[#r + 1] = { text = "ROOMS", head = true }
    for i, h in ipairs(ROOM) do local own = S.rooms[i]; r[#r + 1] = { text = h[1], dot = h[3], right = own and (S.room == i and "Here now" or "Move in") or h[2] .. " coins", rc = own and C.good, act = function() if own then S.room = i elseif S.cash >= h[2] then S.cash = S.cash - h[2]; S.rooms[i] = true; S.room = i else U.toast("Not enough coins", "bad") end keep() end } end
    return r
  end, { right = function() return S.cash .. " coins" end })
end
local function ALBUM()
  local a = { title = "Album", hint = "Every animal has five grown up forms.   esc: back", live = true }
  a.right = function() local n = 0; for _ in pairs(S.album) do n = n + 1 end return n .. " / 30" end
  function a:paint(gc) for k = 1, 6 do for f = 1, 5 do local x, y = 66 + (f - 1) * 54, 52 + (k - 1) * 28; local got = S.album[k .. "-" .. f]; U.box(gc, x - 24, y - 26, 50, 26, 4, C.card); if got then pet(gc, k, x, y - 1, 8, { form = f, mood = "happy" }) else U.text(gc, "?", x, y - 22, C.line, 11, "b", 0) end end U.text(gc, KIND[k][1], 4, 32 + (k - 1) * 28, C.dim, 9, "b") end end
  return a
end
local function CHOOSE()
  local p = { title = "Pick an egg", live = true, i = 1, hint = "left/right: look   enter: take it home" }
  function p:arrow(k) self.i = (self.i - 1 + ((k == "right" or k == "down") and 1 or -1)) % 6 + 1 end
  function p:enter() local k = self.i; U.ask("Name your " .. KIND[k][1]:lower(), "", function(t) hatch(k, t:sub(1, 12)); U.home(); U.swap(home) end) end
  function p:paint(gc) U.rect(gc, 0, 130, W, 68, C.card); for d = -1, 1 do local k = (self.i - 1 + d) % 6 + 1; if d ~= 0 then egg(gc, k, 159 + d * 104, 146, 22, 0) end end pet(gc, self.i, 159, 150, 32, { mood = "happy" }); U.text(gc, KIND[self.i][1], 159, 154, C.acc, 16, "b", 0); U.text(gc, "It " .. TRAIT[self.i] .. ".", 159, 178, C.dim, 10, "r", 0) end
  return p
end
local ACT = {
  { "Feed", { 255, 150, 90 }, function() if awake() then U.go(U.menu("Kitchen", function() local r = {}; for _, f in ipairs(FOOD) do r[#r + 1] = { text = f[1], right = f[2] .. " coins", sub = "Fills " .. f[3] .. (f[4] > 9 and ", fun" or "") .. (f[5] > 9 and ", energy" or "") .. (f[6] < -5 and ", messy" or ""), act = function() if S.food > 96 then U.toast("It is stuffed", "bad") return end if S.cash < f[2] then U.toast("Play or study for coins", "bad") return end S.cash = S.cash - f[2]; add("food", f[3]); add("fun", f[4]); add("zip", f[5]); add("clean", f[6]); S.eat = S.eat + 1.5; home.eat = 1.6; home.food = f[1]; U.back(); grow(3) end } end return r end, { right = function() return S.cash .. " coins" end })) end end },
  { "Play", { 90, 190, 255 }, function() if awake() then if S.zip < 10 then U.toast("Too tired to play", "bad") return end U.go(U.menu("Games", { { text = "Snack Catch", sub = "Catch falling food", act = function() U.swap(CATCH()) end }, { text = "Copy Me", sub = "Remember the arrows", act = function() U.swap(ECHO()) end }, { text = "Hop Run", sub = "Jump the cactus", act = function() U.swap(HOP()) end } })) end end },
  { "Study", { 255, 214, 90 }, function() if awake() then if S.zip < 10 then U.toast("Too tired to think", "bad") return end U.go(QUIZ()) end end },
  { "Wash", { 130, 220, 230 }, function() if awake() then S.clean = 100; S.mess = 0; home.bub = 1.8; S.bond = S.bond + 1; grow(2) end end },
  { "Sleep", { 160, 140, 240 }, function() if S.stage > 0 then home.nap = not home.nap and 6 or nil; if home.nap then U.toast("Good night") end end end },
  { "Shop", { 250, 130, 180 }, function() U.go(SHOPM()) end }, { "Album", { 150, 210, 130 }, function() U.go(ALBUM()) end },
  { "More", { 190, 190, 200 }, function() U.go(U.menu("More", { { text = "Change its name", act = function() U.ask("New name", "", function(t) S.name = t:sub(1, 12); keep(); U.back() end) end }, { text = "Start a new egg", sub = "Coins, hats, rooms and the album stay", act = function() U.go(CHOOSE()) end }, { text = "Teach a trick", sub = "Costs a little energy", act = function() U.back(); if awake() then home.trick = 1.4; add("zip", -4); add("fun", 8); S.bond = S.bond + 2; S.play = S.play + 1; grow(3) end end } })) end },
}
function home:arrow(k) if k == "left" or k == "up" then self.sel = (self.sel - 2) % #ACT + 1 else self.sel = self.sel % #ACT + 1 end end
function home:enter() ACT[self.sel][3]() end
function home:click(x, y) if y > 172 then self.sel = U.clamp(math.floor((x - 3) / 39) + 1, 1, #ACT); self:enter() else self:char("p") end end
function home:char(c) if c:lower() == "p" then if self.nap then return end self.love = 1; S.bond = S.bond + 0.3; add("fun", 2); if S.stage == 0 then self.wig = 0.5; grow(1) end end end
function home:esc() keep(); U.toast("Saved. Press ctrl + S to keep it", "good") end
function home:tick(dt)
  self.t = (self.t or 0) + dt; self.save = (self.save or 0) + dt
  for _, k in ipairs({ "love", "eat", "bub", "trick", "party", "wig" }) do if self[k] then self[k] = self[k] - dt; if self[k] <= 0 then self[k] = nil end end end
  if S.stage > 0 then
    if self.nap then add("zip", 16 * dt); self.nap = self.nap - dt; if S.zip >= 100 or self.nap <= 0 then self.nap = nil; U.toast(S.name .. " woke up") ; grow(2) end
    else add("food", -0.3 * dt); add("fun", -0.26 * dt); add("zip", -0.14 * dt); add("clean", -(0.16 + S.mess * 0.2) * dt); if math.random() < dt / 95 and S.mess < 3 then S.mess = S.mess + 1 end if math.min(S.food, S.fun, S.clean) < 15 then S.slip = S.slip + dt * 0.5 end end
    if not self.nap and not self.eat and not self.bub then local d = self.goal - self.x; if math.abs(d) > 2 then self.dir = d > 0 and 1 or -1; self.x = self.x + self.dir * 26 * dt elseif math.random() < dt * 0.4 then self.goal = U.rnd(90, 226) end end
  end
  if self.save > 20 then self.save = 0; keep() end
end
local SAY = { food = "I'm hungry!", fun = "I'm bored...", zip = "So sleepy", clean = "I need a bath" }
function home:paint(gc)
  room(gc, S.room); local R = ({ [0] = 26, 15, 20, 25, 29 })[S.stage]; local x, y = self.x, 158
  for i = 1, S.mess or 0 do local mx = 60 + i * 60; U.oval(gc, mx, 166, 8, 4, { 116, 82, 54 }); U.oval(gc, mx, 161, 5, 4, { 136, 98, 66 }) end
  U.oval(gc, x, y + 1, R * 0.9, 4, U.mix(ROOM[S.room][4], { 0, 0, 0 }, 0.3)); local top
  if S.stage == 0 then egg(gc, S.kind, x, y, R, self.wig and math.sin(self.t * 40) * 3 or 0); top = y - R * 2
  else
    local jy = self.trick and math.abs(math.sin(self.trick * 6)) * 24 or self.party and math.abs(math.sin(self.party * 7)) * 12 or 0
    top = pet(gc, S.kind, x, y - jy, R, { dir = self.trick and (math.floor(self.trick * 10) % 2 * 2 - 1) or self.dir, mood = (self.love or self.party or self.eat) and "happy" or mood(), sleep = self.nap, eat = self.eat, hat = S.hat, form = S.form, hop = self.trick or self.party }) - R * 0.8
  end
  if self.love then for i = -1, 1 do local hx, hy = x + i * 16, top - 6 - (1 - self.love) * 20 - i * i * -4; U.disc(gc, hx - 2.4, hy, 3, { 255, 80, 120 }); U.disc(gc, hx + 2.4, hy, 3, { 255, 80, 120 }); U.poly(gc, { hx - 5, hy + 1, hx + 5, hy + 1, hx, hy + 7, hx - 5, hy + 1 }, { 255, 80, 120 }) end end
  if self.eat then U.text(gc, "Yum! " .. self.food, x, top - 18, { 60, 30, 50 }, 10, "b", 0) end
  if self.bub then for i = 0, 9 do local a = i * 2.4 + self.t * 2; U.disc(gc, x + math.cos(a) * R * 1.2, y - R + math.sin(a * 1.3) * R, 4 + i % 3 * 2, { 226, 246, 255 }) end end
  if self.nap then for i = 0, 2 do U.text(gc, "z", x + 20 + i * 9, top - 4 - i * 9 - (self.t * 6) % 6, { 255, 255, 255 }, 10 + i, "b") end U.col(gc, { 20, 16, 50 }) end
  if self.party then for i = 0, 20 do U.rect(gc, (i * 53 + self.t * 30) % W, 34 + (i * 37 + self.t * 80) % 136, 4, 4, ({ { 255, 90, 120 }, { 255, 214, 80 }, { 110, 220, 140 }, { 110, 180, 255 } })[i % 4 + 1]) end end
  if S.stage > 0 and not (self.nap or self.eat or self.love or self.bub) then local lo, v = nil, 28; for k in pairs(SAY) do if S[k] < v then v = S[k]; lo = k end end if lo then gc:setFont("sansserif", "b", 9); local w = gc:getStringWidth(SAY[lo]) + 14; U.box(gc, x + 14, top - 20, w, 17, 7, { 255, 255, 255 }); U.poly(gc, { x + 20, top - 5, x + 30, top - 5, x + 16, top + 4, x + 20, top - 5 }, { 255, 255, 255 }); U.text(gc, SAY[lo], x + 21, top - 19, { 60, 40, 70 }, 9, "b") end end
  -- top bar
  U.rect(gc, 0, 0, W, 34, C.card); U.text(gc, S.name or "", 8, 1, C.text, 11, "b"); U.text(gc, S.stage == 4 and FORM[S.form][1] or STAGE[S.stage], 8, 16, C.dim, 9)
  local need = NEED[S.stage]; if need then local last = S.stage > 0 and NEED[S.stage - 1] or 0; U.bar(gc, 50, 22, 34, 6, (S.xp - last) / (need - last), C.acc) end
  for i, q in ipairs({ { "Food", "food", { 255, 150, 90 } }, { "Fun", "fun", { 90, 190, 255 } }, { "Energy", "zip", { 170, 150, 250 } }, { "Clean", "clean", { 130, 220, 230 } } }) do local bx = 94 + (i - 1) * 42; U.text(gc, q[1], bx, 3, C.dim, 7, "b"); U.bar(gc, bx, 19, 36, 8, S[q[2]] / 100, S[q[2]] < 25 and C.bad or q[3]) end
  U.disc(gc, 270, 16, 5, { 255, 206, 74 }); U.text(gc, S.cash, 279, 8, C.text, 10, "b")
  U.rect(gc, 0, 174, W, 24, C.bg); for i, a in ipairs(ACT) do local ax = 4 + (i - 1) * 39; U.box(gc, ax, 176, 37, 20, 6, i == self.sel and a[2] or C.card); U.text(gc, a[1], ax + 18.5, 179, i == self.sel and { 30, 20, 40 } or a[2], 9, "b", 0) end
end
function U.start() if S.kind then U.go(home) else U.go(CHOOSE()) end end
U.petHome = home; U.petState = function() return S end; U.petDraw = pet
