local manifest = {
  id = 'suyog-volume',
  name = 'Fast volume speech',
  author = 'Suyog Dhungel',
  version = '2',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Speaks the media, SandFly and ring volume at every step, at once. Turns off SandFly\'s own volume speech, which waits for the last press. To remove the script, run "Give volume speech back to SandFly" first.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'speech', 'java' },
  commands = {
    { id = 'back', title = 'Give volume speech back to SandFly' },
    { id = 'on', title = 'Turn fast volume speech on' },
  },
}

local NAMES = { media = 'Music', accessibility = 'SandFly', ring = 'Ring' }
local KEY = 'pref_volume_change_feedback'      -- Volume keys > Volume change feedback
local STREAMS = { media = 3, accessibility = 10, ring = 2 }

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

local function look(stream)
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
  while running == me do
    turn = turn + 1
    -- Tells the script Call media volume, in the same app, that this one speaks.
    if turn % 6 == 1 then pcall(function() java.import('java.lang.System'):setProperty('suyog.volume', tostring(os.time())) end) end
    for stream, name in pairs(NAMES) do
      if stream ~= 'ring' or turn % 6 == 0 or clock < awake then
        local n, old = level(stream), last[stream]
        if n and old and n ~= old then
          local speak = true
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
          local v = speak and look(stream)
          if v then
            local percent = math.floor((n - v.min) * 100 / math.max(1, v.max - v.min) + 0.5)
            local text = said == stream and clock - saidAt < 3000 and tostring(percent) or name .. ' ' .. percent
            said, saidAt = stream, clock
            pcall(sf.speak, text, { interrupt = true })
          end
        elseif n then last[stream] = n end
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
