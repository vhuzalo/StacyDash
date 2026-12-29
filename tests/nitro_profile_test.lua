-- Minimal EdgeTX/LVGL host simulation for the Nitro temperature tiles.
-- Also run for the TX15: lua5.2 -e "LCD_W,LCD_H=480,320" <this file>
LCD_W, LCD_H = LCD_W or 800, LCD_H or 480
BOLD, SMLSIZE, MIDSIZE, DBLSIZE = 1, 2, 4, 8
VALUE, BOOL, CHOICE, STRING, SOURCE = 0, 2, 10, 3, 1
RIGHT, CENTER, CENTERED = 16, 32, 32

local now = 0
local telemetry = {}
local units = {}
local labels = {}
local ledColors = {}

LED_STRIP_LENGTH = 4
function setRGBLedColor(index, red, green, blue)
  ledColors[index] = { red, green, blue }
end
function applyRGBLedColors() end

local function rgbFlag(red, green, blue)
  -- Newer EdgeTX/LVGL builds use byte-packed RGB shifted by one byte.
  return red * 16777216 + green * 65536 + blue * 256 + 16
end

lcd = {
  RGB = rgbFlag,
}

local function object(properties)
  local self = { properties = properties, visible = true }
  function self:set(changes)
    for key, value in pairs(changes) do self.properties[key] = value end
  end
  function self:show() self.visible = true end
  function self:hide() self.visible = false end
  return self
end

lvgl = {
  clear = function() labels = {} end,
  label = function(properties)
    local value = object(properties)
    labels[#labels + 1] = value
    return value
  end,
  rectangle = object,
  image = object,
  hline = function(properties) return object(properties) end,
  vline = function(properties) return object(properties) end,
}

model = {
  getInfo = function() return { name = "Nitro Test" } end,
  getTimer = function() return { value = 90 } end,
}

getTime = function() return now end
getRSSI = function() return 0 end
getSourceName = function(source)
  return source == 101 and "SG" or tostring(source)
end
getFieldInfo = function(source)
  if source == 101 then return { id = source, name = "SG", desc = "Switch G" } end
  if type(source) == "string" and telemetry[source] ~= nil then
    return { id = source, name = source, unit = units[source] }
  end
  return nil
end
getSourceValue = function(source)
  if source == 101 then return 1024, true, true end
  local value = telemetry[source]
  if value == nil then return nil, false, false end
  return value, true, true
end
getValue = function(source)
  if source == 101 then return 1024 end
  return telemetry[source]
end

local function hasText(expected)
  for _, label in ipairs(labels) do
    if label.properties.text == expected then return true end
  end
  return false
end

local function assertText(expected)
  assert(hasText(expected), "missing LVGL label: " .. expected)
end

local function options(aircraftType)
  return {
    Theme = 1,
    TxBatt = 1,
    MinFlight = 60,
    HeliType = aircraftType,
    BattRsv = 20,
    BattVoice = 0,
    DispLED = 1,
    ArmLED = 2,
    DisarmLED = 1,
    RxPackMin = "6.60",
    RxPackMax = "8.40",
    MotorSw = 101,
  }
end

local function countText(expected)
  local count = 0
  for _, label in ipairs(labels) do
    if label.properties.text == expected then count = count + 1 end
  end
  return count
end

local dashboard = assert(loadfile("WIDGETS/StacyDashV4/main.lua"))()
local widget = dashboard.create({ w = LCD_W, h = LCD_H }, options(2))
local function sample()
  now = now + 20
  dashboard.refresh(widget)
end

-- Curr, Vcel, and Tesc are present to prove that Nitro ignores them.
telemetry = {
  RQLY = 95, Vbec = 7.9, Curr = 18, Vcel = 3.95, Tesc = 77,
  EscT = 61, BecT = 48, ["tx-voltage"] = 8.0,
}
units = { EscT = 11, BecT = 11 }
dashboard.update(widget, options(2))
sample()
for _, text in ipairs({ "AMPS", "CELL", "BATT", "BEC", "ESC T", "(A)", "(V)", "77" }) do
  assert(not hasText(text), "Nitro must not show " .. text)
end
assertText("Temp 1")
assertText("Temp 2")
assert(countText("(°C)") == 2)
assertText("61")
assertText("max 61")
assertText("48")
assertText("max 48")
-- The bottom bar is now the only receiver-pack voltage readout.
assertText("Receiver Battery · 7.90V · 3.95V/cell")
assertText("min 7.90V")

-- Two wide tiles must fill the same panel without overlapping.
local first, second
for _, label in ipairs(labels) do
  if label.properties.text == "Temp 1" then first = label.properties end
  if label.properties.text == "Temp 2" then second = label.properties end
end
assert(first.x + first.w < second.x and second.x + second.w <= LCD_W)

telemetry.EscT, telemetry.BecT = 55, 52
sample()
assertText("55")
assertText("max 61")
assertText("max 52")

-- Zero is what the FC publishes without ESC data; missing is a lost sensor.
telemetry.EscT, telemetry.BecT = 0, nil
sample()
assert(not hasText("0") and countText("max 61") == 0 and countText("max 52") == 0)
telemetry.EscT = 58
sample()
assertText("58")
assertText("max 61") -- the session maximum survives a dropout

-- The unit configured on the EdgeTX sensor is respected; 32 °F is 0 °C.
units = { EscT = 12, BecT = 12 }
telemetry.EscT, telemetry.BecT = 302, 32
dashboard.update(widget, options(1))
dashboard.update(widget, options(2))
sample()
assertText("(°F)")
assertText("302")
assertText("max 302")
assert(not hasText("32"), "0 °C converted to Fahrenheit is still no data")

-- Electric keeps its four tiles and does not show the Nitro sensors.
dashboard.update(widget, options(1))
sample()
for _, text in ipairs({ "AMPS", "CELL", "BEC", "ESC T", "18", "3.95", "7.9", "77" }) do
  assertText(text)
end
assert(not hasText("Temp 1") and not hasText("Temp 2") and not hasText("302"))

-- ESC temperature safety still follows Tesc, not the display-only pair.
local pulses = 0
playHaptic = function(duration) if duration ~= 0 then pulses = pulses + 1 end end
units = {}
telemetry.EscT, telemetry.Tesc = 150, 77
dashboard.update(widget, options(2))
for _ = 1, 5 do sample() end
assert(pulses == 0)
telemetry.Tesc = 120
for _ = 1, 5 do sample() end
assert(pulses == 1, "Tesc alert must keep working in Nitro")

-- Setup warnings must not hide the live receiver-pack voltage.
local function nitroWith(changes)
  local opts = options(2)
  for key, value in pairs(changes) do opts[key] = value end
  dashboard.update(widget, opts)
  sample()
end
telemetry.Tesc, telemetry.Vbec = 77, 7.7
nitroWith({ MotorSw = 0 })
assertText("RX · 7.70V")
assertText("SELECT A PHYSICAL MOTOR SWITCH")
nitroWith({ RxPackMin = "abc" })
assertText("RX · 7.70V")
assertText("CHECK RX PACK SETTINGS")
nitroWith({ MotorSw = 0, RxPackMin = "abc" })
assertText("RX · 7.70V")
assertText("SELECT A PHYSICAL MOTOR SWITCH · CHECK RX PACK SETTINGS")
telemetry.Vbec = nil
sample()
assertText("RX · no data")
telemetry.Vbec = 7.7
nitroWith({})
assertText("Receiver Battery · 7.70V · 3.85V/cell")
assert(not hasText("SELECT A PHYSICAL MOTOR SWITCH"))

print("nitro_profile_test: ok")
