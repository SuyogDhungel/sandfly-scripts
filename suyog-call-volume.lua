local manifest = {
  id = 'suyog-call-volume',
  name = 'Call media volume',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'During a call, keep one or two fingers on the screen and press a volume key to change the media volume. Without a finger, the keys change the call volume as usual.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'speech', 'system', 'java' },
}

-- With a finger on the screen, SandFly's volume keys change its own speech volume. During
-- a call, this puts that step back and gives it to the media volume.
local function inCall()
  local ok, mode = pcall(function()
    return java.import('android.app.ActivityThread'):currentApplication():getSystemService('audio'):getMode()
  end)
  return ok and (mode == 2 or mode == 3)
end

local function look(stream)
  local ok, v = pcall(sf.device.volume, stream)
  return ok and v or nil
end

-- Whether the script Fast volume speech is running, which speaks the media volume itself.
local function spokenElsewhere()
  local ok, at = pcall(function() return java.import('java.lang.System'):getProperty('suyog.volume', '0') end)
  return ok and os.time() - (tonumber(at) or 0) <= 2
end

-- At its loudest or quietest, a press changes nothing, so it could not be noticed.
-- During the call, the speech volume then stays one step inside.
local function inside(v)
  if v.max - v.min < 3 then return v.level end
  return math.max(v.min + 1, math.min(v.max - 1, v.level))
end

local function duringCall()
  local v = look('accessibility')
  if not v then return end
  local own, keep = v.level, inside(v)
  if keep ~= own then sf.device.setVolume('accessibility', keep) end
  while inCall() do
    v = look('accessibility')
    if v and v.level ~= keep then
      local up = v.level > keep
      sf.device.setVolume('accessibility', keep)
      local m = look('media')
      if m then
        local to = math.max(m.min, math.min(m.max, m.level + (up and 1 or -1)))
        sf.device.setVolume('media', to)
        if not spokenElsewhere() then sf.speak('Music ' .. math.floor((to - m.min) * 100 / math.max(1, m.max - m.min) + 0.5), { interrupt = true }) end
      end
    end
    sf.sleep(80)
  end
  if keep ~= own then sf.device.setVolume('accessibility', own) end
end

sf.run(function()
  while true do
    if inCall() then
      local ok, why = pcall(duringCall)
      if not ok then sf.log.warn('call volume', tostring(why)) end
    end
    sf.sleep(300)
  end
end)
