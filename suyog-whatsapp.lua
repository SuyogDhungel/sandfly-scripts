local manifest = {
  id = 'suyog-whatsapp',
  name = 'WhatsApp gestures',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Record, send and cancel voice messages, answer and end calls in WhatsApp with a swipe.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  apps = { 'com.whatsapp', 'com.whatsapp.w4b' },
  permissions = { 'screen', 'actions', 'speech', 'input' },
  commands = {
    { id = 'swipeRightThenLeft', title = 'Cancel or stop', gesture = 'swipeRightThenLeft' },
    { id = 'swipeLeftThenRight', title = 'Record or send a voice message', gesture = 'swipeLeftThenRight' },
  },
}

-- Which gestures each app has.
local MAPS = {
  ['com.whatsapp'] = { ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record' },
}
local SAME = { ['com.whatsapp'] = 'com.whatsapp', ['com.whatsapp.w4b'] = 'com.whatsapp' }

local voice = (function()
-- One gesture records a voice message and the same one sends it; another cancels it.
-- WhatsApp and Messenger start when their button is clicked, as by a double tap.
-- Telegram's button isn't marked as clickable and must be held and slid up, and while it records,
-- its Send and Cancel say yes to a click but do nothing, so they are touched. All apps made from
-- Telegram's code, such as Telegraph, Nekogram and OctoGram, have the same buttons.
local M = {}

local function uptime()
  local ok, t = pcall(function() return java.import('android.os.SystemClock'):uptimeMillis() end)
  return ok and t or os.time() * 1000
end

local TELEGRAM = {}
for name in ([[org.telegram.messenger org.telegram.messenger.web org.telegram.messenger.beta org.telegram.plus
  ir.ilmili.telegraph tw.nekomimi.nekogram tw.nekomimi.nekogram.beta nekox.messenger xyz.nextalone.nagram
  it.octogram.android com.exteragram.messenger com.radolyn.ayugram uz.unnarsx.cherrygram it.owlgram.android
  org.forkgram.messenger it.belloworld.mercurygram cc.sukazyo.nukogram org.vidogram.messenger]]):gmatch('%S+') do TELEGRAM[name] = true end

-- Whether an app is made from Telegram's code: its main screen has Telegram's name.
function M.telegram(package)
  if TELEGRAM[package] == nil then
    TELEGRAM[package] = pcall(function()
      local app = java.import('android.app.ActivityThread'):currentApplication()
      return app:getPackageManager():getActivityInfo(java.new(java.import('android.content.ComponentName'), package, 'org.telegram.ui.LaunchActivity'), 0).name
    end)
  end
  return TELEGRAM[package]
end

-- One look through the screen for several buttons, by name or by id; the first in the list wins.
local function look(list, field)
  local all = {}
  for _, w in ipairs(list) do all[#all + 1] = '(' .. w[1] .. ')' end
  local best, rank
  for _, item in ipairs(sf.screen.findAll({ matches = table.concat(all, '|'), field = field, visible = true }, 20)) do
    local name = field == 'id' and item.id or nil
    for n, w in ipairs(list) do
      local hit
      if name then hit = name:find(w[2], 1, true) and name:sub(-#w[2]) == w[2]
      else
        for _, t in ipairs({ item.contentDescription or '', item.text or '' }) do
          t = t:lower()
          if w.whole and t == w[2] or not w.whole and t:sub(1, #w[2]) == w[2] then hit = true end
        end
      end
      -- Of the same name, the lowest on the screen: a message can say "Send" too.
      if hit and (not rank or n < rank or n == rank and item.bounds.top > best.bounds.top) then best, rank = item, n end
    end
  end
  return rank, best
end
local function id(name) return { '/' .. name .. '$', '/' .. name } end
local function named(name, whole) return { '^' .. name .. (whole and '$' or ''), name:lower(), whole = whole } end

local function slideUp(item, hold, far)
  local b, d = item.bounds, sf.device.info().screen.density or 3
  if d > 20 then d = d / 160 end
  local x, y = (b.left + b.right) // 2, (b.top + b.bottom) // 2
  local points, slide = {}, 350
  far = math.floor(far * d)
  -- One stroke keeps an even speed, so small moves to and fro make the hold.
  local n = math.max(2, math.min(90, math.ceil(far * hold / slide / 12)))
  for i = 1, n do points[i] = { x = x + (i % 2 == 0 and 6 or -6), y = y } end
  points[#points + 1] = { x = x, y = math.max(0, y - far) }
  return sf.touch.gesture({ { points = points, duration = hold + slide } })
end

local SEND, CANCEL = named('Send', true), named('Cancel', true)

local WHATSAPP = {
  record = { id('accept_incoming_call_view'), id('voice_note_btn'), id('speaker_btn'), id('fab') },
  cancel = { id('decline_incoming_call_view'), id('end_call_btn'), id('voice_note_cancel_btn'), id('voice_note_draft_discard_btn') },
}

local function whatsapp(mode)
  local rank, item
  if mode == 'record' then
    rank, item = look({ SEND, named('Voice message') })
    if rank == 1 then return sf.screen.click(item) end
  end
  local r, i = look(WHATSAPP[mode], 'id')
  if r == 1 then return slideUp(i, 150, 250) end
  if r then return sf.screen.click(i) end
  if item then return sf.screen.click(item) end
  if mode == 'cancel' and look({ SEND }) then     -- newer versions name their button only in words
    local _, bin = look({ named('Cancel'), named('Delete'), named('Discard') })
    if bin then return sf.screen.click(bin) end
  end
  return false
end

local function messenger(mode)
  if mode ~= 'record' then return false end
  local rank, item = look({ SEND, named('Record voice message'), named('Open audio recorder') })
  if not rank then return false end
  if rank > 1 then
    -- It records at once, so what is being said would be in the message.
    pcall(function() sf.speech.stop() end)
    sf.sleep(500)
    item = item:refresh() or item
  end
  return sf.screen.click(item)
end

local function recording()
  return look({ CANCEL, named('Cancel voice recording') }) and look({ SEND }) and true or false
end

local function telegram(mode)
  if mode == 'cancel' then
    local send = look({ SEND })
    local rank, item = look({ named('Cancel voice recording'), named('Stop', true), send and CANCEL or named('Unread Messages'), named('Unread Messages') })
    if not rank then return false end
    if rank == 3 and send then return item:tap() end
    return sf.screen.click(item)
  end
  local rank, item = look({ SEND, named('Go to message'), named('Record voice message'), named('Record video message') })
  if not rank then return false end
  if rank == 1 then return item:tap() end
  if rank == 2 then return sf.screen.click(item) end
  if rank == 4 then                               -- set to video: a short touch changes it to voice
    item:tap()
    sf.sleep(500)
    rank, item = look({ named('Record voice message') })
    if not rank then sf.speak('Voice messages are off in this chat') return true end
  end
  pcall(function() sf.speech.stop() end)
  for _, way in ipairs({ { 600, 250 }, { 900, 120 } }) do
    slideUp(item, way[1], way[2])
    for _ = 1, 4 do
      sf.sleep(150)
      if recording() then return true end
    end
    -- Without its button, something else has opened, such as Android's question for the microphone.
    local again, button = look({ named('Record voice message') })
    if not again then return true end
    item = button
  end
  sf.speak('Recording did not start')
  return true
end

local busy, last = false, -1e9
-- mode: record (or send) and cancel. False, without having waited, when there is nothing to do here.
function M.run(mode)
  if busy or uptime() - last < 700 then return true end   -- one swipe never records and sends
  local app = sf.app()
  local package = app and app.package or ''
  local kind = package:find('^com%.whatsapp') and whatsapp or package:find('^com%.facebook%.') and messenger
    or M.telegram(package) and telegram
  if not kind then return false end
  busy = true
  local ok, done = pcall(kind, mode)
  busy = false
  if not ok then sf.log.warn('voice-message', tostring(done)) sf.playSound('end') return true end
  if done == false then return false end
  last = uptime()
  return true
end

return M
end)()

-- False leaves the gesture to SandFly.
local function run(slot)
  local app = sf.app()
  local map = app and MAPS[SAME[app.package] or '']
  local what = map and map[slot]
  if not what then return false end
  local mode = what:match('^RUN:voice%-message%.(.+)$')
  if mode then return voice.run(mode) end
  return sf.commands.run(what)
end
for _, slot in ipairs({ 'swipeRightThenLeft', 'swipeLeftThenRight' }) do sf.onCommand(slot, function() return run(slot) end) end
