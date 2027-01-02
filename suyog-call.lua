local manifest = {
  id = 'suyog-call',
  name = 'Call',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Everything for calls and volume in one script: every volume step spoken at once, the music volume during a call, loud speech while a call rings, and mute with two fingers. Each part has a switch.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'screen', 'actions', 'speech', 'input', 'system', 'dialogs', 'java' },
  settings = {
    { key = 'volume', type = 'switch', title = 'Say every volume step', summary = 'Each press of a volume key is spoken at once: music, ring, SandFly, and during a call the call volume.', default = true },
    { key = 'media', type = 'switch', title = 'Music volume with a finger on the screen', summary = 'During a call, keep a finger on the screen and press a volume key to change the music volume. Without a finger, the keys change the call volume.', default = true },
    { key = 'ringing', type = 'switch', title = 'Loud speech while a call rings', summary = 'When a WhatsApp or Messenger call rings, SandFly stays on the loudspeaker, not in the quiet earpiece.', default = true },
    { key = 'mute', type = 'switch', title = 'Two-finger double tap to mute', summary = 'During a call, double-tap with two fingers to mute your microphone, and again to unmute it. At other times the gesture does what it always does.', default = false },
  },
  commands = {
    { id = 'options', title = 'Call', menu = true },
    { id = 'mute', title = 'Mute or unmute the microphone during a call', gesture = 'twoFingerDoubleTap' },
  },
}

-- The one entry in the SandFly menu: a switch for each part, from the settings above.
local function window(title, more, changed)
  local items, all = {}, {}
  for _, s in ipairs(sf.manifest().settings) do
    if s.type == 'switch' then
      all[#all + 1] = s.title .. ': ' .. (s.summary or '')
      items[#items + 1] = { type = 'switch', id = s.key, label = s.title, value = sf.settings.get(s.key), onChange = function(on)
        sf.settings.set(s.key, on)
        if changed then changed(s.key, on) end
        sf.speak((on and 'On. ' or 'Off. ') .. (s.summary or ''))
      end }
    end
  end
  for _, x in ipairs(more or {}) do items[#items + 1] = x end
  items[#items + 1] = { type = 'button', id = 'about', label = 'What each option does', onClick = function() sf.ui.text(title, table.concat(all, '\n\n')) end }
  return sf.ui.window({ title = title, items = items })
end

-- This script took the place of older, smaller ones. Together they would do everything twice, so those are turned off, once.
local function replaces(list)
  if sf.storage.get('replaced', false) then return end
  sf.storage.set('replaced', true)
  local n = 0
  pcall(function()
    local store = java.import('io.github.aaron_gh.sandfly.screenreader.scripting.ScriptStore').Companion:get(java.import('android.app.ActivityThread'):currentApplication())
    for _, id in ipairs(list) do
      local s = store:find(id)
      if s and s:getEnabled() then store:setEnabled(id, false) n = n + 1 end
    end
  end)
  if n > 0 then sf.speak(sf.manifest().name .. ' replaces ' .. n .. (n == 1 and ' older script, which is' or ' older scripts, which are') .. ' now off. You can remove ' .. (n == 1 and 'it' or 'them')) end
end

local shell, M = {}, {}
local function context()
  return java.import('android.app.ActivityThread'):currentApplication()
end

local function prefs()
  local ctx = context()
  local name = ctx:getPackageName() .. '_preferences'
  local a = ctx:createDeviceProtectedStorageContext():getSharedPreferences(name, 0)
  local b = ctx:getSharedPreferences(name, 0)
  -- SandFly's own store is the one that holds most of its settings.
  if b:getAll():size() > a:getAll():size() then return b end
  return a
end
local function read(p, key, like)
  if not p:contains(key) then return nil end
  if type(like) == 'table' then
    local out, it = {}, p:getStringSet(key, nil):iterator()
    while it:hasNext() do out[#out + 1] = tostring(it:next()) end
    return out
  end
  if type(like) == 'boolean' then return p:getBoolean(key, false) end
  if math.type(like) == 'integer' then return p:getInt(key, 0) end
  return p:getString(key, '')
end
local function write(p, key, value)
  local e = p:edit()
  if type(value) == 'boolean' then e:putBoolean(key, value)
  elseif math.type(value) == 'integer' then e:putInt(key, value)
  elseif type(value) == 'string' then e:putString(key, value)
  elseif type(value) == 'table' then
    local set = java.new(java.import('java.util.HashSet'))
    for _, v in ipairs(value) do set:add(v) end
    e:putStringSet(key, set)
  else return false end
  return e:commit()
end
shell.context = context
function shell.callOn(key) return sf.settings.get(key) end

local NAMES = { media = 'Music', accessibility = 'SandFly', ring = 'Ring', call = 'Call', headset = 'Call' }

local function inCall()
  local ok, mode = pcall(function() return context():getSystemService('audio'):getMode() end)
  return ok and (mode == 2 or mode == 3)
end

-- One quick question to Android per volume. Right after a change it looks often, otherwise
-- seldom, to save battery. The ring volume changes rarely, so it is looked at less.
local STREAMS = { media = 3, accessibility = 10, ring = 2, call = 0, headset = 6 }   -- headset: a call through Bluetooth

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

function M.watchVolume()
  local me = {}
  shell.watcher = me                          -- a newer watcher stops this one
  local ok, setting = pcall(function() return read(prefs(), 'pref_volume_change_feedback', '') end)
  local quiet = not shell.callOn('volume')      -- the steps are not spoken here
  if ok and (setting == nil or setting == 'spoken' or setting == 'tone_and_spoken') then quiet = true end
  local media = shell.callOn('media')
  if quiet and not media then return end
  local audio = context():getSystemService('audio')
  local function look(stream)
    if stream == 'headset' then
      local fine, v = pcall(function() return { level = audio:getStreamVolume(6), min = audio:getStreamMinVolume(6), max = audio:getStreamMaxVolume(6) } end)
      return fine and v or nil
    end
    local fine, v = pcall(sf.device.volume, stream)
    return fine and v or nil
  end
  local function level(stream)
    local fine, n = pcall(function() return audio:getStreamVolume(STREAMS[stream]) end)
    return fine and n or nil
  end
  local last, said, saidAt, clock, awake, turn = {}, nil, -10000, 0, 0, 0
  for stream in pairs(NAMES) do last[stream] = level(stream) end
  local function tell(stream, n)
    local v = look(stream)
    if not v then return end
    local percent, name = math.floor((n - v.min) * 100 / math.max(1, v.max - v.min) + 0.5), NAMES[stream]
    local text = said == name and clock - saidAt < 3000 and tostring(percent) or name .. ' ' .. percent
    said, saidAt = name, clock
    pcall(sf.speak, text, { interrupt = true })
  end
  local call, own, changedAt, pressedAt, held = false, nil, -10000, nil, nil
  while shell.watcher == me do
    turn = turn + 1
    -- At its loudest or quietest, a press changes nothing and could not be noticed. So during
    -- a call SandFly's volume stays one step inside, and goes back afterwards.
    if turn % 6 == 1 and inCall() ~= call then
      call = not call
      local v = look('accessibility')
      if call and media and v and v.max - v.min >= 3 then
        local keep = math.max(v.min + 1, math.min(v.max - 1, v.level))
        if keep ~= v.level then
          own = v.level
          pcall(sf.device.setVolume, 'accessibility', keep)
        end
      elseif not call and own then
        pcall(sf.device.setVolume, 'accessibility', own)
        own = nil
      end
      last.accessibility, last.call, last.headset = level('accessibility'), level('call'), level('headset')
      pressedAt = call and (lastPress() or '') or nil
    end
    -- A finger lifted just after the press still counts.
    local down = call and touching()
    local free = down == false and held ~= true
    held = down
    for stream in pairs(NAMES) do
      local talk = stream == 'call' or stream == 'headset'
      if talk and call or not talk and (stream ~= 'ring' or turn % 6 == 0 or clock < awake) then
        local n, old = level(stream), last[stream]
        if n and old and n ~= old then
          last[stream] = n
          changedAt = clock
          local moved = false
          if stream == 'accessibility' and media and inCall() and free then
            -- His own change stays; at a limit it goes one step inside until the call ends.
            local v = look('accessibility')
            own = nil
            if v and v.max - v.min >= 3 and (n == v.max or n == v.min) then
              own, last.accessibility = n, n == v.max and n - 1 or n + 1
              pcall(sf.device.setVolume, 'accessibility', last.accessibility)
            end
          elseif stream == 'accessibility' and media and inCall() then
            local m = look('media')
            moved = true
            pcall(sf.device.setVolume, 'accessibility', old)
            last.accessibility = old
            if m then
              local to = math.max(m.min, math.min(m.max, m.level + (n > old and 1 or -1)))
              pcall(sf.device.setVolume, 'media', to)
              stream, n = 'media', to
              last.media = to
            end
          end
          awake = clock + 5000
          -- Turning on the loudspeaker or a headset also changes the number, by more than a press does.
          if not talk or math.abs(n - old) <= 2 and not (said == 'Call' and saidAt == clock) then if moved or not quiet then tell(stream, n) end end
        elseif n then last[stream] = n end
      end
    end
    -- At its loudest or quietest the call volume can't change: the press itself is noticed then.
    if call and not quiet and turn % 2 == 0 then
      local at, key = lastPress()
      if at and at ~= pressedAt then
        if pressedAt and clock - changedAt > 400 and free then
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

local KEY = 'pref_volume_change_feedback'          -- Volume keys > Volume change feedback
-- SandFly's own volume speech waits for the last press. It goes off while this speaks every step, and comes back after.
local function volumeSpeech(on)
  pcall(function()
    local p = prefs()
    local now = p:getString(KEY, 'spoken')
    if on and (now == 'spoken' or now == 'tone_and_spoken') then
      sf.storage.set('before', now)
      write(p, KEY, now == 'spoken' and 'off' or 'tone')
    elseif not on and sf.storage.get('before') then
      write(p, KEY, sf.storage.get('before'))
      sf.storage.remove('before')
    end
  end)
end

local ringing = (function()
-- While a WhatsApp or Messenger call rings, Android sends the screen reader to the
-- earpiece, so it is almost silent. Android makes an exception while an alarm sound plays.
-- So while a call rings, this plays silence as an alarm: you hear nothing from it, and
-- speech comes from the loudspeaker. It answers nothing and changes no volume.
local M = {}
local RINGING, RATE = 1, 16000

local function silence()
  local attributes = java.new(java.import('android.media.AudioAttributes$Builder'))
  attributes:setUsage(4)                          -- alarm
  attributes:setContentType(4)
  local format = java.new(java.import('android.media.AudioFormat$Builder'))
  format:setEncoding(2)                           -- 16 bit
  format:setSampleRate(RATE)
  format:setChannelMask(4)                        -- mono
  local size = RATE * 2                           -- one second
  local builder = java.new(java.import('android.media.AudioTrack$Builder'))
  builder:setAudioAttributes(attributes:build())
  builder:setAudioFormat(format:build())
  builder:setBufferSizeInBytes(size)
  builder:setTransferMode(0)                      -- a fixed sound that repeats
  local track = builder:build()
  track:write(java.import('java.nio.ByteBuffer'):allocateDirect(size), size, 0)
  track:setLoopPoints(0, RATE, 120)               -- ends by itself after 2 minutes
  track:play()
  return track
end

local function stop(track)
  pcall(function() track:stop() end)
  pcall(function() track:release() end)
end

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

function M.start()
  local track
  function M.stop()
    M.stopped = true
    if track then stop(track) track = nil end
  end
  onCallMode(function(mode)
    if M.stopped then return end
    if mode == RINGING and not track and not (shell and shell.callOn and not shell.callOn('ringing')) then
      local ok, t = pcall(silence)
      if ok then track = t else sf.log.warn('call audio', tostring(t)) end
    elseif mode ~= RINGING and track then
      stop(track)
      track = nil
    end
  end)
end

return M
end)()

local call = (function()
-- Everything about calls in one place: a window with a switch for each part, which says what it does when it is
-- turned on or off, and the microphone: two fingers, double tap, during a call.
-- Mute first presses the button of the call itself, as then the app knows it too. Without one on the screen, as
-- while another app is open, it asks Android, and last the microphone key through Shizuku. It says "Muted" only
-- when that could be read back.
local M = {}

M.parts = {
  { key = 'volume', label = 'Say every volume step', about = 'Each press of a volume key is spoken at once: music, ring, SandFly, and during a call the call volume.' },
  { key = 'media', label = 'Music volume with a finger on the screen', about = 'During a call, keep a finger on the screen and press a volume key to change the music volume. Without a finger, the keys change the call volume.' },
  { key = 'ringing', label = 'Loud speech while a call rings', about = 'When a WhatsApp or Messenger call rings, SandFly stays on the loudspeaker, not in the quiet earpiece.' },
  { key = 'mute', label = 'Two-finger double tap to mute', about = 'During a call, double-tap with two fingers to mute your microphone, and again to unmute it. At other times the gesture does what it always does.' },
}

local function audio() return shell.context():getSystemService('audio') end
local function inCall()
  local ok, mode = pcall(function() return audio():getMode() end)
  return ok and (mode == 2 or mode == 3)
end
local function silent() local ok, on = pcall(function() return audio():isMicrophoneMute() end) if ok then return on == true end end

----------------------------------------------------------------- the button of the call
local function low(t) return (tostring(t or ''):lower():gsub('^%s+', ''):gsub('%s+$', '')) end
-- What a name tells: true is muted now, false is not muted now, 'some' is a microphone button that doesn't tell. nil is another button.
local function told(t)
  t = low(t)
  if t == '' or #t > 60 then return nil end
  for _, w in ipairs({ 'speaker', 'video', 'camera', 'notif', 'chat', 'ring', 'message', 'sound', 'everyone', 'participant', 'voice mail' }) do if t:find(w, 1, true) then return nil end end
  if t:find('^unmute') or t:find('^turn on %a*%s*mic') or t:find('^turn %a*%s*mic%a* on') or t:find('^mute[, ]+on') or t:find('^muted') or t:find('^mic%a*[, ]+%a*%s*off') or t:find('^mic%a*[, ]+muted') then return true end
  if t:find('^turn off %a*%s*mic') or t:find('^turn %a*%s*mic%a* off') or t:find('^mute[, ]+off') or t:find('^mic%a*[, ]+%a*%s*on') then return false end
  if t:find('^mute') or t:find('^mic') or t == 'audio' then return 'some' end
end

-- The button, and whether it says muted. Only in a window that can also end a call, so that the mute button of a
-- video in another app is never pressed.
local function button()
  local ok, windows = pcall(sf.screen.windows)
  for _, w in ipairs(ok and windows or {}) do
    local root = w.root
    if root and root.findAll then
      local fine, list = pcall(function() return root:findAll({ matches = 'end|hang ?up|leave|disconnect', visible = true }, 40) end)
      local calls = false
      for _, i in ipairs(fine and list or {}) do
        local t = low(i.contentDescription) ~= '' and low(i.contentDescription) or low(i.text)
        if t:find('^end') or t:find('^hang') or t:find('^leave') or t:find('^disconnect') then calls = true break end
      end
      if calls then
        local got, found = pcall(function() return root:findAll({ matches = 'mute|mic', visible = true }, 40) end)
        for _, i in ipairs(got and found or {}) do
          local says = told(i.contentDescription)
          if says == nil then says = told(i.text) end
          if says ~= nil then
            local at = i
            for _ = 1, 4 do if not at or at.clickable then break end at = at.parent and at:parent() end
            if at and at.clickable and at.enabled ~= false then
              if says == 'some' then
                local state = low(at.stateDescription)
                if at.checkable then says = at.checked == true
                elseif state == 'on' or state == 'muted' or state:find('^selected') then says = true
                elseif state == 'off' or state == 'unmuted' or state == 'not muted' then says = false
                elseif at.selected then says = true end
              end
              return at, says, i.contentDescription or i.text
            end
          end
        end
      end
    end
  end
end

----------------------------------------------------------------- Android's own mute
local function shizuku() local ok, state = pcall(sf.system.shizuku) return ok and state == 'ready' end
local function access() local ok, on = pcall(sf.device.get, 'microphoneAccess') if ok and type(on) == 'boolean' then return on end end

-- What was muted here doesn't outlast the call: otherwise the next voice message would be empty.
local function giveBack()
  local how = sf.storage.get('callmuted')
  if not how then return end
  if how == 'android' then
    if silent() then pcall(function() audio():setMicrophoneMute(false) end) end
    if silent() then return end
  elseif how == 'key' and access() == false then
    if not shizuku() then return end
    pcall(sf.keys.press, 'KEYCODE_MUTE')
    sf.sleep(300)
    if access() == false then return end
  end
  sf.storage.remove('callmuted')
end

local watching = false
local function watch()
  if watching then return end
  watching = true
  sf.run(function()
    while inCall() and sf.storage.get('callmuted') do sf.sleep(700) end
    watching = false
    pcall(giveBack)
  end)
end

local function bySystem()
  local before = silent()
  if before ~= nil then
    pcall(function() audio():setMicrophoneMute(not before) end)
    sf.sleep(150)
    if silent() == not before then
      if before then sf.storage.remove('callmuted') else sf.storage.set('callmuted', 'android') watch() end
      return not before
    end
  end
  if not shizuku() then return nil end
  local open = access()
  if not pcall(sf.keys.press, 'KEYCODE_MUTE') then return nil end
  sf.sleep(350)
  local now, quiet = access(), silent()
  if open ~= nil and now ~= nil and now ~= open then
    if now then sf.storage.remove('callmuted') else sf.storage.set('callmuted', 'key') watch() end
    return not now
  end
  if quiet ~= nil and quiet ~= before then
    if quiet then sf.storage.set('callmuted', 'android') watch() else sf.storage.remove('callmuted') end
    return quiet
  end
end

local function say(muted) sf.speak(muted and 'Muted' or 'Unmuted', { interrupt = true }) end

local busy = false
-- False leaves the gesture to what it does otherwise.
function M.mute()
  if not shell.callOn('mute') or not inCall() then return false end
  if busy then return true end
  busy = true
  local ok, why = pcall(function()
    -- Muted here before: that comes off first, or the button of the call would change nothing.
    if sf.storage.get('callmuted') then
      giveBack()
      if not sf.storage.get('callmuted') then say(false) return end
    end
    local item, was = button()
    if item and (sf.screen.click(item) or item.tap and item:tap()) then
      local now
      for _ = 1, 6 do                             -- the button changes a moment later
        sf.sleep(120)
        local _, state = button()
        now = state
        if was == true and now == 'some' then now = false end       -- Unmute has become plain Mute
        if was ~= 'some' and now == not was or was == 'some' and now == true then break end
      end
      if was ~= 'some' and now == not was then say(now) return end
      if was == 'some' and type(now) == 'boolean' then say(now) return end
      local quiet = silent()
      if quiet then say(true) else sf.speak('Microphone button pressed', { interrupt = true }) end
      return
    end
    local state = bySystem()
    if state == nil then sf.speak('The microphone could not be changed. Open the call screen and try again', { interrupt = true }) else say(state) end
  end)
  busy = false
  if not ok then sf.log.warn('mute', tostring(why)) sf.speak('The microphone could not be changed', { interrupt = true }) end
  return true
end

function M.start()
  if not sf.storage.get('callmuted') then return end
  if inCall() then watch() else giveBack() end
end

----------------------------------------------------------------- the window
function M.run()
  local items, all = {}, {}
  for _, p in ipairs(M.parts) do
    items[#items + 1] = { type = 'switch', id = p.key, label = p.label, value = shell.callOn(p.key), onChange = function(on)
      shell.callSet(p.key, on)
      sf.speak((on and 'On. ' or 'Off. ') .. p.about)
    end }
    all[#all + 1] = p.label .. ': ' .. p.about
  end
  items[#items + 1] = { type = 'button', id = 'about', label = 'What each option does', onClick = function() sf.ui.text('Call', table.concat(all, '\n\n')) end }
  sf.ui.window({ title = 'Call', items = items })
  return true
end

return M
end)()

local function changed(key)
  if key == 'volume' then volumeSpeech(sf.settings.get('volume')) end
  if key == 'volume' or key == 'media' then sf.run(M.watchVolume) end
end
sf.onSettingChange(changed)
sf.onCommand('mute', function() return call.mute() end)
sf.onCommand('options', function()
  window('Call', { { type = 'label', label = 'Before you remove this script, turn off Say every volume step, so that SandFly speaks the volume itself again.' } }, changed)
end)

replaces({ 'suyog-volume', 'suyog-call-volume', 'suyog-call-audio' })
volumeSpeech(sf.settings.get('volume'))
sf.run(M.watchVolume)
sf.run(ringing.start)
sf.run(call.start)
