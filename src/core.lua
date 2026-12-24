-- core.lua : the small toolkit every app in this repo shares.
-- Screens, menus, text entry, saving. Plain Lua for the TI-Nspire CX: no Ndless, no extra hardware.
--
-- A screen is a table. All parts are optional:
--   title, hint, live (repaint every tick), paint(gc), tick(dt), enter(), esc(), tab(), del(),
--   arrow(k), char(c), move(x, y), click(x, y), open()
-- U.go(screen) opens one on top, U.back() returns, U.swap(screen) replaces.
U = { W = 318, H = 212, TOP = 22, BOT = 198 }
do
local W, H = U.W, U.H
local stack, dirty, last = {}, true, 0
local toast
U.C = { bg = { 18, 22, 26 }, card = { 36, 43, 49 }, sel = { 58, 70, 80 }, line = { 78, 92, 102 }, text = { 245, 248, 248 },
        dim = { 168, 180, 188 }, acc = { 247, 147, 30 }, accText = { 30, 17, 0 }, good = { 95, 208, 138 }, bad = { 255, 110, 96 } }
local C = U.C

function U.now() return timer.getMilliSecCounter() end
function U.redraw() dirty = true; platform.window:invalidate() end
function U.clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
function U.round(v, n) local p = 10 ^ (n or 0); return math.floor(v * p + 0.5) / p end
function U.rnd(a, b) return math.random(a, b) end
function U.shuffle(t) for i = #t, 2, -1 do local j = math.random(i); t[i], t[j] = t[j], t[i] end return t end

-- ---- saving: tables are kept as text in the document ----
local function pack(v)
  local t = type(v)
  if t == "string" then return string.format("%q", v):gsub("\n", "n")
  elseif t == "number" or t == "boolean" then return tostring(v)
  elseif t == "table" then
    local o = {}
    for k, x in pairs(v) do o[#o + 1] = "[" .. (type(k) == "string" and string.format("%q", k) or tostring(k)) .. "]=" .. pack(x) end
    return "{" .. table.concat(o, ",") .. "}"
  end
  return "nil"
end
function U.save(key, v) pcall(function() var.store("ot_" .. key, (pack(v))) end) end
function U.load(key, default)
  local ok, s = pcall(function() return var.recall("ot_" .. key) end)
  if ok and type(s) == "string" then
    local f = loadstring("return " .. s)
    if f then setfenv(f, {}); local good, v = pcall(f); if good and v ~= nil then return v end end
  end
  return default
end

-- ---- drawing ----
function U.col(gc, c) gc:setColorRGB(c[1], c[2], c[3]) end
function U.mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end
function U.rect(gc, x, y, w, h, c) U.col(gc, c); gc:fillRect(x, y, w, h) end
function U.disc(gc, x, y, r, c) U.col(gc, c); gc:fillArc(x - r, y - r, 2 * r, 2 * r, 0, 360) end
function U.oval(gc, x, y, rx, ry, c) U.col(gc, c); gc:fillArc(x - rx, y - ry, 2 * rx, 2 * ry, 0, 360) end
function U.ring(gc, x, y, r, c) U.col(gc, c); gc:drawArc(x - r, y - r, 2 * r, 2 * r, 0, 360) end
function U.line(gc, a, b, c, d, col, pen) U.col(gc, col); gc:setPen(pen or "thin", "smooth"); gc:drawLine(a, b, c, d); if pen then gc:setPen("thin", "smooth") end end
function U.poly(gc, pts, c) U.col(gc, c); gc:fillPolygon(pts) end
function U.round_(gc, x, y, w, h, r, c)
  U.col(gc, c); r = math.min(r, math.floor(h / 2), math.floor(w / 2))
  gc:fillRect(x + r, y, w - 2 * r, h); gc:fillRect(x, y + r, w, h - 2 * r)
  local d = 2 * r
  gc:fillArc(x, y, d, d, 0, 360); gc:fillArc(x + w - d, y, d, d, 0, 360); gc:fillArc(x, y + h - d, d, d, 0, 360); gc:fillArc(x + w - d, y + h - d, d, d, 0, 360)
end
U.box = U.round_
-- align: nil left, 1 right edge at x, 0 centred on x.  Sizes the calculator has: 7 9 10 11 12 16 24
function U.text(gc, s, x, y, c, size, style, align)
  s = tostring(s); gc:setFont("sansserif", style or "r", size or 10); U.col(gc, c or C.text)
  if align then local w = gc:getStringWidth(s); x = align == 1 and x - w or x - w / 2 end
  gc:drawString(s, x, y, "top")
end
function U.fit(gc, s, w)
  if gc:getStringWidth(s) <= w then return s end
  while #s > 1 and gc:getStringWidth(s .. "..") > w do s = s:sub(1, -2) end
  return s .. ".."
end
function U.wrap(gc, s, w)
  local out = {}
  for para in (s .. "\n"):gmatch("(.-)\n") do
    local l = ""
    for word in para:gmatch("%S+") do
      local try = l == "" and word or l .. " " .. word
      if gc:getStringWidth(try) <= w then l = try else if l ~= "" then out[#out + 1] = l end; l = word end
    end
    out[#out + 1] = l
  end
  return out
end
function U.para(gc, s, x, y, w, c, size, style, align, gap)
  gc:setFont("sansserif", style or "r", size or 10)
  local L = U.wrap(gc, s, w)
  for i, l in ipairs(L) do U.text(gc, l, align == 0 and x + w / 2 or x, y + (i - 1) * (gap or (size or 10) + 5), c, size, style, align) end
  return y + #L * (gap or (size or 10) + 5)
end
function U.header(gc, title, right)
  U.rect(gc, 0, 0, W, U.TOP - 2, C.card)
  U.text(gc, title, 8, 2, C.text, 11, "b")
  if right then U.text(gc, right, W - 8, 3, C.acc, 10, "b", 1) end
end
function U.footer(gc, s) U.rect(gc, 0, U.BOT, W, H - U.BOT, C.card); U.text(gc, s, W / 2, U.BOT, C.dim, 7, "r", 0) end
function U.bar(gc, x, y, w, h, part, c) U.box(gc, x, y, w, h, h / 2, C.line); part = U.clamp(part, 0, 1); if part * w > h then U.box(gc, x, y, w * part, h, h / 2, c) elseif part > 0 then U.disc(gc, x + h / 2, y + h / 2, h / 2, c) end end

-- ---- screens ----
function U.top() return stack[#stack] end
function U.go(s) stack[#stack + 1] = s; if s.open then s:open() end U.redraw() end
function U.back() if #stack > 1 then stack[#stack] = nil; local s = U.top(); if s.again then s:again() end end U.redraw() end
function U.swap(s) stack[#stack] = nil; U.go(s) end
function U.home() while #stack > 1 do stack[#stack] = nil end U.back() end
function U.toast(s, kind) toast = { s = s, c = kind == "bad" and C.bad or kind == "good" and C.good or C.acc, t = U.now() }; U.redraw() end

-- A list. rows is a table or a function that returns one: { text, sub, right, head = true, act = function }
function U.menu(title, rows, opt)
  local m = { title = title, sel = 1, top = 0, hint = "arrows: move   enter: choose   esc: back" }
  for k, v in pairs(opt or {}) do m[k] = v end
  local function get() local r = type(rows) == "function" and rows() or rows; m.rows = r; return r end
  local function rh(r) return r.head and 16 or (r.sub and 31 or 20) end
  local function fix(d)
    local r = get(); if #r == 0 then return end
    m.sel = U.clamp(m.sel, 1, #r); local n = 0
    while r[m.sel].head and n < #r do m.sel = m.sel + d; n = n + 1; if m.sel > #r then m.sel = 1 elseif m.sel < 1 then m.sel = #r end end
  end
  function m:arrow(k)
    local r = get(); if #r == 0 then return end
    if k == "up" or k == "down" then
      local d = k == "up" and -1 or 1
      m.sel = m.sel + d; if m.sel < 1 then m.sel = #r elseif m.sel > #r then m.sel = 1 end; fix(d)
    elseif r[m.sel] and r[m.sel].side then r[m.sel].side(k == "left" and -1 or 1) end
  end
  function m:enter() local r = get()[m.sel]; if r and r.act then r.act(r) elseif r and r.side then r.side(1) end end
  function m:click(x, y)
    for i, b in ipairs(m.hit or {}) do if y >= b[1] and y < b[2] and not m.rows[b[3]].head then m.sel = b[3]; m:enter() return end end
  end
  function m:paint(gc)
    local r = get(); fix(1); local top, bot, y, ys = U.TOP + (m.pad or 0), U.BOT - 1, 0, {}
    for i, q in ipairs(r) do ys[i] = y; y = y + rh(q) end
    if ys[m.sel] then
      local a, b = ys[m.sel], ys[m.sel] + rh(r[m.sel])
      if a - 16 < m.top then m.top = math.max(0, a - 16) end
      if b > m.top + bot - top then m.top = b - bot + top end
    end
    m.top = U.clamp(m.top, 0, math.max(0, y - bot + top)); m.hit = {}
    gc:clipRect("set", 0, top, W, bot - top)
    for i, q in ipairs(r) do
      local yy, h = top + ys[i] - m.top, rh(q)
      if yy + h > top and yy < bot then
        if q.head then U.text(gc, q.text, 8, yy + 3, C.acc, 7, "b")
        else
          m.hit[#m.hit + 1] = { yy, yy + h, i }
          if i == m.sel then U.box(gc, 4, yy + 1, W - 12, h - 2, 5, C.sel) end
          local rw = 0
          if q.right then U.text(gc, q.right, W - 16, yy + 3, q.rc or C.acc, 10, "b", 1); rw = gc:getStringWidth(tostring(q.right)) + 8 end
          local tx = 12
          if q.dot then U.disc(gc, 18, yy + h / 2, 5, q.dot); tx = 30 end
          gc:setFont("sansserif", "b", 10); U.text(gc, U.fit(gc, q.text, W - tx - 18 - rw), tx, yy + 2, q.dim and C.dim or C.text, 10, "b")
          if q.sub then gc:setFont("sansserif", "r", 9); U.text(gc, U.fit(gc, q.sub, W - tx - 22), tx, yy + 15, C.dim, 9) end
        end
      end
    end
    gc:clipRect("reset")
    if y > bot - top then local bh = math.max(14, (bot - top) ^ 2 / y); U.rect(gc, W - 4, top + (bot - top - bh) * m.top / (y - bot + top), 2, bh, C.line) end
    if #r == 0 then U.text(gc, m.empty or "Nothing here yet.", W / 2, 90, C.dim, 10, "r", 0) end
  end
  fix(1)
  return m
end
-- One line of typing. done(text) runs on enter.
function U.ask(title, text, done, note)
  local a = { title = title, text = text or "", live = true, hint = "enter: OK   del: erase   esc: cancel" }
  function a:char(c) if #a.text < 80 then a.text = a.text .. c end end
  function a:del() a.text = a.text:gsub("[%z\1-\127\194-\244][\128-\191]*$", "") end
  function a:enter() local t = a.text:gsub("^%s+", ""):gsub("%s+$", ""); U.back(); if t ~= "" then done(t) end end
  function a:paint(gc)
    U.box(gc, 12, 60, W - 24, 30, 8, C.card); gc:setFont("sansserif", "r", 12)
    local s = a.text; while #s > 1 and gc:getStringWidth(s .. "|") > W - 44 do s = s:sub(2) end
    U.text(gc, s .. (math.floor(U.now() / 450) % 2 == 0 and "|" or ""), 22, 66, C.text, 12)
    if note then U.para(gc, note, 16, 102, W - 32, C.dim, 9) end
  end
  U.go(a)
end
function U.yes(title, note, done) U.go(U.menu(title, { { text = note, head = true }, { text = "Yes", act = function() U.back(); done() end }, { text = "No", act = U.back } }, { sel = 3 })) end

-- ---- events ----
local function send(name, ...) local s = U.top(); if s and s[name] then s[name](s, ...); U.redraw() return true end end
function on.construction() math.randomseed(U.now() % 100000 + 7); math.random(); math.random(); last = U.now(); U.start(); timer.start(0.05) end
function on.paint(gc)
  dirty = false; local s = U.top(); if not s then return end
  U.rect(gc, 0, 0, W, H, s.bg or C.bg)
  if s.paint then s:paint(gc) end
  if s.title then U.header(gc, s.title, s.right and (type(s.right) == "function" and { s.right() } or { s.right })[1]) end
  if s.hint then U.footer(gc, (type(s.hint) == "function" and { s.hint() } or { s.hint })[1] or "") end
  if toast then
    gc:setFont("sansserif", "b", 10); local w = gc:getStringWidth(toast.s) + 24
    U.box(gc, (W - w) / 2, 166, w, 22, 11, toast.c); U.text(gc, toast.s, W / 2, 169, C.accText, 10, "b", 0)
  end
end
function on.timer()
  local n = U.now(); local dt = U.clamp((n - last) / 1000, 0, 0.12); last = n
  local s = U.top(); if s and s.tick then s:tick(dt) end
  if toast and n - toast.t > 1700 then toast = nil; dirty = true end
  s = U.top(); if dirty or (s and s.live) then platform.window:invalidate() end
end
function on.arrowKey(k) send("arrow", k) end
function on.enterKey() send("enter") end
on.returnKey = on.enterKey
function on.escapeKey() if not send("esc") then U.back() end end
function on.tabKey() send("tab") end
function on.backspaceKey() send("del") end
on.deleteKey = on.backspaceKey
-- The CX keypad has letters, digits, space and  . , + - x / ^ ( ) =  but no quote, apostrophe, colon, semicolon,
-- # or & keys, so no app may need those. Keys that send a math symbol become the plain character here.
local PLAIN = { ["\195\183"] = "/", ["\195\151"] = "*", ["\194\183"] = "*", ["\226\136\151"] = "*", ["\226\136\146"] = "-", ["\226\128\147"] = "-",
  ["\239\128\128"] = "E", ["\194\178"] = "^2", ["\226\128\178"] = "'", ["\226\128\179"] = "\"", ["\226\128\153"] = "'", ["\226\128\156"] = "\"", ["\226\128\157"] = "\"" }
function on.charIn(c) send("char", PLAIN[c] or c) end
function on.mouseMove(x, y) local s = U.top(); if s and s.move then s:move(x, y); if not s.live then U.redraw() end end end
function on.mouseDown(x, y) send("click", x, y) end
function on.paste() local t = clipboard.getText(); if t then send("paste", t) end end
end
