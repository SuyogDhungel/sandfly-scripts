local manifest = {
  id = 'suyog-call-audio',
  name = 'Call audio fix',
  author = 'Suyog Dhungel',
  version = '2',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Keeps SandFly on the loudspeaker while a WhatsApp or Messenger call rings with the phone on vibrate.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'screen', 'java' },
}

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
    if mode == RINGING and not track then
      local ok, t = pcall(silence)
      if ok then track = t else sf.log.warn('call audio', tostring(t)) end
    elseif mode ~= RINGING and track then
      stop(track)
      track = nil
    end
  end)
end

sf.run(M.start)
