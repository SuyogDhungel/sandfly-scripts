local manifest = {
  id = 'suyog-volume',
  name = 'Fast volume speech',
  author = 'Suyog Dhungel',
  version = '1',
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
local STEP = 80                                -- milliseconds between two looks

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

local running

local function watch()
  local me = {}
  running = me
  local last, said, saidAt, tick = {}, nil, 0, 0
  local call, quietUntil = inCall(), 0
  for stream in pairs(NAMES) do local v = look(stream) last[stream] = v and v.level end
  while running == me do
    tick = tick + 1
    -- Tells the script Call media volume, in the same app, that this one speaks.
    pcall(function() java.import('java.lang.System'):setProperty('suyog.volume', tostring(os.time())) end)
    local now = inCall()
    if now ~= call then call, quietUntil = now, tick + 10 end      -- volumes may move when a call starts or ends
    for stream, name in pairs(NAMES) do
      local v = look(stream)
      local old = last[stream]
      if v and old and v.level ~= old then
        local speak = tick > quietUntil
        if speak and call and stream == 'accessibility' then
          -- The script Call media volume takes this step back and changes the media volume instead.
          sf.sleep(200)
          v = look(stream) or v
          if v.level == old then speak = false end
        end
        last[stream] = v.level
        if speak then
          local percent = math.floor((v.level - v.min) * 100 / math.max(1, v.max - v.min) + 0.5)
          local text = said == stream and tick - saidAt < 40 and tostring(percent) or name .. ' ' .. percent
          said, saidAt = stream, tick
          pcall(sf.speak, text, { interrupt = true })
        end
      elseif v then last[stream] = v.level end
    end
    sf.sleep(STEP)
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
