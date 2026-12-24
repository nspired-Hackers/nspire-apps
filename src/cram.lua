-- Cram : flashcards. Cards you miss come back sooner; cards you know wait longer.
local C, W, H = U.C, U.W, U.H
C.bg = { 30, 34, 58 }; C.card = { 48, 54, 88 }; C.sel = { 72, 82, 128 }; C.line = { 102, 112, 160 }; C.dim = { 186, 194, 226 }; C.acc = { 124, 214, 255 }; C.accText = { 6, 34, 54 }
local function deck(name, s) local d = { name = name, c = {} }; for l in s:gmatch("[^;]+") do local a, b = l:match("^%s*(.-)%s*=%s*(.-)%s*$"); if a then d.c[#d.c + 1] = { a, b, 1 } end end return d end
local START = {
  { "Derivatives", "sin x = cos x; cos x = -sin x; tan x = sec^2 x; sec x = sec x tan x; csc x = -csc x cot x; cot x = -csc^2 x; e^x = e^x; a^x = a^x ln a; ln x = 1/x; log_a x = 1/(x ln a); arcsin x = 1/sqrt(1-x^2); arccos x = -1/sqrt(1-x^2); arctan x = 1/(1+x^2); sinh x = cosh x; cosh x = sinh x; x^n = n x^(n-1); sqrt x = 1/(2 sqrt x); f(g(x)) = f'(g(x)) g'(x); f g = f' g + f g'; f / g = (f' g - f g') / g^2" },
  { "Spanish: everyday", "house = casa; water = agua; friend = amigo; to eat = comer; to drink = beber; to go = ir; today = hoy; tomorrow = ma\195\177ana; yesterday = ayer; book = libro; school = escuela; street = calle; big = grande; small = peque\195\177o; always = siempre; never = nunca; why = por qu\195\169; because = porque; please = por favor; thank you = gracias; morning = la ma\195\177ana; night = noche; dog = perro; cat = gato" },
  { "Elements", "H = Hydrogen; He = Helium; Li = Lithium; Be = Beryllium; B = Boron; C = Carbon; N = Nitrogen; O = Oxygen; F = Fluorine; Ne = Neon; Na = Sodium; Mg = Magnesium; Al = Aluminum; Si = Silicon; P = Phosphorus; S = Sulfur; Cl = Chlorine; Ar = Argon; K = Potassium; Ca = Calcium; Fe = Iron; Cu = Copper; Zn = Zinc; Ag = Silver; Sn = Tin; Au = Gold; Hg = Mercury; Pb = Lead; U = Uranium; W = Tungsten" },
  { "World capitals", "France = Paris; Japan = Tokyo; Australia = Canberra; Canada = Ottawa; Brazil = Brasilia; Egypt = Cairo; Turkey = Ankara; Kenya = Nairobi; Norway = Oslo; Peru = Lima; India = New Delhi; Thailand = Bangkok; New Zealand = Wellington; Switzerland = Bern; Morocco = Rabat; Vietnam = Hanoi; Portugal = Lisbon; Argentina = Buenos Aires; South Korea = Seoul; Iceland = Reykjavik; Finland = Helsinki; Cuba = Havana; Nigeria = Abuja; Poland = Warsaw" },
  { "Unit circle", "sin 0 = 0; sin 30 = 1/2; sin 45 = sqrt2/2; sin 60 = sqrt3/2; sin 90 = 1; cos 0 = 1; cos 30 = sqrt3/2; cos 45 = sqrt2/2; cos 60 = 1/2; cos 90 = 0; tan 0 = 0; tan 30 = sqrt3/3; tan 45 = 1; tan 60 = sqrt3; tan 90 = undefined; sin 180 = 0; cos 180 = -1; sin 270 = -1; cos 270 = 0; sin 120 = sqrt3/2; cos 120 = -1/2" } }
local S = U.load("cram", nil); if not S then S = { decks = {}, days = 0, seen = 0, right = 0 }; for _, s in ipairs(START) do S.decks[#S.decks + 1] = deck(s[1], s[2]) end end
local function keep() U.save("cram", S) end
local GAP = { 0, 2, 5, 9, 15 }                          -- cards to wait before a card in box 1 to 5 returns
local BOXC = { { 255, 120, 110 }, { 255, 178, 90 }, { 250, 222, 100 }, { 150, 220, 120 }, { 84, 200, 160 } }
local function known(d) local n = 0; for _, c in ipairs(d.c) do if c[3] >= 4 then n = n + 1 end end return n end

local function STUDY(d, mode, flip)
  local g = { title = d.name, live = true, n = 0, ok = 0, streak = 0, t = 0, wait = {} }
  local A, B = flip and 2 or 1, flip and 1 or 2
  g.right = function() return g.ok .. " / " .. g.n end
  g.hint = function() if g.show then return mode == "flip" and "right: knew it   left: missed it" or "enter: next card" end return mode == "flip" and "enter: turn it over   esc: stop" or mode == "pick" and "press 1 to 4   esc: stop" or "type it, then enter   esc: stop" end
  local function next_()
    -- lowest box first, but only once its waiting time is over
    local best, bi = 1e9
    for i, c in ipairs(d.c) do local w = (g.wait[i] or 0) - g.n; if w <= 0 and i ~= g.i then local s = c[3] + math.random() * 1.8 + (g.wait[i] and 0 or 0.4); if s < best then best, bi = s, i end end end
    if not bi then for i in ipairs(d.c) do local w = g.wait[i] or 0; if i ~= g.i and w < best then best, bi = w, i end end end
    g.i = bi or 1; g.show = false; g.text = ""; g.res = nil; g.t = 0
    if mode == "pick" then local o, used = { d.c[g.i][B] }, { [d.c[g.i][B]] = true }; local all = {}; for _, c in ipairs(d.c) do if not used[c[B]] then used[c[B]] = true; all[#all + 1] = c[B] end end U.shuffle(all); for k = 1, 3 do o[#o + 1] = all[k] end g.opt = U.shuffle(o) end
  end
  local function mark(good) local c = d.c[g.i]; g.n = g.n + 1; S.seen = S.seen + 1; if good then g.ok = g.ok + 1; S.right = S.right + 1; g.streak = g.streak + 1; c[3] = math.min(5, c[3] + 1) else g.streak = 0; c[3] = 1 end g.wait[g.i] = g.n + (good and GAP[c[3]] or 2); g.res = good; keep() end
  next_()
  local function plain(s) return (s:gsub("\195\177", "n"):gsub("\195\161", "a"):gsub("\195\169", "e"):gsub("\195\173", "i"):gsub("\195\179", "o"):gsub("\195\186", "u"):lower():gsub("(%a)%-(%a)", "%1%2"):gsub("[%s%.,']", "")) end
  function g:enter()
    if self.show then if mode ~= "flip" then next_() end return end
    if mode == "flip" then self.show = true; self.t = 0 elseif mode == "type" and self.text ~= "" then self.show = true; self.t = 0; mark(plain(self.text) == plain(d.c[self.i][B])) elseif mode == "pick" and self.sel then self:char(tostring(self.sel)) end
  end
  function g:arrow(k) if mode == "flip" then if self.show and (k == "left" or k == "right") then mark(k == "right"); next_() elseif not self.show then self:enter() end elseif mode == "pick" and not self.show then self.sel = U.clamp((self.sel or 0) + ((k == "down" or k == "right") and 1 or -1), 1, #self.opt) end end
  function g:char(c) if mode == "pick" and not self.show and tonumber(c) and self.opt[tonumber(c)] then self.pick = tonumber(c); self.sel = nil; self.show = true; mark(self.opt[self.pick] == d.c[self.i][B]) elseif mode == "type" and not self.show then self.text = self.text .. c elseif mode == "flip" and self.show and (c == "1" or c == "2") then self:arrow(c == "2" and "right" or "left") end end
  function g:del() self.text = self.text:sub(1, -2) end
  function g:click(x, y) if mode == "pick" and not self.show then local k = math.floor((y - 98) / 24) + 1; self:char(tostring(k)) elseif mode == "flip" and self.show then self:arrow(x > W / 2 and "right" or "left") else self:enter() end end
  function g:esc() S.days = S.days + 1; keep(); U.back(); if self.n > 0 then U.toast(self.ok .. " of " .. self.n .. " right", "good") end end
  function g:tick(dt) self.t = self.t + dt end
  local function big(gc, s, y, w, c, room_) local z = #s < 14 and 24 or #s < 26 and 16 or 12; gc:setFont("sansserif", "b", z); local L = U.wrap(gc, s, w); local h = #L * (z + 6); U.para(gc, s, W / 2 - w / 2, y + (room_ - h) / 2, w, c, z, "b", 0, z + 6) end
  function g:paint(gc)
    local c = d.c[self.i]; for i = 1, 5 do U.box(gc, 124 + i * 12, 25, 10, 5, 2, i <= c[3] and BOXC[c[3]] or C.card) end
    if self.streak > 2 then U.text(gc, self.streak .. " in a row", 310, 22, C.acc, 9, "b", 1) end
    if mode == "flip" then
      local k = math.min(1, self.t / 0.22); local sq = self.show and k < 1 and math.abs(math.cos(k * math.pi)) or 1; local back = self.show and k > 0.5; local w = 262 * math.max(0.04, sq)
      U.box(gc, 159 - w / 2 + 3, 41, w, 130, 12, { 18, 20, 38 }); U.box(gc, 159 - w / 2, 37, w, 130, 12, back and { 210, 238, 255 } or { 250, 248, 240 })
      if sq > 0.6 then big(gc, c[back and B or A], 40, 236, { 30, 34, 58 }, 122); if back then U.text(gc, c[A], 159, 44, { 110, 130, 160 }, 9, "r", 0) end end
      if self.show then U.text(gc, "< missed it", 20, 176, C.bad, 11, "b"); U.text(gc, "knew it >", 298, 176, C.good, 11, "b", 1) end
    else
      U.box(gc, 28, 34, 262, 58, 10, { 250, 248, 240 }); big(gc, c[A], 34, 240, { 30, 34, 58 }, 56)
      if mode == "pick" then for i, o in ipairs(self.opt) do local y = 98 + (i - 1) * 24; local good = self.show and o == c[B]; local bad = self.show and i == self.pick and not good; U.box(gc, 28, y, 262, 21, 6, good and C.good or bad and C.bad or self.sel == i and C.sel or C.card); local ink = (good or bad) and { 20, 24, 40 } or C.text; U.text(gc, i, 40, y + 2, ink, 11, "b"); gc:setFont("sansserif", "r", 11); U.text(gc, U.fit(gc, o, 220), 60, y + 2, ink, 11) end
      else U.box(gc, 28, 104, 262, 30, 8, self.show and (self.res and C.good or C.bad) or C.card); U.text(gc, self.text .. (self.show and "" or math.floor(U.now() / 450) % 2 == 0 and "|" or ""), 159, 109, self.show and { 20, 24, 40 } or C.text, 12, "b", 0); if self.show then U.text(gc, self.res and "Right!" or "Answer:", 159, 142, self.res and C.good or C.dim, 10, "b", 0); if not self.res then gc:setFont("sansserif", "b", 16); U.text(gc, U.fit(gc, c[B], 290), 159, 158, C.text, 16, "b", 0) end end end
    end
  end
  function g.answer() for i, o in ipairs(g.opt) do if o == d.c[g.i][B] then return i end end end   -- used by the tests
  U.cramNow = g; return g
end
local function parse(t, d) local n = 0; for l in (t .. "\n"):gmatch("(.-)[\r\n;]+") do local a, b = l:match("^%s*(.-)%s*=%s*(.-)%s*$"); if not a then a, b = l:match("^%s*(.-)%s*\t%s*(.-)%s*$") end if a and a ~= "" and b ~= "" then d.c[#d.c + 1] = { a, b, 1 }; n = n + 1 end end return n end
U.cramParse = parse
-- front, then back, then the next card, until esc
local function ADD(d, n)
  n = n or 0
  U.ask("Card " .. n + 1 .. ": front", "", function(a)
    U.ask("Card " .. n + 1 .. ": back", "", function(b) d.c[#d.c + 1] = { a, b, 1 }; keep(); U.toast("Added. esc when you are done", "good"); ADD(d, n + 1) end, "Front: " .. a)
  end, "Type the front, press enter, then type the back. Long list? Write lines of  front = back  on a Notes page, copy them, and press ctrl + V in the Cards screen.")
end
local function EDIT(d)
  local m; m = U.menu(d.name, function()
    local r = { { text = "Add cards", right = "+", act = function() ADD(d) end },
      { text = "Rename the deck", act = function() U.ask("Deck name", d.name, function(t) d.name = t; m.title = t; keep() end) end }, { text = "Start over", sub = "Forget which cards you know", act = function() for _, c in ipairs(d.c) do c[3] = 1 end keep(); U.toast("All cards are new again") end },
      { text = "Delete the deck", act = function() U.yes("Delete " .. d.name .. "?", "This cannot be undone", function() for i, q in ipairs(S.decks) do if q == d then table.remove(S.decks, i) end end keep(); U.home() end) end }, { text = #d.c .. " CARDS. ENTER TO CHANGE ONE", head = true } }
    for i, c in ipairs(d.c) do r[#r + 1] = { text = c[1], sub = c[2], dot = BOXC[c[3]], act = function() U.go(U.menu("Card", { { text = "Change it", act = function() U.back(); U.ask("Front of the card", c[1], function(a) U.ask("Back of the card", c[2], function(b) c[1], c[2] = a, b; keep() end, a) end) end }, { text = "Remove it", act = function() table.remove(d.c, i); keep(); U.back() end } })) end } end
    return r
  end)
  function m:paste(t) local n = parse(t, d); keep(); U.toast(n > 0 and n .. " cards pasted" or "No front = back lines found", n > 0 and "good" or "bad") end
  return m
end
local function DECK(d)
  local flip = false
  local function go(mode, least) return function() if #d.c < least then U.toast("Add at least " .. least .. " cards first", "bad") else U.go(STUDY(d, mode, flip)) end end end
  return U.menu(d.name, function() local b = { 0, 0, 0, 0, 0 }; for _, c in ipairs(d.c) do b[c[3]] = b[c[3]] + 1 end
    return { { text = "Flip", sub = "See it, think it, turn it over", act = go("flip", 2) }, { text = "Multiple choice", sub = "Pick 1 of 4", act = go("pick", 4) }, { text = "Type it", sub = "The hard way, and the best one", act = go("type", 2) }, { text = "Ask me", right = flip and "back first" or "front first", side = function() flip = not flip end }, { text = "Cards", sub = "Add, change, paste or delete", right = #d.c, act = function() U.go(EDIT(d)) end }, { text = "NEW " .. b[1] .. "     LEARNING " .. b[2] + b[3] .. "     KNOWN " .. b[4] + b[5], head = true } } end)
end
function U.start()
  U.go(U.menu("Cram", function()
    local r = {}; for _, d in ipairs(S.decks) do r[#r + 1] = { text = d.name, sub = known(d) .. " of " .. #d.c .. " known", right = #d.c > 0 and math.floor(known(d) / #d.c * 100) .. "%" or "empty", rc = #d.c > 0 and known(d) == #d.c and C.good or C.acc, act = function() U.go(DECK(d)) end } end
    r[#r + 1] = { text = "New deck", right = "+", act = function() U.ask("Deck name", "", function(t) local d = { name = t, c = {} }; S.decks[#S.decks + 1] = d; keep(); U.go(EDIT(d)) end) end }
    return r
  end, { right = function() return S.seen > 0 and math.floor(S.right / S.seen * 100) .. "% right" or nil end, hint = "arrows: move   enter: open   your cards save with the document" }))
end
