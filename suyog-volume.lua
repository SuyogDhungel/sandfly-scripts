local manifest = {
  id = 'suyog-volume',
  name = 'Fast volume speech',
  author = 'Suyog Dhungel',
  version = '3',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Speaks the media, SandFly, ring and call volume at every step, at once. Turns off SandFly\'s own volume speech, which waits for the last press. To remove the script, run "Give volume speech back to SandFly" first.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'speech', 'java' },
  commands = {
    { id = 'back', title = 'Give volume speech back to SandFly' },
    { id = 'on', title = 'Turn fast volume speech on' },
  },
}

local NAMES = { media = 'Music', accessibility = 'SandFly', ring = 'Ring', call = 'Call', headset = 'Call' }
local KEY = 'pref_volume_change_feedback'      -- Volume keys > Volume change feedback
local STREAMS = { media = 3, accessibility = 10, ring = 2, call = 0, headset = 6 }   -- headset: a call through Bluetooth

local function context()
  return java.import('android.app.ActivityThread'):currentApplication()
end

local function settings()
  local ctx = context()
  local name = ctx:getPackageName() .. '_preferences'
  local a = ctx:createDeviceProtectedStorageContext():getSharedPreferences(name, 0)
  local b = ctx:getSharedPreferences(name, 0)
  if b:getAll():size() > a:getAll():size() then return b end
  return a
end

local function inCall()
  local ok, mode = pcall(function() return context():getSystemService('audio'):getMode() end)
  return ok and (mode == 2 or mode == 3)
end

-- Whether a finger is on the screen; nil when SandFly doesn't tell. With a finger, its volume keys change its
-- own volume, without one the call's. They also change its own while it is speaking, if so set.
local function touching()
  local ok, down = pcall(function() return java.import('io.github.aaron_gh.sandfly.screenreader.TouchInteractionMonitor'):isFingerDown() end)
  if ok then return down end
end

-- The last press of a volume key, as SandFly has written it down: its time and "UP" or "DOWN".
local function lastPress()
  local ok, text = pcall(function() return java.import('io.github.aaron_gh.sandfly.screenreader.report.VolumeKeyLog'):read() end)
  if not ok or not text then return nil end
  local at, key
  for t, k in tostring(text):gmatch('([%d%-]+ [%d:.]+) KEYCODE_VOLUME_(%u+) down') do at, key = t, k end
  return at, key
end

local function look(stream)
  if stream == 'headset' then
    local ok, v = pcall(function() local a = context():getSystemService('audio') return { level = a:getStreamVolume(6), min = a:getStreamMinVolume(6), max = a:getStreamMaxVolume(6) } end)
    return ok and v or nil
  end
  local ok, v = pcall(sf.device.volume, stream)
  return ok and v or nil
end

-- SandFly's own announcement goes off once; what it was is kept for "back".
local function takeOver()
  local p = settings()
  local now = p:getString(KEY, 'spoken')
  if now == 'spoken' or now == 'tone_and_spoken' then
    sf.storage.set('before', now)
    p:edit():putString(KEY, now == 'spoken' and 'off' or 'tone'):commit()
  end
end

-- Whether the script Call media volume has just moved SandFly's volume itself.
local function movedByScript()
  local ok, at = pcall(function() return java.import('java.lang.System'):getProperty('suyog.callvolume', '0') end)
  return ok and os.time() - (tonumber(at) or 0) <= 1
end

local running

-- One quick question to Android per volume. Right after a change it looks often, otherwise
-- seldom, to save battery. The ring volume changes rarely, so it is looked at less.
local function watch()
  local me = {}
  running = me
  local audio = context():getSystemService('audio')
  local function level(stream)
    local ok, n = pcall(function() return audio:getStreamVolume(STREAMS[stream]) end)
    return ok and n or nil
  end
  local last, said, saidAt, clock, awake, turn = {}, nil, -10000, 0, 0, 0
  for stream in pairs(NAMES) do last[stream] = level(stream) end
  local call, changedAt, pressedAt = false, -10000, nil
  local function tell(stream, n)
    local v = look(stream)
    if not v then return end
    local percent, name = math.floor((n - v.min) * 100 / math.max(1, v.max - v.min) + 0.5), NAMES[stream]
    local text = said == name and clock - saidAt < 3000 and tostring(percent) or name .. ' ' .. percent
    said, saidAt = name, clock
    pcall(sf.speak, text, { interrupt = true })
  end
  while running == me do
    turn = turn + 1
    -- Tells the script Call media volume, in the same app, that this one speaks.
    if turn % 6 == 1 then pcall(function() java.import('java.lang.System'):setProperty('suyog.volume', tostring(os.time())) end) end
    if turn % 6 == 1 and inCall() ~= call then
      call = not call
      last.call, last.headset = level('call'), level('headset')
      pressedAt = call and (lastPress() or '') or nil
    end
    for stream in pairs(NAMES) do
      local talk = stream == 'call' or stream == 'headset'
      if talk and call or not talk and (stream ~= 'ring' or turn % 6 == 0 or clock < awake) then
        local n, old = level(stream), last[stream]
        if n and old and n ~= old then
          local speak = not talk or math.abs(n - old) <= 2 and not (said == 'Call' and saidAt == clock)
          changedAt = clock
          if stream == 'accessibility' and movedByScript() then speak = false
          elseif stream == 'accessibility' and inCall() then
            -- The script Call media volume takes this step back and changes the media volume instead.
            sf.sleep(200)
            clock = clock + 200
            n = level(stream) or n
            speak = n ~= old
          end
          last[stream] = n
          awake = clock + 5000
          if speak then tell(stream, n) end
        elseif n then last[stream] = n end
      end
    end
    -- At its loudest or quietest the call volume can't change: the press itself is noticed then.
    if call and turn % 2 == 0 then
      local at, key = lastPress()
      if at and at ~= pressedAt then
        if pressedAt and clock - changedAt > 400 and touching() == false then
          local v = look('call')
          if v and (key == 'UP' and v.level >= v.max or key == 'DOWN' and v.level <= v.min) then tell('call', v.level) end
        end
        pressedAt = at
      end
    end
    local pause = clock < awake and 60 or 160
    sf.sleep(pause)
    clock = clock + pause
  end
end

sf.onCommand('back', function()
  running = nil
  sf.storage.set('off', true)
  settings():edit():putString(KEY, sf.storage.get('before', 'spoken')):commit()
  sf.speak('SandFly speaks the volume again')
end)

sf.onCommand('on', function()
  sf.storage.remove('off')
  takeOver()
  sf.run(watch)
  sf.speak('Fast volume speech on')
end)

if not sf.storage.get('off', false) then
  local ok, why = pcall(takeOver)
  if not ok then sf.log.warn('volume', tostring(why)) end
  sf.run(watch)
end
