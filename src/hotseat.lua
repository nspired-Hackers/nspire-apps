-- Hot Seat : five two player games on one calculator.
local C, W, H = U.C, U.W, U.H
C.bg = { 28, 28, 38 }; C.card = { 46, 46, 62 }; C.sel = { 72, 72, 98 }; C.line = { 96, 96, 124 }; C.dim = { 188, 188, 206 }; C.acc = { 255, 206, 84 }; C.accText = { 44, 32, 0 }
local P = { { 255, 104, 104 }, { 84, 170, 255 } }
local S = U.load("hot", { names = { "Red", "Blue" }, wins = { 0, 0 } })
local function won(p, g) if p > 0 then S.wins[p] = S.wins[p] + 1; U.save("hot", S) end U.go(g) end
local function OVER(p, again)
  local o = { live = true, t = 0, hint = "enter: play again   esc: games" }
  function o:tick(dt) self.t = self.t + dt end
  function o:enter() U.back(); U.swap(again()) end
  function o:esc() U.back(); U.back() end
  function o:paint(gc)
    if p > 0 then for i = 0, 26 do U.rect(gc, (i * 47 + self.t * 24) % W, (i * 61 + self.t * 90) % 200, 5, 5, ({ P[p], C.acc, { 255, 255, 255 } })[i % 3 + 1]) end end
    U.text(gc, p == 0 and "It's a draw!" or S.names[p] .. " wins!", W / 2, 60, p == 0 and C.text or P[p], 24, "b", 0)
    U.box(gc, 60, 112, 198, 44, 10, C.card); for i = 1, 2 do U.text(gc, S.names[i], 60 + i * 66, 116, P[i], 10, "b", 0); U.text(gc, S.wins[i], 60 + i * 66, 130, C.text, 16, "b", 0) end
  end
  return o
end
local function strip(gc, turn, l, r)
  U.rect(gc, 0, 0, W, 22, C.card); for i = 1, 2 do local x = i == 1 and 4 or 164; if turn == i then U.box(gc, x, 2, 150, 18, 6, P[i]) end U.text(gc, S.names[i], i == 1 and 14 or 304, 3, turn == i and { 20, 20, 30 } or P[i], 11, "b", i == 2 and 1 or nil); U.text(gc, i == 1 and l or r, i == 1 and 144 or 174, 3, turn == i and { 20, 20, 30 } or C.text, 11, "b", i == 1 and 1 or nil) end
end
local function leave() U.yes("Leave this game?", "Nobody gets the win", function() U.back() end) end

-- ---- Dots and Boxes ----
local NX, NY = 7, 4
local function DOTS()
  local g = { turn = 1, s = { 0, 0 }, L = {}, box = {}, cx = 1, cy = 0, live = true, hint = "arrows: pick a line   enter: draw it   close a box to go again", esc = leave }
  -- lines sit on a grid of 2*NX+1 by 2*NY+1 half steps: one odd and one even part
  local X, Y = function(i) return 40 + i * 17 end, function(j) return 36 + j * 18.5 end
  function g:arrow(k)
    local dx, dy = k == "left" and -1 or k == "right" and 1 or 0, k == "up" and -1 or k == "down" and 1 or 0; local x, y = self.cx + dx * 2, self.cy + dy * 2
    if x < 0 or x > 2 * NX or y < 0 or y > 2 * NY then x, y = self.cx + dx, self.cy + dy; if dx ~= 0 then y = y + (y < 2 * NY and 1 or -1) else x = x + (x < 2 * NX and 1 or -1) end elseif (dx ~= 0 and self.cy % 2 == 1) or (dy ~= 0 and self.cx % 2 == 1) then x, y = self.cx + dx, self.cy + dy; if dx ~= 0 then y = y + (y > 0 and -1 or 1) else x = x + (x > 0 and -1 or 1) end end
    if x >= 0 and x <= 2 * NX and y >= 0 and y <= 2 * NY then self.cx, self.cy = x, y end
  end
  function g:play(x, y)
    if (x + y) % 2 == 0 or self.L[x .. "," .. y] then U.toast("Pick a free line", "bad") return end
    self.L[x .. "," .. y] = self.turn; local got = 0
    for _, b in ipairs(y % 2 == 0 and { { x, y - 1 }, { x, y + 1 } } or { { x - 1, y }, { x + 1, y } }) do local a, c = b[1], b[2]; if a > 0 and a < 2 * NX and c > 0 and c < 2 * NY and self.L[a .. "," .. c - 1] and self.L[a .. "," .. c + 1] and self.L[a - 1 .. "," .. c] and self.L[a + 1 .. "," .. c] then self.box[a .. "," .. c] = self.turn; got = got + 1 end end
    self.s[self.turn] = self.s[self.turn] + got
    if self.s[1] + self.s[2] == NX * NY then won(self.s[1] > self.s[2] and 1 or self.s[2] > self.s[1] and 2 or 0, OVER(self.s[1] > self.s[2] and 1 or self.s[2] > self.s[1] and 2 or 0, DOTS)) elseif got == 0 then self.turn = 3 - self.turn else U.toast("Box! Go again", "good") end
  end
  function g:enter() self:play(self.cx, self.cy) end
  function g:move(mx, my) local b, bx, by = 1e9; for x = 0, 2 * NX do for y = 0, 2 * NY do if (x + y) % 2 == 1 then local d = (X(x) - mx) ^ 2 + (Y(y) - my) ^ 2; if d < b then b, bx, by = d, x, y end end end end self.cx, self.cy = bx, by end
  function g:click(mx, my) self:move(mx, my); self:enter() end
  function g:paint(gc)
    strip(gc, self.turn, self.s[1], self.s[2])
    for k, p in pairs(self.box) do local a, c = k:match("(%d+),(%d+)"); U.box(gc, X(a - 1) + 4, Y(c - 1) + 4, 26, 29, 5, U.mix(P[p], C.bg, 0.45)) end
    for x = 0, 2 * NX do for y = 0, 2 * NY do if (x + y) % 2 == 1 then local p = self.L[x .. "," .. y]; local h = y % 2 == 0; local cur = x == self.cx and y == self.cy; local c = p and P[p] or cur and U.mix(P[self.turn], { 255, 255, 255 }, math.floor(U.now() / 300) % 2 * 0.5) or { 44, 44, 58 }; local th = (p or cur) and 5 or 2; if h then U.rect(gc, X(x - 1) + 3, Y(y) - th / 2, 28, th, c) else U.rect(gc, X(x) - th / 2, Y(y - 1) + 3, th, 31, c) end end end end
    for x = 0, NX do for y = 0, NY do U.disc(gc, X(2 * x), Y(2 * y), 3.4, { 240, 240, 250 }) end end
  end
  return g
end

-- ---- Checkers ----
local function CHECK()
  local g = { turn = 1, quiet = 0, b = {}, cx = 1, cy = 6, live = true, hint = "enter: pick up, then put down   jumps are a must", esc = leave }; local B = g.b
  for y = 1, 8 do B[y] = {}; for x = 1, 8 do B[y][x] = (x + y) % 2 == 1 and (y <= 3 and 2 or y >= 6 and 1) or 0 end end
  local function at(x, y) return B[y] and B[y][x] end
  local function side(v) return v == 0 and 0 or (v - 1) % 2 + 1 end
  local function steps(x, y, jump)
    local v, r = at(x, y), {}; local p = side(v); if p == 0 then return r end
    for _, dy in ipairs(v > 2 and { -1, 1 } or { p == 1 and -1 or 1 }) do for _, dx in ipairs({ -1, 1 }) do
      if jump then local m, t = at(x + dx, y + dy), at(x + 2 * dx, y + 2 * dy); if m and t == 0 and side(m) == 3 - p then r[#r + 1] = { x + 2 * dx, y + 2 * dy, x + dx, y + dy } end
      elseif at(x + dx, y + dy) == 0 then r[#r + 1] = { x + dx, y + dy } end end end
    return r
  end
  function g:moves(x, y) local any; for j = 1, 8 do for i = 1, 8 do if side(at(i, j)) == self.turn and #steps(i, j, true) > 0 then any = true end end end return steps(x, y, any), any end
  local function count(p) local n, can = 0, false; for j = 1, 8 do for i = 1, 8 do if side(at(i, j)) == p then n = n + 1; if #steps(i, j) + #steps(i, j, true) > 0 then can = true end end end end return n, can end
  function g:enter()
    local x, y = self.cx, self.cy
    if self.pick then
      for _, m in ipairs(self.pick.m) do if m[1] == x and m[2] == y then
        local v = at(self.pick.x, self.pick.y); B[self.pick.y][self.pick.x] = 0; if m[3] then B[m[4]][m[3]] = 0 end self.quiet = (m[3] or v <= 2) and 0 or self.quiet + 1
        local king = v <= 2 and (y == 1 or y == 8); if king then v = v + 2 end B[y][x] = v
        local more = m[3] and not king and steps(x, y, true) or {}
        if #more > 0 then self.pick = { x = x, y = y, m = more, lock = true }; U.toast("Jump again!", "good") else self.pick = nil; self.turn = 3 - self.turn; local n, can = count(self.turn); if n == 0 or not can then won(3 - self.turn, OVER(3 - self.turn, CHECK)) elseif self.quiet >= 50 then won(0, OVER(0, CHECK)) end end
        return end end
      if not self.pick.lock then self.pick = nil end if at(x, y) and side(at(x, y)) ~= self.turn then return end
    end
    if self.pick then return end
    if side(at(x, y)) ~= self.turn then U.toast("Pick one of your own", "bad") return end
    local m, must = self:moves(x, y); if #m == 0 then U.toast(must and "You have to jump" or "That one is stuck", "bad") else self.pick = { x = x, y = y, m = m } end
  end
  function g:arrow(k) if k == "left" then self.cx = math.max(1, self.cx - 1) elseif k == "right" then self.cx = math.min(8, self.cx + 1) elseif k == "up" then self.cy = math.max(1, self.cy - 1) else self.cy = math.min(8, self.cy + 1) end end
  function g:click(x, y) local a, b = math.floor((x - 73) / 21.5) + 1, math.floor((y - 24) / 21.5) + 1; if a >= 1 and a <= 8 and b >= 1 and b <= 8 then self.cx, self.cy = a, b; self:enter() end end
  function g:paint(gc)
    local a, b = count(1), count(2); strip(gc, self.turn, a, b); U.rect(gc, 70, 23, 178, 175, { 80, 54, 38 })
    for y = 1, 8 do for x = 1, 8 do local px, py = 73 + (x - 1) * 21.5, 24 + (y - 1) * 21.5; U.rect(gc, px, py, 21.5, 21.5, (x + y) % 2 == 0 and { 236, 214, 180 } or { 134, 92, 64 }); local v = at(x, y)
      if v > 0 then local c = P[side(v)]; U.disc(gc, px + 10.7, py + 11.7, 8.4, U.mix(c, { 0, 0, 0 }, 0.45)); U.disc(gc, px + 10.7, py + 10.2, 8.4, c); U.ring(gc, px + 10.7, py + 10.2, 5, U.mix(c, { 255, 255, 255 }, 0.4)); if v > 2 then U.text(gc, "K", px + 10.7, py + 1.5, { 255, 255, 255 }, 10, "b", 0) end end end end
    if self.pick then U.col(gc, C.acc); gc:setPen("medium", "smooth"); gc:drawRect(73 + (self.pick.x - 1) * 21.5, 24 + (self.pick.y - 1) * 21.5, 21, 21); gc:setPen("thin", "smooth"); for _, m in ipairs(self.pick.m) do U.disc(gc, 73 + (m[1] - 0.5) * 21.5, 24 + (m[2] - 0.5) * 21.5, 4, C.acc) end end
    U.col(gc, P[self.turn]); gc:setPen("medium", "smooth"); gc:drawRect(73 + (self.cx - 1) * 21.5 + 1, 24 + (self.cy - 1) * 21.5 + 1, 19, 19); gc:setPen("thin", "smooth")
  end
  U.checkers = g; return g
end

-- ---- Mancala: pits 1 to 6 are red (bottom, left to right), 7 is red's store, 8 to 13 are blue, 14 is blue's ----
local function MANC()
  local g = { turn = 1, p = {}, sel = 1, live = true, hint = "left/right: pick a pit   enter: sow   end in your store to go again", esc = leave, q = nil }
  for i = 1, 14 do g.p[i] = i % 7 == 0 and 0 or 4 end
  local function idx(t, k) return t == 1 and k or 14 - k end
  function g:arrow(k) if k == "left" then self.sel = (self.sel - 2) % 6 + 1 elseif k == "right" then self.sel = self.sel % 6 + 1 end end
  function g:enter()
    if self.q then return end local i = idx(self.turn, self.sel); local n = self.p[i]; if n == 0 then U.toast("That pit is empty", "bad") return end
    self.p[i] = 0; self.q = { n = n, at = i, t = 0 }
  end
  function g:click(x, y) local k = math.floor((x - 57) / 34) + 1; if k >= 1 and k <= 6 then self.sel = k; self:enter() end end
  function g:tick(dt)
    local q = self.q; if not q then return end q.t = q.t + dt; if q.t < 0.2 then return end q.t = 0
    if q.n > 0 then repeat q.at = q.at % 14 + 1 until q.at ~= (self.turn == 1 and 14 or 7); self.p[q.at] = self.p[q.at] + 1; q.n = q.n - 1; self.hot = q.at return end
    local t, at = self.turn, q.at; self.q = nil; local mine = t == 1 and at <= 6 or t == 2 and at >= 8 and at <= 13
    if mine and self.p[at] == 1 and self.p[14 - at] > 0 then local s = t * 7; self.p[s] = self.p[s] + self.p[14 - at] + 1; U.toast("Captured " .. self.p[14 - at] + 1 .. "!", "good"); self.p[14 - at], self.p[at] = 0, 0 end
    local a, b = 0, 0; for i = 1, 6 do a = a + self.p[i]; b = b + self.p[7 + i] end
    if a == 0 or b == 0 then self.p[7] = self.p[7] + a; self.p[14] = self.p[14] + b; for i = 1, 6 do self.p[i], self.p[7 + i] = 0, 0 end local w = self.p[7] > self.p[14] and 1 or self.p[14] > self.p[7] and 2 or 0; won(w, OVER(w, MANC)) return end
    if at == t * 7 then U.toast("Go again!", "good") else self.turn = 3 - t end
  end
  local SEED = { { 250, 214, 110 }, { 240, 130, 110 }, { 130, 200, 240 }, { 160, 220, 140 } }
  function g:paint(gc)
    strip(gc, self.turn, self.p[7], self.p[14]); U.box(gc, 6, 44, 306, 128, 26, { 96, 62, 40 }); U.box(gc, 6, 40, 306, 126, 26, { 164, 112, 72 })
    local function pit(i, x, y, rx, ry, me) local on_ = self.hot == i and self.q; U.oval(gc, x, y, rx + 2, ry + 2, me and P[self.turn] or { 124, 80, 50 }); U.oval(gc, x, y, rx, ry, on_ and { 150, 104, 66 } or { 108, 70, 44 }); local n = self.p[i]; for k = 1, math.min(n, 14) do local a, d = k * 2.4, math.sqrt(k / 14) * 0.74; U.disc(gc, x + math.cos(a) * rx * d, y + math.sin(a) * ry * d, 3.4, SEED[k % 4 + 1]) end end
    for k = 1, 6 do local x = 74 + (k - 1) * 34; pit(14 - k, x, 74, 14, 20, self.turn == 2 and self.sel == k); pit(k, x, 132, 14, 20, self.turn == 1 and self.sel == k); U.text(gc, self.p[14 - k], x, 40, P[2], 9, "b", 0); U.text(gc, self.p[k], x, 152, P[1], 9, "b", 0) end
    pit(14, 32, 103, 15, 46); pit(7, 286, 103, 15, 46); U.text(gc, self.p[14], 32, 172, P[2], 11, "b", 0); U.text(gc, self.p[7], 286, 172, P[1], 11, "b", 0)
    U.text(gc, S.names[self.turn] .. ": " .. (self.turn == 1 and "bottom row, store on the right" or "top row, store on the left"), W / 2, 24, C.dim, 9, "r", 0)
  end
  return g
end

-- ---- Hidden fleet ----
local function PASS(p, msg, go) local s = { hint = "enter when you are ready" }; function s:enter() U.swap(go()) end function s:esc() leave() end function s:paint(gc) U.box(gc, 34, 50, 250, 104, 14, P[p]); U.text(gc, "Pass it to " .. S.names[p], W / 2, 70, { 20, 20, 30 }, 16, "b", 0); U.para(gc, msg, 50, 102, 218, { 40, 40, 54 }, 11, "r", 0) end return s end
local SHIP = { 4, 3, 3, 2 }
local function SHIPS()
  local F = { {}, {} }; local Z = 8; local function key(x, y) return y * 10 + x end
  for p = 1, 2 do F[p].s = {}; F[p].shot = {}; F[p].left = 12 end
  local function cells(x, y, n, d) local r = {}; for i = 0, n - 1 do r[#r + 1] = { x + (d == 0 and i or 0), y + (d == 1 and i or 0) } end return r end
  local function fits(p, x, y, n, d) for _, c in ipairs(cells(x, y, n, d)) do if c[1] > Z or c[2] > Z or F[p].s[key(c[1], c[2])] then return false end end return true end
  local function grid(gc, ox, oy, s, p, show, cx, cy) U.rect(gc, ox - 2, oy - 2, Z * s + 3, Z * s + 3, { 70, 130, 180 }); for y = 1, Z do for x = 1, Z do local a, b, k = ox + (x - 1) * s, oy + (y - 1) * s, key(x, y); U.rect(gc, a, b, s - 1, s - 1, (show and F[p].s[k]) and { 170, 176, 190 } or { 30, 66, 104 }); if F[p].shot[k] then if F[p].s[k] then U.disc(gc, a + s / 2, b + s / 2, s * 0.34, { 255, 90, 70 }); U.disc(gc, a + s / 2, b + s / 2, s * 0.17, { 255, 210, 90 }) else U.disc(gc, a + s / 2, b + s / 2, s * 0.16, { 220, 236, 250 }) end end if x == cx and y == cy then U.col(gc, C.acc); gc:setPen("medium", "smooth"); gc:drawRect(a, b, s - 2, s - 2); gc:setPen("thin", "smooth") end end end end
  local PLACE, FIRE
  function PLACE(p)
    local g = { i = 1, x = 1, y = 1, d = 0, live = true, hint = "arrows: move   tab: turn it   enter: place   r: place all for me", esc = leave }
    local function done() if p == 1 then U.swap(PASS(2, "Hide your four ships. No peeking, " .. S.names[1] .. "!", function() return PLACE(2) end)) else U.swap(PASS(1, "Both fleets are hidden. You shoot first.", function() return FIRE(1) end)) end end
    function g:arrow(k) if k == "left" then self.x = math.max(1, self.x - 1) elseif k == "right" then self.x = self.x + 1 elseif k == "up" then self.y = math.max(1, self.y - 1) else self.y = self.y + 1 end self:fix() end
    function g:fix() local n = SHIP[self.i] - 1; self.x = math.min(self.x, Z - (self.d == 0 and n or 0)); self.y = math.min(self.y, Z - (self.d == 1 and n or 0)) end
    function g:tab() self.d = 1 - self.d; self:fix() end
    function g:put() for _, c in ipairs(cells(self.x, self.y, SHIP[self.i], self.d)) do F[p].s[key(c[1], c[2])] = self.i end self.i = self.i + 1; if self.i > #SHIP then done() else self:fix() end end
    function g:enter() if fits(p, self.x, self.y, SHIP[self.i], self.d) then self:put() else U.toast("Ships cannot overlap", "bad") end end
    function g:char(c) if c:lower() == "r" then while self.i <= #SHIP do self.d = U.rnd(0, 1); self.x, self.y = U.rnd(1, Z), U.rnd(1, Z); if fits(p, self.x, self.y, SHIP[self.i], self.d) then self:put() end end end end
    function g:paint(gc) strip(gc, p, "", ""); grid(gc, 20, 30, 20, p, true); if self.i <= #SHIP then local ok = fits(p, self.x, self.y, SHIP[self.i], self.d); for _, c in ipairs(cells(self.x, self.y, SHIP[self.i], self.d)) do U.rect(gc, 20 + (c[1] - 1) * 20 + 2, 30 + (c[2] - 1) * 20 + 2, 15, 15, ok and C.good or C.bad) end end U.text(gc, "Hide your fleet", 252, 40, C.text, 12, "b", 0); for i, n in ipairs(SHIP) do for k = 1, n do U.rect(gc, 214 + k * 15, 66 + i * 18, 13, 11, i < self.i and { 70, 74, 90 } or P[p]) end end end
    return g
  end
  function FIRE(p)
    local e = 3 - p; local g = { x = 4, y = 4, live = true, hint = "arrows: aim   enter: fire", esc = leave }
    function g:arrow(k) if self.end_ then return end if k == "left" then self.x = math.max(1, self.x - 1) elseif k == "right" then self.x = math.min(Z, self.x + 1) elseif k == "up" then self.y = math.max(1, self.y - 1) else self.y = math.min(Z, self.y + 1) end end
    function g:click(x, y) local a, b = math.floor((x - 14) / 20) + 1, math.floor((y - 30) / 20) + 1; if a >= 1 and a <= Z and b >= 1 and b <= Z then self.x, self.y = a, b end self:enter() end
    function g:enter()
      if self.end_ then U.swap(PASS(e, "Your turn to shoot.", function() return FIRE(e) end)) return end
      local k = key(self.x, self.y); if F[e].shot[k] then U.toast("Already tried that", "bad") return end F[e].shot[k] = true; local s = F[e].s[k]
      if s then F[e].left = F[e].left - 1; local up = false; for q, v in pairs(F[e].s) do if v == s and not F[e].shot[q] then up = true end end self.say = up and "Hit! Shoot again" or "Sunk it! Shoot again"; if F[e].left == 0 then won(p, OVER(p, SHIPS)) end else self.say = "Miss"; self.end_ = true; self.hint = "enter: pass it over" end
    end
    function g:paint(gc) strip(gc, p, 12 - F[e].left .. "/12", 12 - F[p].left .. "/12"); if p == 2 then strip(gc, p, 12 - F[2].left .. "/12", 12 - F[1].left .. "/12") end grid(gc, 14, 30, 20, e, false, self.x, self.y); U.text(gc, "Your ships", 246, 28, C.dim, 9, "b", 0); grid(gc, 198, 44, 12, p, true); U.text(gc, self.say or "Fire!", 246, 156, self.end_ and C.dim or C.acc, 12, "b", 0) end
    return g
  end
  return PLACE(1)
end

-- ---- Quick Draw ----
local function DRAW()
  local g = { s = { 0, 0 }, st = "wait", t = 0, live = true, esc = leave, hint = "first to 5   red: tab   blue: del" }
  local function arm() g.st = "wait"; g.t = 0; g.goal = 1.6 + math.random() * 3.4; g.fake = math.random() < 0.35 and g.goal * (0.35 + math.random() * 0.4) or nil end arm()
  function g:hit(p)
    if self.st == "go" then self.ms = U.now() - self.at; self.win = p; self.s[p] = self.s[p] + 1; self.st = "done"; self.t = 0 elseif self.st == "wait" and self.t > 0.3 then self.win = 3 - p; self.s[3 - p] = self.s[3 - p] + 1; self.early = p; self.st = "done"; self.t = 0 end
  end
  function g:tab() self:hit(1) end function g:del() self:hit(2) end
  function g:enter() if self.st == "done" and self.t > 0.4 then if self.s[1] >= 5 or self.s[2] >= 5 then won(self.win, OVER(self.win, DRAW)) else self.early = nil; arm() end end end
  function g:tick(dt) self.t = self.t + dt; if self.st == "wait" and self.t >= self.goal then self.st = "go"; self.at = U.now() end end
  function g:paint(gc)
    local fake = self.st == "wait" and self.fake and self.t > self.fake and self.t < self.fake + 0.45; local c = self.st == "go" and { 70, 200, 110 } or fake and { 250, 190, 60 } or self.st == "wait" and { 120, 40, 50 } or C.bg
    U.rect(gc, 0, 22, W, 176, c); strip(gc, self.st == "done" and self.win or 0, self.s[1], self.s[2])
    for i = 1, 2 do local x = i == 1 and 58 or 260; U.disc(gc, x, 116, 40, P[i]); U.disc(gc, x, 113, 36, U.mix(P[i], { 255, 255, 255 }, 0.2)); U.text(gc, i == 1 and "tab" or "del", x, 101, { 20, 20, 30 }, 16, "b", 0) end
    U.text(gc, self.st == "go" and "NOW!" or fake and "Not yet" or self.st == "wait" and "Wait..." or S.names[self.win], W / 2, 60, { 255, 255, 255 }, 24, "b", 0)
    if self.st == "done" then U.text(gc, self.early and S.names[self.early] .. " jumped early" or self.ms .. " ms", W / 2, 158, C.acc, 12, "b", 0); U.text(gc, "enter: next", W / 2, 176, C.dim, 10, "r", 0) else U.text(gc, "Hit your key when it turns green", W / 2, 166, { 255, 255, 255 }, 11, "r", 0) end
  end
  return g
end
function U.start()
  U.go(U.menu("Hot Seat", function() return { { text = "Dots and Boxes", sub = "Close the most boxes", act = function() U.go(DOTS()) end }, { text = "Checkers", sub = "Jump everything", act = function() U.go(CHECK()) end }, { text = "Mancala", sub = "Sow, capture, repeat", act = function() U.go(MANC()) end },
    { text = "Hidden Fleet", sub = "Sink the ships you cannot see", act = function() U.go(SHIPS()) end }, { text = "Quick Draw", sub = "Fastest thumb wins", act = function() U.go(DRAW()) end }, { text = "PLAYERS", head = true },
    { text = S.names[1], dot = P[1], right = S.wins[1] .. " wins", act = function() U.ask("Name", "", function(t) S.names[1] = t:sub(1, 10); U.save("hot", S) end) end }, { text = S.names[2], dot = P[2], right = S.wins[2] .. " wins", act = function() U.ask("Name", "", function(t) S.names[2] = t:sub(1, 10); U.save("hot", S) end) end },
    { text = "Reset the score", act = function() S.wins = { 0, 0 }; U.save("hot", S) end } } end, { right = "Pass and play" }))
end
U.hot = { DOTS = DOTS, CHECK = CHECK, MANC = MANC, SHIPS = SHIPS, DRAW = DRAW }
