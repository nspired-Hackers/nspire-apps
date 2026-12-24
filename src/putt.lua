-- Putt : 18 holes of minigolf for 1 to 4 players on one calculator.
local C, W, H = U.C, U.W, U.H
C.bg = { 22, 58, 40 }; C.card = { 18, 44, 32 }; C.sel = { 40, 92, 64 }; C.line = { 84, 140, 108 }; C.dim = { 176, 208, 190 }; C.acc = { 255, 214, 90 }; C.accText = { 40, 32, 0 }
local BALL = { { 255, 255, 255 }, { 255, 120, 110 }, { 110, 190, 255 }, { 255, 206, 74 } }
local function R(x, y, w, h) return { x, y, x + w, y, x + w, y + h, x, y + h } end
-- o: edge of the green   b: blocks   sand / water / ice: areas   slope: {area, push x, push y}   mill: {x, y, length, speed}   move: {w, h, x1, y1, x2, y2, seconds}   port: {in x, y, out x, y}
local HOLES = {
  { "Warm Up", 2, { 50, 110 }, { 268, 110 }, o = R(24, 80, 270, 60) },
  { "Around the Corner", 2, { 48, 166 }, { 270, 54 }, o = { 24, 30, 294, 30, 294, 80, 80, 80, 80, 190, 24, 190 }, b = { { 24, 30, 58, 30, 24, 64 } } },
  { "The Post", 2, { 44, 110 }, { 274, 110 }, o = R(20, 50, 278, 120), b = { R(150, 90, 14, 40) } },
  { "Sand Trap", 3, { 44, 110 }, { 274, 110 }, o = R(20, 50, 278, 120), sand = { R(120, 50, 60, 82) }, b = { R(214, 90, 10, 80) } },
  { "Pond View", 3, { 44, 150 }, { 274, 70 }, o = R(20, 40, 278, 140), water = { R(110, 86, 100, 48) } },
  { "Windmill", 3, { 44, 110 }, { 280, 110 }, o = R(20, 60, 282, 100), b = { R(150, 60, 12, 34), R(150, 126, 12, 34) }, mill = { { 156, 110, 30, 1.5 } } },
  { "Downhill", 2, { 44, 60 }, { 274, 160 }, o = R(20, 36, 278, 148), slope = { { R(100, 36, 100, 148), 0, 70 } }, b = { R(200, 36, 10, 90) } },
  { "Zigzag", 4, { 44, 56 }, { 280, 164 }, o = R(20, 34, 282, 152), b = { R(80, 34, 10, 104), R(150, 82, 10, 104), R(220, 34, 10, 104) } },
  { "Portal", 2, { 46, 60 }, { 270, 60 }, o = R(20, 34, 278, 152), b = { R(150, 34, 12, 152) }, port = { { 60, 156, 250, 156 } } },
  { "Ice Rink", 3, { 44, 110 }, { 276, 60 }, o = R(20, 34, 282, 152), ice = { R(90, 34, 140, 152) }, b = { R(150, 84, 24, 24), R(200, 130, 24, 24) } },
  { "The Gate", 3, { 44, 110 }, { 280, 110 }, o = R(20, 60, 282, 100), b = { R(150, 60, 12, 30), R(150, 130, 12, 30) }, move = { { 12, 26, 150, 88, 150, 106, 1.6 } } },
  { "Island", 3, { 44, 110 }, { 262, 110 }, o = R(20, 34, 282, 152), water = { R(150, 34, 48, 60), R(150, 126, 48, 60), R(198, 34, 104, 26), R(198, 160, 104, 26) } },
  { "Hourglass", 3, { 44, 110 }, { 278, 110 }, o = { 20, 40, 302, 40, 302, 180, 20, 180 }, b = { { 90, 40, 230, 40, 160, 98 }, { 90, 180, 230, 180, 160, 122 } } },
  { "Uphill Battle", 3, { 44, 160 }, { 160, 56 }, o = R(20, 34, 282, 152), slope = { { R(90, 80, 140, 60), 0, 90 } }, sand = { R(90, 34, 34, 46) } },
  { "Double Mill", 4, { 40, 60 }, { 284, 160 }, o = R(20, 34, 282, 152), b = { R(100, 34, 10, 50), R(100, 140, 10, 46), R(210, 34, 10, 50), R(210, 140, 10, 46) }, mill = { { 105, 112, 25, 2 }, { 215, 112, 25, -2.4 } } },
  { "Pinball", 3, { 40, 110 }, { 284, 110 }, o = R(20, 34, 282, 152), b = { { 110, 60, 126, 76, 110, 92, 94, 76 }, { 110, 128, 126, 144, 110, 160, 94, 144 }, { 160, 94, 176, 110, 160, 126, 144, 110 }, { 212, 60, 228, 76, 212, 92, 196, 76 }, { 212, 128, 228, 144, 212, 160, 196, 144 } } },
  { "Conveyor", 4, { 44, 160 }, { 276, 160 }, o = R(20, 34, 282, 152), b = { R(150, 90, 14, 96) }, slope = { { R(90, 34, 60, 152), 0, -80 }, { R(164, 34, 60, 152), 0, 80 } }, water = { R(90, 34, 128, 14) } },
  { "The Big One", 5, { 40, 166 }, { 284, 50 }, o = R(20, 30, 284, 160), b = { R(74, 80, 10, 110), R(140, 30, 10, 104), R(206, 84, 10, 106) }, sand = { R(84, 150, 56, 40) }, water = { R(150, 30, 56, 30) }, mill = { { 111, 72, 24, 1.8 } }, move = { { 10, 30, 256, 34, 256, 90, 2 } } },
}
local function inside(p, x, y) local c, n = false, #p; local j = n - 1; for i = 1, n, 2 do if (p[i + 1] > y) ~= (p[j + 1] > y) and x < (p[j] - p[i]) * (y - p[i + 1]) / (p[j + 1] - p[i + 1]) + p[i] then c = not c end j = i end return c end
local function area(list, x, y) for _, p in ipairs(list or {}) do if inside(p, x, y) then return true end end end
local RAD, CUP = 3.2, 6
local function movers(h, t)
  local s = {}
  for _, m in ipairs(h.mill or {}) do for k = 0, 1 do local a = t * m[4] + k * math.pi / 2; local cx, cy = math.cos(a) * m[3], math.sin(a) * m[3]; s[#s + 1] = { m[1] - cx, m[2] - cy, m[1] + cx, m[2] + cy, spin = m } end end
  for _, m in ipairs(h.move or {}) do local k = 0.5 - 0.5 * math.cos(t * math.pi / m[7]); local x, y = m[3] + (m[5] - m[3]) * k, m[4] + (m[6] - m[4]) * k; s[#s + 1] = { x, y, x + m[1], y, box = m, x = x, y = y }; s[#s + 1] = { x + m[1], y, x + m[1], y + m[2] }; s[#s + 1] = { x + m[1], y + m[2], x, y + m[2] }; s[#s + 1] = { x, y + m[2], x, y } end
  return s
end
local function edges(h) if h.seg then return h.seg end h.seg = {}; local function add(p) local n = #p; for i = 1, n, 2 do local j = i + 2; if j > n then j = 1 end h.seg[#h.seg + 1] = { p[i], p[i + 1], p[j], p[j + 1] } end end add(h.o); for _, b in ipairs(h.b or {}) do add(b) end return h.seg end
local function hit(b, s)
  local ex, ey = s[3] - s[1], s[4] - s[2]; local L = ex * ex + ey * ey; local k = U.clamp(((b.x - s[1]) * ex + (b.y - s[2]) * ey) / L, 0, 1)
  local nx, ny = b.x - s[1] - ex * k, b.y - s[2] - ey * k; local d2 = nx * nx + ny * ny
  if d2 < RAD * RAD and d2 > 1e-9 then
    local d = math.sqrt(d2); nx, ny = nx / d, ny / d; b.x = b.x + nx * (RAD - d); b.y = b.y + ny * (RAD - d); local v = b.vx * nx + b.vy * ny
    if v < 0 then b.vx = b.vx - 1.78 * v * nx; b.vy = b.vy - 1.78 * v * ny end
    if s.spin then b.vx = b.vx + nx * 26; b.vy = b.vy + ny * 26 end
    return true
  end
end
-- one small step. returns "in", "wet" or "stop"
local function step(h, b, t, dt)
  b.x = b.x + b.vx * dt; b.y = b.y + b.vy * dt
  for _, s in ipairs(edges(h)) do hit(b, s) end
  if b.mv then for _, s in ipairs(b.mv) do hit(b, s) end end
  local v = math.sqrt(b.vx * b.vx + b.vy * b.vy); local dx, dy = h[4][1] - b.x, h[4][2] - b.y; local d = math.sqrt(dx * dx + dy * dy)
  if d < CUP and v < 190 then return "in" end
  if d < CUP + 3 and v < 230 then b.vx = b.vx + dx * 26 * dt * 8; b.vy = b.vy + dy * 26 * dt * 8 end
  if area(h.water, b.x, b.y) then return "wet" end
  local fr = area(h.sand, b.x, b.y) and 330 or area(h.ice, b.x, b.y) and 22 or 88; local push
  for _, s in ipairs(h.slope or {}) do if inside(s[1], b.x, b.y) then b.vx = b.vx + s[2] * dt; b.vy = b.vy + s[3] * dt; push = true; fr = 44 end end
  for _, p in ipairs(h.port or {}) do local ax, ay = b.x - p[1], b.y - p[2]; if ax * ax + ay * ay < 64 then b.x, b.y = p[3], p[4]; local q = math.max(v, 60) / math.max(v, 1); b.vx, b.vy = b.vx * q, b.vy * q; b.jump = true end end
  v = math.sqrt(b.vx * b.vx + b.vy * b.vy); local nv = math.max(0, v - fr * dt); if v > 0 then b.vx, b.vy = b.vx * nv / v, b.vy * nv / v end
  if nv < 2 and not push then b.vx, b.vy = 0, 0 return "stop" end
end
local MAXV = 400
local N, names, game = 1, { "Player 1", "Player 2", "Player 3", "Player 4" }, nil
local best = U.load("putt", {})
local G = { live = true, a = 0, p = 0.5 }
local NP = 1
local function start(first, last, players)
  NP = players or N
  G.first, G.last, G.no = first, last, first; G.score = {}; for i = 1, NP do G.score[i] = {} end
  U.go(G); G:setup()
end
function G:setup() self.h = HOLES[self.no]; self.balls = {}; for i = 1, NP do self.balls[i] = { x = self.h[3][1], y = self.h[3][2], vx = 0, vy = 0, n = 0 } end self.turn = 1; self.t = 0; self.st = "aim"; self:face(); self.card = nil; self.msg = 1.6 end
function G:face() local b = self.balls[self.turn]; self.a = math.atan2(self.h[4][2] - b.y, self.h[4][1] - b.x); self.p = 0.5 end
function G:next()
  local n = self.turn; for k = 1, NP do n = n % NP + 1; if not self.balls[n].done then self.turn = n; self.st = "aim"; self:face() return end end
  self.st = "card"; for i = 1, NP do self.score[i][self.no] = self.balls[i].n end
end
function G:enter()
  if self.st == "aim" then local b = self.balls[self.turn]; b.ox, b.oy = b.x, b.y; b.vx, b.vy = math.cos(self.a) * MAXV * self.p, math.sin(self.a) * MAXV * self.p; b.n = b.n + 1; self.st = "roll"; self.rt = 0; self.trail = {}
  elseif self.st == "card" then if self.no < self.last then self.no = self.no + 1; self:setup() else self:finish() end end
end
function G:finish()
  if NP == 1 and self.first == 1 and self.last == 18 then local s = 0; for i = 1, 18 do s = s + self.score[1][i] end if not best.full or s < best.full then best.full = s; U.save("putt", best); U.toast("New best round!", "good") end end
  U.back()
end
function G:arrow(k)
  if self.st ~= "aim" then return end
  local fine = U.now() - (self.lk or 0) < 160 and 0.05 or 0.018; self.lk = U.now()
  if k == "left" then self.a = self.a - fine elseif k == "right" then self.a = self.a + fine elseif k == "up" then self.p = math.min(1, self.p + 0.03) else self.p = math.max(0.05, self.p - 0.03) end
end
function G:move(x, y) if self.st == "aim" then local b = self.balls[self.turn]; local dx, dy = x - b.x, y - b.y; local d = math.sqrt(dx * dx + dy * dy); if d > 5 then self.a = math.atan2(dy, dx); self.p = U.clamp(d / 150, 0.05, 1) end end end
function G:click(x, y) if self.st == "aim" then self:move(x, y) end self:enter() end
function G:esc() U.yes("Leave this round?", "Scores from this round are lost", function() U.back() end) end
function G:tick(dt)
  self.t = self.t + dt; self.msg = self.msg - dt
  if self.st == "roll" then
    local b = self.balls[self.turn]; self.rt = self.rt + dt; local n = math.max(1, math.ceil(math.sqrt(b.vx ^ 2 + b.vy ^ 2) * dt / 2.4)); n = math.min(n, 18); local r
    for i = 1, n do b.mv = movers(self.h, self.t + i * dt / n); r = step(self.h, b, self.t, dt / n); if r then break end end
    self.trail[#self.trail + 1] = { b.x, b.y }; if #self.trail > 9 then table.remove(self.trail, 1) end
    if r == "in" then b.done = true; local d = b.n - self.h[2]; U.toast(b.n == 1 and "Hole in one!" or d <= -2 and "Eagle!" or d == -1 and "Birdie!" or d == 0 and "Par" or d == 1 and "Bogey" or "+" .. d, d <= 0 and "good" or nil); b.x, b.y = self.h[4][1], self.h[4][2]; self:next()
    elseif r == "wet" then b.x, b.y, b.vx, b.vy = b.ox, b.oy, 0, 0; b.n = b.n + 1; U.toast("Splash! One stroke penalty", "bad"); self:next()
    elseif r == "stop" or self.rt > 14 then b.vx, b.vy = 0, 0; if b.n >= 10 then b.done = true; U.toast("10 strokes, moving on") end self:next() end
  end
end
local function off(p, dx, dy) local q = {}; for i = 1, #p, 2 do q[i] = p[i] + dx; q[i + 1] = p[i + 1] + dy end q[#q + 1] = q[1]; q[#q + 1] = q[2]; return q end
function G:paint(gc)
  local h = self.h; if self.st == "card" then return self:scores(gc) end
  U.poly(gc, off(h.o, 0, 4), { 12, 34, 24 }); U.poly(gc, off(h.o, 0, 0), { 96, 190, 104 })
  gc:clipRect("set", 20, 26, 284, 170); if #h.o == 8 then for i = 0, 6 do if i % 2 == 0 then local x = h.o[1] + i * (h.o[3] - h.o[1]) / 7; U.rect(gc, x, h.o[2], (h.o[3] - h.o[1]) / 7, h.o[6] - h.o[2], { 104, 200, 112 }) end end end gc:clipRect("reset")
  for _, s in ipairs(h.sand or {}) do U.poly(gc, off(s, 0, 0), { 236, 214, 150 }) end
  for _, s in ipairs(h.ice or {}) do U.poly(gc, off(s, 0, 0), { 196, 234, 248 }) end
  for _, s in ipairs(h.water or {}) do U.poly(gc, off(s, 0, 0), { 58, 150, 220 }); for i = 0, 2 do local x, y = s[1] + 8 + i * (s[3] - s[1]) / 3, s[2] + 6 + (i % 2) * 8; U.line(gc, x + math.sin(self.t * 2 + i) * 3, y, x + 10 + math.sin(self.t * 2 + i) * 3, y, { 170, 220, 250 }) end end
  for _, s in ipairs(h.slope or {}) do
    U.poly(gc, off(s[1], 0, 0), { 78, 168, 92 }); local d = s[3] > 0 and 1 or -1
    for x = s[1][1] + 14, s[1][3] - 8, 24 do for k = 0, 3 do local y = s[1][2] + ((k / 4 + self.t * 0.35 * d) % 1) * (s[1][6] - s[1][2]); if y > s[1][2] + 6 and y < s[1][6] - 6 then U.line(gc, x - 4, y - 3 * d, x, y + 2 * d, { 150, 224, 156 }); U.line(gc, x + 4, y - 3 * d, x, y + 2 * d, { 150, 224, 156 }) end end end
  end
  for _, p in ipairs(h.port or {}) do U.disc(gc, p[1], p[2], 9, { 90, 60, 200 }); U.disc(gc, p[1], p[2], 5, { 30, 16, 80 }); U.disc(gc, p[3], p[4], 9, { 255, 150, 60 }); U.disc(gc, p[3], p[4], 5, { 120, 50, 10 }) end
  U.disc(gc, h[4][1], h[4][2], CUP + 0.5, { 16, 30, 22 })
  gc:setPen("medium", "smooth"); U.col(gc, { 240, 236, 220 }); gc:drawPolyLine(off(h.o, 0, 0)); gc:setPen("thin", "smooth")
  for _, b in ipairs(h.b or {}) do U.poly(gc, off(b, 0, 3), { 96, 62, 36 }); U.poly(gc, off(b, 0, 0), { 190, 134, 84 }) end
  for _, s in ipairs(movers(h, self.t)) do if s.spin then U.line(gc, s[1], s[2], s[3], s[4], { 226, 70, 70 }, "thick"); U.disc(gc, s.spin[1], s.spin[2], 5, { 250, 240, 220 }) elseif s.box then U.box(gc, s.x, s.y, s.box[1], s.box[2], 3, { 226, 70, 70 }) end end
  local fx, fy = h[4][1], h[4][2]; U.line(gc, fx, fy, fx, fy - 24, { 240, 240, 240 }, "medium"); U.poly(gc, { fx, fy - 24, fx + 13, fy - 19, fx, fy - 14, fx, fy - 24 }, { 240, 70, 70 })
  if self.st == "roll" then for i, q in ipairs(self.trail) do U.disc(gc, q[1], q[2], 1 + i * 0.18, U.mix({ 96, 190, 104 }, { 255, 255, 255 }, i / 14)) end end
  for i, b in ipairs(self.balls) do if not b.done and (b.n > 0 or i == self.turn) and i ~= self.turn then U.disc(gc, b.x, b.y, RAD, BALL[i]) end end
  local b = self.balls[self.turn]
  if self.st == "aim" then for i = 1, 8 do local d = 8 + i * (6 + self.p * 9); if i <= 2 + self.p * 6 then U.disc(gc, b.x + math.cos(self.a) * d, b.y + math.sin(self.a) * d, 1.6, { 255, 255, 255 }) end end end
  if not b.done then U.disc(gc, b.x + 1, b.y + 1.5, RAD + 0.4, { 30, 80, 44 }); U.disc(gc, b.x, b.y, RAD + 0.4, BALL[self.turn]) end
  U.rect(gc, 0, 0, W, 20, C.card); gc:setFont("sansserif", "b", 11); U.text(gc, U.fit(gc, self.no .. "  " .. h[1], NP > 1 and 136 or 160), 8, 2, C.text, 11, "b"); U.text(gc, "Par " .. h[2], NP > 1 and 150 or 172, 3, C.dim, NP > 1 and 9 or 10)
  if NP > 1 then U.disc(gc, 192, 10, 4, BALL[self.turn]); U.text(gc, names[self.turn], 200, 3, C.text, 9, "b") end
  U.text(gc, (NP > 1 and "#" or "Stroke ") .. b.n + (self.st == "aim" and 1 or 0), W - 8, 3, C.acc, NP > 1 and 9 or 10, "b", 1)
  U.rect(gc, 0, 198, W, 14, C.card)
  if self.st == "aim" then U.bar(gc, 8, 201, 90, 8, self.p, U.mix({ 95, 208, 138 }, { 255, 90, 80 }, self.p)); U.text(gc, "arrows: aim, power   enter: hit", W - 8, 198, C.dim, 7, "r", 1) end
end
function G:scores(gc)
  U.header(gc, "Scorecard", "Hole " .. self.no); local a = math.max(self.first, self.no <= 9 and 1 or self.no - 8); local z = math.min(self.last, a + 8)
  U.text(gc, "Hole", 10, 34, C.dim, 9); U.text(gc, "Par", 10, 50, C.dim, 9)
  for i = a, z do local x = 90 + (i - a) * 18.5; U.text(gc, i, x, 34, C.dim, 9, "b", 0); U.text(gc, HOLES[i][2], x, 50, C.dim, 9, "r", 0) end U.text(gc, "Total", 300, 34, C.dim, 9, "b", 1)
  for p = 1, NP do
    local y, s, par = 72 + (p - 1) * 26, 0, 0; U.box(gc, 6, y - 3, W - 12, 22, 6, C.card); U.disc(gc, 16, y + 8, 4, BALL[p]); U.text(gc, names[p], 24, y, C.text, 10, "b")
    for i = self.first, self.no do s = s + self.score[p][i]; par = par + HOLES[i][2] end
    for i = a, z do local v = self.score[p][i]; if v then U.text(gc, v, 90 + (i - a) * 18.5, y, v < HOLES[i][2] and C.good or v > HOLES[i][2] and C.bad or C.text, 10, "b", 0) end end
    U.text(gc, s .. " (" .. (s == par and "E" or string.format("%+d", s - par)) .. ")", 308, y, C.acc, 10, "b", 1)
  end
  if self.no == self.last and NP > 1 then local w, lo = 1, 1e9; for p = 1, NP do local s = 0; for i = self.first, self.last do s = s + self.score[p][i] end if s < lo then lo = s; w = p end end U.text(gc, names[w] .. " wins!", W / 2, 178, C.acc, 12, "b", 0) end
  U.footer(gc, self.no < self.last and "enter: next hole   esc: leave" or "enter: finish")
end
function U.start()
  U.go(U.menu("Putt", function()
    local r = { { text = "Players", right = "< " .. N .. " >", sub = "left/right to change", side = function(d) N = U.clamp(N + d, 1, 4) end }, { text = "Full round", sub = best.full and "All 18 holes. Best: " .. best.full or "All 18 holes", act = function() start(1, 18) end }, { text = "Front nine", act = function() start(1, 9) end }, { text = "Back nine", act = function() start(10, 18) end } }
    r[#r + 1] = { text = "Practice one hole", act = function() U.go(U.menu("Practice", function() local q = {}; for i, h in ipairs(HOLES) do q[i] = { text = i .. "  " .. h[1], right = "Par " .. h[2], act = function() start(i, i, 1) end } end return q end)) end }
    if N > 1 then r[#r + 1] = { text = "NAMES", head = true }; for i = 1, N do r[#r + 1] = { text = names[i], dot = BALL[i], act = function() U.ask("Name", "", function(t) names[i] = t:sub(1, 9) end) end } end end
    return r
  end))
end
U.putt = { holes = HOLES, step = step, movers = movers, G = G, MAXV = MAXV }
-- used by the tests: can this hole be finished? plays random putts and keeps the ones that get closer
function U.putt.solve(i, tries)
  local h = HOLES[i]; local pos = { { h[3][1], h[3][2], 0 } }
  for depth = 1, h[2] + 1 do
    local new = {}
    for _ = 1, tries do
      local p = pos[math.random(#pos)]; local a, v = math.random() * 2 * math.pi, (0.1 + 0.9 * math.random()) * MAXV; local b = { x = p[1], y = p[2], vx = math.cos(a) * v, vy = math.sin(a) * v }; local t = math.random() * 9; local r
      for k = 1, 3000 do if k % 4 == 1 then b.mv = movers(h, t) end t = t + 1 / 180; r = step(h, b, t, 1 / 180); if r then break end end
      if not (b.x > 15 and b.x < 308 and b.y > 25 and b.y < 196) then return -1 end
      if r == "in" then return depth end
      if r == "stop" then new[#new + 1] = { b.x, b.y } end
    end
    if #new > 0 then table.sort(new, function(p, q) return (p[1] - h[4][1]) ^ 2 + (p[2] - h[4][2]) ^ 2 < (q[1] - h[4][1]) ^ 2 + (q[2] - h[4][2]) ^ 2 end); pos = {}; for k = 1, math.min(#new, 60) do pos[k] = new[k] end for k = 1, 40 do pos[#pos + 1] = new[math.random(#new)] end end
  end
  return 0
end
