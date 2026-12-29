-- Locks the 800x480 (TX16S MK3) drawing and checks the 480x320 (TX15) one.
--   lua5.2 tests/layout_test.lua            compare with the reference
--   lua5.2 tests/layout_test.lua --update   rewrite it after an intended change
local REFERENCE = "tests/reference/layout_800x480.txt"

BOLD, SMLSIZE, MIDSIZE, DBLSIZE = 0x100, 0x300, 0x400, 0x500
VALUE, BOOL, CHOICE, STRING, SOURCE = 0, 2, 10, 3, 1
RIGHT, CENTER, CENTERED = 16, 32, 32
EVT_TOUCH_TAP = 101

local now, objects, telemetry
lcd = { RGB = function(r, g, b) return r * 65536 + g * 256 + b end }
local function maker(kind)
  return function(properties)
    local self = { kind = kind, p = {}, visible = true }
    for key, value in pairs(properties) do self.p[key] = value end
    function self:set(changes)
      for key, value in pairs(changes) do self.p[key] = value end
    end
    function self:show() self.visible = true end
    function self:hide() self.visible = false end
    objects[#objects + 1] = self
    return self
  end
end
lvgl = { clear = function() objects = {} end }
for _, kind in ipairs({ "label", "rectangle", "image", "button", "hline", "vline" }) do
  lvgl[kind] = maker(kind)
end
model = {
  getInfo = function() return { name = "Layout M2" } end,
  getTimer = function() return { value = 754 } end,
}
getTime = function() return now end
getRSSI = function() return 0 end
getSourceName = function(source) return source == 101 and "SG" or tostring(source) end
getFieldInfo = function(source)
  if source == 101 then return { id = 101, name = "SG", desc = "Switch G" } end
  if telemetry[source] ~= nil then return { id = source, name = source } end
end
getSourceValue = function(source)
  if source == 101 then return 1024, true, true end
  local value = telemetry[source]
  return value, value ~= nil, value ~= nil
end
getValue = function(source) return source == 101 and 1024 or telemetry[source] end

local FULL = {
  RQly=95, ["1RSS"]=-61, ["2RSS"]=-65, RSNR=9, RFMD=7, TPWR=250, ANT=1,
  TQly=88, TRSS=-70, TSNR=6, Hspd=1850, Tspd=8900, NR=1850, Vbec=7.9,
  Curr=118, Vcel=3.95, ["Cel#"]=6, Vbat=23.7, RxBt=23.7, Capa=1400,
  ["Bat%"]=70, Tesc=101, Tmp=61, EscT=101, BecT=48, ARM=1, Gov=4,
  ["PID#"]=1, ["BAT#"]=1, ["tx-voltage"]=8.0,
}
local function with(changes)
  local result = {}
  for key, value in pairs(FULL) do result[key] = value end
  for key, value in pairs(changes) do result[key] = value end
  return result
end

-- name, HeliType, first telemetry, second telemetry, option changes, ELRS view
local SCENES = {
  { "electric", 1, FULL, with({ Curr=40, Vcel=3.4, Vbec=4.9, Tesc=0 }) },
  { "nitro", 2, FULL, with({ EscT=0, Vbec=7.1 }) },
  { "omphobby", 3, FULL, with({ Curr=40, RxBt=21.5 }) },
  { "betaflight", 4, FULL, with({ Curr=40, RxBt=21.5 }) },
  { "no telemetry", 1, { ["tx-voltage"]=7.0 }, {} },
  { "disarmed flags", 1, with({ ARM=0, ARMD=2^7 + 2^10, Gov=0 }), FULL },
  { "nitro warnings", 2, FULL, FULL, { MotorSw=0, RxPackMin="abc" } },
  { "transparent", 1, FULL, FULL, { Theme=3 } },
  { "elrs", 1, FULL, { ["tx-voltage"]=8.0 }, nil, true },
}

local PROPERTIES = { "x", "y", "w", "h", "text", "font", "align", "color",
                     "textColor", "filled", "rounded", "thickness",
                     "cornerRadius", "fill" }
local function describe(object)
  local parts = { object.kind, object.visible and "shown" or "hidden" }
  for _, key in ipairs(PROPERTIES) do
    local value = object.p[key]
    if value ~= nil then
      if type(value) == "number" then value = string.format("%.10g", value) end
      parts[#parts + 1] = key .. "=" .. tostring(value)
    end
  end
  return table.concat(parts, " ")
end

local function render(width, height, visit)
  LCD_W, LCD_H = width, height
  for _, scene in ipairs(SCENES) do
    now, objects, telemetry = 0, {}, scene[3]
    local dashboard = assert(loadfile("WIDGETS/StacyDashV4/main.lua"))()
    local options = {}
    for _, option in ipairs(dashboard.options) do options[option[1]] = option[3] end
    options.MotorSw, options.HeliType = 101, scene[2]
    for key, value in pairs(scene[5] or {}) do options[key] = value end
    local widget = dashboard.create({ w = width, h = height }, options)
    dashboard.update(widget, options)
    if scene[6] then
      for _, object in ipairs(objects) do
        if object.kind == "button" then object.p.press(); break end
      end
    end
    for pass = 1, 2 do
      telemetry = scene[2 + pass]
      now = now + 20
      dashboard.refresh(widget)
      visit(scene[1] .. " #" .. pass, objects)
    end
  end
end

local lines = {}
render(800, 480, function(title, drawn)
  lines[#lines + 1] = "== " .. title
  for _, object in ipairs(drawn) do lines[#lines + 1] = describe(object) end
end)
if arg and arg[1] == "--update" then
  local file = assert(io.open(REFERENCE, "w"))
  file:write(table.concat(lines, "\n"), "\n")
  file:close()
  print("reference updated: " .. #lines .. " lines")
  return
end
local index = 0
for expected in io.lines(REFERENCE) do
  index = index + 1
  assert(lines[index] == expected, string.format(
    "TX16S MK3 drawing changed at line %d\n  expected: %s\n  actual:   %s",
    index, expected, tostring(lines[index])))
end
assert(index == #lines, "TX16S MK3 drawing has a different number of objects")

-- The TX15 must show the same information, inside its own screen.
local function texts(drawn)
  local result = {}
  for _, object in ipairs(drawn) do
    if object.kind == "label" and object.visible then
      result[#result + 1] = tostring(object.p.text)
    end
  end
  table.sort(result)
  return table.concat(result, "\n")
end
local wide = {}
render(800, 480, function(title, drawn) wide[title] = texts(drawn) end)
render(480, 320, function(title, drawn)
  assert(texts(drawn) == wide[title], "TX15 shows different texts: " .. title)
  for _, object in ipairs(drawn) do
    local p = object.p
    assert(p.x >= 0 and p.y + (p.h or 0) <= 320 and p.x + (p.w or 0) <= 480
           and (p.y >= 0 or object.kind == "label"),
           "TX15 object outside the screen in " .. title .. ": " .. describe(object))
  end
end)

-- Any other screen shows the message and ignores telemetry, as before.
for _, size in ipairs({ { 480, 272 }, { 320, 480 } }) do
  LCD_W, LCD_H = size[1], size[2]
  now, objects, telemetry = 0, {}, FULL
  local dashboard = assert(loadfile("WIDGETS/StacyDashV4/main.lua"))()
  local widget = dashboard.create({ w = LCD_W, h = LCD_H }, {})
  dashboard.update(widget, {})
  dashboard.refresh(widget)
  dashboard.background(widget)
  assert(#objects == 2 and objects[2].p.text:find("800x480 or 480x320", 1, true))
end

print("layout_test: ok")
