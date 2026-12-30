local manifest = {
  id = 'suyog-call-audio',
  name = 'Call audio fix',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Keeps SandFly on the loudspeaker while a WhatsApp or Messenger call rings with the phone on vibrate.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'java' },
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

function M.start()
  local audio = java.import('android.app.ActivityThread'):currentApplication():getSystemService('audio')
  local track, tried
  function M.stop() M.stopped = true end
  while not M.stopped do
    local ok, mode = pcall(function() return audio:getMode() end)
    local ringing = ok and mode == RINGING
    if ringing and not track and not tried then
      tried = true
      local fine, t = pcall(silence)
      if fine then track = t else sf.log.warn('call audio', tostring(t)) end
    elseif not ringing then
      tried = false
      if track then stop(track) track = nil end
    end
    sf.sleep(300)
  end
  if track then stop(track) end
end

sf.run(M.start)
