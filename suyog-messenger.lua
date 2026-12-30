local manifest = {
  id = 'suyog-messenger',
  name = 'Messenger gestures',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Voice messages, calls, microphone and speaker in Messenger with swipes.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  apps = { 'com.facebook.orca' },
  permissions = { 'screen', 'actions', 'speech', 'input' },
  commands = {
    { id = 'swipeRightThenLeft', title = 'Send', gesture = 'swipeRightThenLeft' },
    { id = 'swipeLeftThenRight', title = 'Record or send a voice message', gesture = 'swipeLeftThenRight' },
    { id = 'swipeRightAndHold', title = 'Answer call', gesture = 'swipeRightAndHold' },
    { id = 'swipeLeftAndHold', title = 'Decline or end call', gesture = 'swipeLeftAndHold' },
    { id = 'swipeUpAndHold', title = 'Microphone on or off', gesture = 'swipeUpAndHold' },
    { id = 'swipeDownAndHold', title = 'Microphone on or off', gesture = 'swipeDownAndHold' },
    { id = 'swipeUpThenRightAndHold', title = 'Speaker on or off', gesture = 'swipeUpThenRightAndHold' },
    { id = 'swipeUpThenLeftAndHold', title = 'Speaker on or off', gesture = 'swipeUpThenLeftAndHold' },
    { id = 'swipeDownThenLeftAndHold', title = 'Voice call', gesture = 'swipeDownThenLeftAndHold' },
    { id = 'swipeDownThenRightAndHold', title = 'Video call', gesture = 'swipeDownThenRightAndHold' },
  },
}

-- Which gestures each app has.
local MAPS = {
  ['com.facebook.orca'] = { ['swipeRightThenLeft'] = 'DO:ms-send', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeRightAndHold'] = 'DO:ms-answer', ['swipeLeftAndHold'] = 'DO:ms-end', ['swipeUpAndHold'] = 'DO:ms-mic', ['swipeDownAndHold'] = 'DO:ms-mic', ['swipeUpThenRightAndHold'] = 'DO:ms-speaker', ['swipeUpThenLeftAndHold'] = 'DO:ms-speaker', ['swipeDownThenLeftAndHold'] = 'DO:ms-call', ['swipeDownThenRightAndHold'] = 'DO:ms-video' },
}
local SAME = { ['com.facebook.orca'] = 'com.facebook.orca' }
-- The steps of each action: what to look for on the screen and what to press.
local ACTIONS = {
  ['ms-send'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Send$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Send$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'BACK' }, { ['type'] = 'end_if' } } },
  ['ms-answer'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Answer', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Answer', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'No call to answer' }, { ['type'] = 'end_if' } } },
  ['ms-end'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^End call', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^End call', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else_if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Decline', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Decline', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'No call to end' }, { ['type'] = 'end_if' } } },
  ['ms-mic'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Unmute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Unmute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else_if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Mute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Mute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Microphone button not found' }, { ['type'] = 'end_if' } } },
  ['ms-speaker'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Turn on speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Turn on speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else_if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Turn off speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Turn off speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Speaker button not found' }, { ['type'] = 'end_if' } } },
  ['ms-call'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Start (an )?)?(audio|voice) call', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Start (an )?)?(audio|voice) call', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['ms-video'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Start (a )?)?video ?(call|chat)', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Start (a )?)?video ?(call|chat)', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
}
local shell = {}

local function query(s)
  local q = { kind = s.kind }
  if s.regex then q.matches = s.label else q.contains = s.label end
  if s.field then q.field = s.field == 'state' and 'stateDescription' or s.field end
  if s.kind == 'long_clickable' then q.kind = 'longClickable' end
  return q
end

local function now() return java.import('android.os.SystemClock'):uptimeMillis() end

local function hold(s)
  local item = sf.screen.waitFor(query(s), s.timeout or 3000, 100)
  if not item then return false end
  local b, ms = item.bounds, s.hold or 1000
  local x, y = (b.left + b.right) // 2, (b.top + b.bottom) // 2
  if not s.slide then return sf.touch.longPress(x, y, ms) end
  pcall(function() shell.holding = now() + ms + 2500 end)                -- the other tools keep away from touches until then
  local far = math.floor((s.distance or 100) * (sf.device.info().screen.density or 3))
  if far > 100 then local d = sf.device.info().screen.density or 3; if d > 20 then far = (s.distance or 100) * d // 160 end end
  local dx = s.slide == 'left' and -far or s.slide == 'right' and far or 0
  local dy = s.slide == 'up' and -far or s.slide == 'down' and far or 0
  -- One stroke keeps an even speed, so tiny back-and-forth moves make the hold.
  local slideMs = 300
  local jitter = math.max(2, math.min(90, math.ceil(far * ms / slideMs / 16)))
  local pts = {}
  for i = 1, jitter do pts[i] = { x = x + (i % 2 == 0 and 8 or -8), y = y } end
  pts[#pts + 1] = { x = math.max(0, x + dx), y = math.max(0, y + dy) }
  return sf.touch.gesture({ { points = pts, duration = math.min(10000, ms + slideMs) } })
end

-- Whether a voice message is being recorded: its button has gone, or there is one to send or stop.
local function recording(s)
  for _ = 1, 6 do
    sf.sleep(200)
    if sf.screen.find({ matches = '^(Send|Stop|Pause|Pause recording|Stop recording)$', field = 'description', kind = 'clickable' })
      or not sf.screen.find(query(s)) then return true end
  end
  return false
end

-- Starts a voice message and makes sure of it: holds the button and slides up to lock, then
-- holds with a shorter slide, then clicks as for a screen reader, until the app records.
local function record(s)
  local slow = {}
  for k, v in pairs(s) do slow[k] = v end
  slow.hold, slow.distance = 700, 130          -- short: an unlocked message of a second would be sent
  local ways = {
    function() return hold(s) end,
    function() return hold(slow) end,
    function() local i = sf.screen.find(query(s)) return i and i:click() end,
    function() local i = sf.screen.find(query(s)) return i and i:longClick() end,
  }
  for n, way in ipairs(ways) do
    local ok, did = pcall(way)
    if ok and did and recording(s) then return true end
    sf.log.warn('voice message', 'way ' .. n .. ' did not record', tostring(did))
  end
  sf.speak('Recording did not start')
  return false
end

local function nameOf(s) return table.concat({ s.label or '', tostring(s.regex), s.field or '', s.kind or '' }, '|') end

-- "seen" keeps the item that a test found, so that the tap after it needn't search again.
local function met(tests, seen)
  seen.name = nil
  for _, t in ipairs(tests or {}) do
    local item = t.test == 'item' and sf.screen.find(query(t)) or nil
    local yes = item ~= nil
    if yes then seen.name, seen.item = nameOf(t), item end
    if t['not'] then yes = not yes end
    if not yes then return false end
  end
  return true
end

local function runAction(id)
  local a = ACTIONS[id]
  if not a then sf.playSound('end') return end
  local steps, i, seen = a.steps, 1, {}
  local function skip(from)      -- next branch of the same if
    local depth = 0
    for j = from + 1, #steps do
      local t = steps[j].type
      if t == 'if' then depth = depth + 1
      elseif t == 'end_if' then if depth == 0 then return j end depth = depth - 1
      elseif depth == 0 and (t == 'else_if' or t == 'else') then return j end
    end
    return #steps
  end
  local function toEnd(from)
    local j = from
    repeat j = skip(j) until steps[j].type == 'end_if' or j >= #steps
    return j
  end
  while i <= #steps do
    local s = steps[i]
    if s.type == 'if' then
      local j = i
      while true do
        local b = steps[j]
        if b.type == 'end_if' or b.type == 'else' then break end
        if met(b.condition, seen) then break end
        j = skip(j)
      end
      i = j
    elseif s.type == 'else_if' or s.type == 'else' then i = toEnd(i)
    elseif s.type == 'command' then sf.commands.run(s.command)
    elseif s.type == 'wait' then
      -- Goes on as soon as what comes next is there, instead of always waiting the whole time.
      local after, left = steps[i + 1], math.min(s.ms or 0, 10000)
      if after and after.type == 'tap' then left = math.min(left, 100) end      -- a tap waits for its item itself
      while left > 0 do
        sf.sleep(math.min(left, 100))
        left = left - 100
        if left > 0 and after and after.type == 'if' and met(after.condition, seen) then break end
      end
    elseif s.type == 'speak_text' then sf.speak(s.text)
    elseif s.type == 'tap' then
      local item = seen.name == nameOf(s) and seen.item or sf.screen.waitFor(query(s), s.timeout or 3000, 100)
      seen.name = nil
      if not item or not sf.screen.click(item) then sf.playSound('end') return end
    elseif s.type == 'touch_hold' then
      local start = s.record and record or hold
      if not start(s) then sf.playSound('end') return end
    end
    i = i + 1
  end
end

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
  local id = what:match('^DO:(.+)$')
  if id then return runAction(id) end
  return sf.commands.run(what)
end
for _, slot in ipairs({ 'swipeRightThenLeft', 'swipeLeftThenRight', 'swipeRightAndHold', 'swipeLeftAndHold', 'swipeUpAndHold', 'swipeDownAndHold', 'swipeUpThenRightAndHold', 'swipeUpThenLeftAndHold', 'swipeDownThenLeftAndHold', 'swipeDownThenRightAndHold' }) do sf.onCommand(slot, function() return run(slot) end) end
