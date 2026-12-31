local manifest = {
  id = 'suyog-call-volume',
  name = 'Call media volume',
  author = 'Suyog Dhungel',
  version = '3',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'During a call, keep one or two fingers on the screen and press a volume key to change the media volume. Without a finger, the keys change the call volume as usual.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'speech', 'system', 'screen', 'java' },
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

-- Whether a finger is on the screen; nil when SandFly doesn't tell. With a finger, its volume keys change its
-- own volume, without one the call's. They also change its own while it is speaking, if so set.
local function touching()
  local ok, down = pcall(function() return java.import('io.github.aaron_gh.sandfly.screenreader.TouchInteractionMonitor'):isFingerDown() end)
  if ok then return down end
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

-- These two changes aren't the user's: Fast volume speech leaves them out.
local function move(level)
  pcall(function() java.import('java.lang.System'):setProperty('suyog.callvolume', tostring(os.time())) end)
  sf.device.setVolume('accessibility', level)
end

local function duringCall()
  local v = look('accessibility')
  if not v then return end
  local own, keep = v.level, inside(v)
  if keep ~= own then move(keep) end
  local held
  while inCall() do
    -- A finger lifted just after the press still counts.
    local down = touching()
    local free = down == false and held ~= true
    held = down
    v = look('accessibility')
    if v and v.level ~= keep and free then
      -- Without a finger it is SandFly's own volume that was meant: it stays.
      own, keep = v.level, inside(v)
      if keep ~= own then
        move(keep)
        if spokenElsewhere() then sf.speak('SandFly ' .. (own > keep and 100 or 0), { interrupt = true }) end
      end
    elseif v and v.level ~= keep then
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
  if keep ~= own then move(own) end
end

local M = {}
-- Calls fn(mode) now and each time Android's audio mode changes (1 ringing, 2 and 3 a call).
-- Android tells the script, so nothing has to be checked again and again.
local function onCallMode(fn)
  local ctx = java.import('android.app.ActivityThread'):currentApplication()
  local audio = ctx:getSystemService('audio')
  local last
  local function now()
    local ok, mode = pcall(function() return audio:getMode() end)
    if ok and mode ~= last then last = mode fn(mode) end
  end
  local listener
  local function add() return pcall(function() audio:addOnModeChangedListener(ctx:getMainExecutor(), listener) end) end
  local ok = pcall(function()
    listener = java.proxy('android.media.AudioManager$OnModeChangedListener', { onModeChanged = function() sf.run(now) end })
  end) and add()
  if ok then
    -- Also called when the script unloads, and then the timer doesn't run.
    sf.onAppLeave(function()
      pcall(function() audio:removeOnModeChangedListener(listener) end)
      sf.setTimeout(function() add() now() end, 300)
    end)
    now()
  else                                            -- before Android 12
    while not M.stopped do now() sf.sleep(500) end
  end
end

local busy = false
sf.run(function()
  onCallMode(function(mode)
    if (mode ~= 2 and mode ~= 3) or busy then return end
    busy = true
    local ok, why = pcall(duringCall)
    busy = false
    if not ok then sf.log.warn('call volume', tostring(why)) end
  end)
end)
