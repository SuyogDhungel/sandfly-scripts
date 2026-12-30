local manifest = {
  id = 'suyog-telegram',
  name = 'Telegram gestures',
  author = 'Suyog Dhungel',
  version = '2',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Voice messages, reply, forward, edit, save and more with swipes in Telegram, Telegraph, Nekogram, OctoGram and other apps like them.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  apps = { 'org.telegram.messenger', 'org.telegram.messenger.web', 'org.telegram.messenger.beta', 'org.telegram.plus', 'ir.ilmili.telegraph', 'tw.nekomimi.nekogram', 'tw.nekomimi.nekogram.beta', 'nekox.messenger', 'xyz.nextalone.nagram', 'it.octogram.android', 'com.exteragram.messenger', 'com.radolyn.ayugram', 'uz.unnarsx.cherrygram', 'it.owlgram.android', 'org.forkgram.messenger', 'it.belloworld.mercurygram', 'cc.sukazyo.nukogram', 'org.vidogram.messenger' },
  permissions = { 'screen', 'actions', 'speech', 'input', 'java' },
  commands = {
    { id = 'swipeLeftThenUp', title = 'Save', gesture = 'swipeLeftThenUp' },
    { id = 'swipeLeftThenDown', title = 'Delete (you confirm)', gesture = 'swipeLeftThenDown' },
    { id = 'swipeRightThenDown', title = 'Actions', gesture = 'swipeRightThenDown' },
    { id = 'swipeRightThenLeft', title = 'Cancel or stop', gesture = 'swipeRightThenLeft' },
    { id = 'swipeLeftThenRight', title = 'Record or send a voice message', gesture = 'swipeLeftThenRight' },
    { id = 'swipeDownThenLeft', title = 'Play or download', gesture = 'swipeDownThenLeft' },
    { id = 'swipeRightThenUp', title = 'Copy or share', gesture = 'swipeRightThenUp' },
    { id = 'swipeDownThenRight', title = 'Edit message', gesture = 'swipeDownThenRight' },
    { id = 'swipeUpThenLeft', title = 'Forward', gesture = 'swipeUpThenLeft' },
    { id = 'swipeUpThenRight', title = 'Reply', gesture = 'swipeUpThenRight' },
    { id = 'twoFingerDoubleTap', title = 'Video call', gesture = 'twoFingerDoubleTap' },
    { id = 'threeFingerSwipeUp', title = 'Read more', gesture = 'threeFingerSwipeUp' },
    { id = 'threeFingerSwipeDown', title = 'Copy', gesture = 'threeFingerSwipeDown' },
    { id = 'threeFingerSwipeLeft', title = 'Delete chat (you confirm)', gesture = 'threeFingerSwipeLeft' },
    { id = 'threeFingerSwipeRight', title = 'Clear history (you confirm)', gesture = 'threeFingerSwipeRight' },
    { id = 'fourFingerSwipeUp', title = 'Pin or unpin', gesture = 'fourFingerSwipeUp' },
    { id = 'fourFingerSwipeDown', title = 'Copy message', gesture = 'fourFingerSwipeDown' },
    { id = 'fourFingerSwipeLeft', title = 'Play speed', gesture = 'fourFingerSwipeLeft' },
    { id = 'twoFingerDoubleTapAndHold', title = 'Voice call or mute', gesture = 'twoFingerDoubleTapAndHold' },
  },
}

-- Which gestures each app has.
local MAPS = {
  ['org.telegram.messenger'] = { ['swipeLeftThenUp'] = 'DO:tm-save', ['swipeLeftThenDown'] = 'DO:tm-delete', ['swipeRightThenDown'] = 'SHOW_CUSTOM_ACTIONS', ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeDownThenLeft'] = 'DO:tm-play', ['swipeRightThenUp'] = 'DO:tm-copy', ['swipeDownThenRight'] = 'DO:tm-edit', ['swipeUpThenLeft'] = 'DO:tm-forward', ['swipeUpThenRight'] = 'SWIPE_LEFT_ON_ITEM' },
  ['ir.ilmili.telegraph'] = { ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['twoFingerDoubleTap'] = 'DO:tg-video', ['threeFingerSwipeUp'] = 'DO:tg-more', ['threeFingerSwipeDown'] = 'COPY', ['threeFingerSwipeLeft'] = 'DO:tg-delchat', ['threeFingerSwipeRight'] = 'DO:tg-clear', ['fourFingerSwipeUp'] = 'DO:tg-pin', ['fourFingerSwipeDown'] = 'DO:tg-copy', ['fourFingerSwipeLeft'] = 'DO:tg-speed', ['twoFingerDoubleTapAndHold'] = 'DO:tg-call' },
}
local SAME = { ['org.telegram.messenger'] = 'org.telegram.messenger', ['org.telegram.messenger.web'] = 'org.telegram.messenger', ['org.telegram.messenger.beta'] = 'org.telegram.messenger', ['org.telegram.plus'] = 'org.telegram.messenger', ['ir.ilmili.telegraph'] = 'ir.ilmili.telegraph', ['tw.nekomimi.nekogram'] = 'org.telegram.messenger', ['tw.nekomimi.nekogram.beta'] = 'org.telegram.messenger', ['nekox.messenger'] = 'org.telegram.messenger', ['xyz.nextalone.nagram'] = 'org.telegram.messenger', ['it.octogram.android'] = 'org.telegram.messenger', ['com.exteragram.messenger'] = 'org.telegram.messenger', ['com.radolyn.ayugram'] = 'org.telegram.messenger', ['uz.unnarsx.cherrygram'] = 'org.telegram.messenger', ['it.owlgram.android'] = 'org.telegram.messenger', ['org.forkgram.messenger'] = 'org.telegram.messenger', ['it.belloworld.mercurygram'] = 'org.telegram.messenger', ['cc.sukazyo.nukogram'] = 'org.telegram.messenger', ['org.vidogram.messenger'] = 'org.telegram.messenger' }
-- The steps of each action: what to look for on the screen and what to press.
local ACTIONS = {
  ['tm-save'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Save', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Save', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Save', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tm-delete'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Delete$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Delete$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Delete$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tm-play'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Play|Pause|Download)', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Play|Pause|Download)', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['tm-copy'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tm-edit'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Edit$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Edit$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Edit$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tm-forward'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Forward$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Forward$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Forward$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tg-video'] = { ['steps'] = { { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Video call', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 } } },
  ['tg-more'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Read more', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Read more', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['tg-delchat'] = { ['steps'] = { { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Delete chat', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 } } },
  ['tg-clear'] = { ['steps'] = { { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Clear history', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 } } },
  ['tg-pin'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tg-copy'] = { ['steps'] = { { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Copy$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Copy$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Copy$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['tg-speed'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = 'speed|^2x', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = 'speed|^2x', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['tg-call'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Mute|Unmute)$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Mute|Unmute)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Call', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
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
-- Viber and Instagram hide their button from screen readers, so its place is worked out from the
-- message box beside it.
-- Whether an app records is asked of Android itself, as buttons of the last recording can stay
-- in what the screen tells: then the second message was never started.
local M = {}

local function uptime()
  local ok, t = pcall(function() return java.import('android.os.SystemClock'):uptimeMillis() end)
  return ok and t or os.time() * 1000
end

-- true or false when Android tells whether some app uses the microphone, else nil.
local function microphone()
  local ok, on = pcall(function()
    local list = java.import('android.app.ActivityThread'):currentApplication():getSystemService('audio'):getActiveRecordingConfigurations()
    for i = 0, list:size() - 1 do
      local source = list:get(i):getClientAudioSource()
      if source ~= 7 and source < 1000 then return true end     -- not a call, nor "Hey Google"
    end
    return false
  end)
  if ok then return on end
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

-- Holds a place, slides up to lock and stays there a moment before it lets go. One stroke has an
-- even speed, so small moves to and fro make both waits.
local function slideFrom(x, y, hold, far)
  local d = sf.device.info().screen.density or 3
  if d > 20 then d = d / 160 end
  far = math.min(math.floor(far * d), y - 40)
  local slide, stay = 350, 200
  local step = math.max(10, far * hold / slide / 60)          -- at most 60 moves for the hold
  local swing = math.min(step, 14)
  local n = math.max(2, math.min(60, math.ceil(far * hold / slide / swing)))
  local points = {}
  for i = 1, n do points[i] = { x = x + (i % 2 == 0 and swing / 2 or -swing / 2), y = y } end
  for i = 1, math.max(2, math.min(30, math.ceil(far * stay / slide / swing))) do
    points[#points + 1] = { x = x + (i % 2 == 0 and swing / 2 or -swing / 2), y = y - far }
  end
  if shell then shell.holding = uptime() + hold + 3000 end    -- the other tools keep away from touches
  return sf.touch.gesture({ { points = points, duration = hold + slide + stay } })
end
local function slideUp(item, hold, far)
  local b = item.bounds
  return slideFrom((b.left + b.right) // 2, (b.top + b.bottom) // 2, hold, far)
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

-- Holds until the app really records, and goes on after the finger is lifted. "seen" is what to
-- go by when Android doesn't tell. A touch that never came through is made again.
local function holdUntilRecording(place, seen, ways)
  pcall(function() sf.speech.stop() end)
  for _, way in ipairs(ways) do
    local x, y = place()
    if not x then return true end                 -- something else has opened, such as a question
    slideFrom(x, y, way[1], way[2])
    local good = 0
    for _ = 1, 8 do
      sf.sleep(150)
      local on = microphone()
      if on == nil then on = seen() end
      good = on and good + 1 or 0
      if good >= 3 then return true end           -- locked: it goes on without the finger
    end
  end
  sf.speak('Recording did not start')
  return true
end

local function middle(item)
  local b = item.bounds
  return (b.left + b.right) // 2, (b.top + b.bottom) // 2
end

local function telegram(mode)
  local on = microphone()
  -- While recording, Send and Cancel have only a text; the Send of a typed message a description.
  local function drawn(name)
    local _, item = look({ named(name, true) })
    return item and not item.contentDescription and item or nil
  end
  if mode == 'cancel' then
    local cancel = on ~= false and drawn('Send') and drawn('Cancel')
    if cancel then return cancel:tap() end
    local rank, item = look({ named('Cancel voice recording'), named('Stop', true), named('Unread Messages') })
    return rank and sf.screen.click(item) or false
  end
  if on ~= false and drawn('Send') then return drawn('Send'):tap() end
  if on then                                      -- it records, and Send is where its button was
    local _, button = look({ named('Record voice message') })
    if button then return button:tap() end
  end
  local rank, item = look({ SEND, named('Go to message'), named('Record voice message'), named('Record video message') })
  if rank == 1 and not item.contentDescription then  -- left over from the last recording
    rank, item = look({ named('Go to message'), named('Record voice message'), named('Record video message') })
    rank = rank and rank + 1
  end
  if not rank then return false end
  if rank <= 2 then return sf.screen.click(item) end
  if rank == 4 then                               -- set to video: a short touch changes it to voice
    item:tap()
    sf.sleep(500)
    rank, item = look({ named('Record voice message') })
    if not rank then sf.speak('Voice messages are off in this chat') return true end
  end
  return holdUntilRecording(function()
    local again, button = look({ named('Record voice message') })
    if again then return middle(button) end
  end, function() return drawn('Send') and drawn('Cancel') and true or false end, { { 600, 200 }, { 800, 250 }, { 1000, 200 } })
end

-- Apps whose button screen readers can't reach. "at" is where it is when nothing on the screen
-- tells: a part of the width of the screen, or so many points right of the message box.
local HIDDEN = {
  ['com.viber.voip'] = { send = { 'send_button', 'btn_send', 'send_message' }, voice = { 'record_voice', 'voice_message', 'btn_ptt', 'record_button' },
    across = 0.917, ways = { { 700, 400 }, { 1100, 450 } } },
  ['com.instagram.android'] = { send = { 'row_thread_composer_direct_send_button', 'row_thread_composer_button_send', 'row_thread_composer_button_send_prism', 'row_thread_composer_send_button_container', 'voice_send_button' },
    voice = { 'row_thread_composer_voice', 'row_thread_composer_button_voice', 'row_thread_composer_mic' }, beside = 24, ways = { { 700, 200 }, { 1000, 250 } } },
}

local function byId(names)
  local list = {}
  for i, n in ipairs(names) do list[i] = id(n) end
  local _, item = look(list, 'id')
  return item
end

-- The message box: the lowest text box on the screen.
local function box()
  local best
  for _, f in ipairs(sf.screen.findAll({ editable = true, visible = true }, 10)) do
    if f.bounds and (not best or f.bounds.top > best.bounds.top) then best = f end
  end
  return best
end

local function place(app)
  local f = box()
  local item = byId(app.voice)
  if item then return middle(item) end
  if not f then return nil end
  -- By name only beside the message box: a voice message in the chat has the same name.
  local _, named_ = look({ named('Voice message'), named('Record'), named('Voice clip'), named('Microphone') })
  if named_ and named_.bounds.bottom > f.bounds.top and named_.bounds.top < f.bounds.bottom then return middle(named_) end
  local info, b = sf.device.info().screen, f.bounds
  local d = info.density or 3
  if d > 20 then d = d / 160 end
  -- A box of several lines grows upwards; the buttons stay at its last line.
  local y = math.max((b.top + b.bottom) // 2, math.floor(b.bottom - 26 * d))
  if app.across then return math.floor(info.width * app.across), y end
  -- An unnamed picture just right of the text is the microphone.
  local first
  for _, i in ipairs(sf.screen.findAll({ kind = 'clickable', visible = true }, 200)) do
    local c = i.bounds
    if c and not i.editable and c.left >= b.right - 60 * d and c.top < y and c.bottom > y and c.right - c.left < 80 * d
      and c.left > (b.left + b.right) // 2 and (not first or c.left < first.bounds.left) then first = i end
  end
  if first then return middle(first) end
  return math.min(math.floor(b.right + app.beside * d), info.width - 20), y
end

local function hidden(app, mode)
  local on = microphone()
  if mode == 'cancel' then
    if not on then return false end
    local _, item = look({ CANCEL, named('Delete'), named('Discard'), named('Trash'), named('Remove') })
    if item then return sf.screen.click(item) end
    return false
  end
  local _, item = look({ SEND, named('Send voice'), named('Send message') })
  item = item or byId(app.send)
  if item then return sf.screen.click(item) end
  local f = box()
  local typed = f and f.text and f.text ~= '' and f.text ~= f.hint and not f.text:find('^Message') and not f.text:find('^Write') and not f.text:find('^Type')
  if on or typed then                             -- Send is where the microphone was
    if not app.across then sf.speak('Send button not found') return true end
    local x, y = place(app)
    if x then return sf.touch.tap(x, y) end
    sf.speak('Send button not found')
    return true
  end
  if not f and not byId(app.voice) then return false end
  return holdUntilRecording(function() return place(app) end, function() return look({ CANCEL, named('Delete'), named('Discard'), SEND }) and true or false end, app.ways)
end

local busy, last = false, -1e9
-- mode: record (or send) and cancel. False, without having waited, when there is nothing to do here.
function M.run(mode)
  if busy and uptime() - busy < 15000 or uptime() - last < 700 then return true end   -- one swipe never records and sends
  local app = sf.app()
  local package = app and app.package or ''
  local kind = package:find('^com%.whatsapp') and whatsapp or package:find('^com%.facebook%.') and messenger
    or HIDDEN[package] and function(m) return hidden(HIDDEN[package], m) end
    or M.telegram(package) and telegram
  if not kind then return false end
  busy = uptime()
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
for _, slot in ipairs({ 'swipeLeftThenUp', 'swipeLeftThenDown', 'swipeRightThenDown', 'swipeRightThenLeft', 'swipeLeftThenRight', 'swipeDownThenLeft', 'swipeRightThenUp', 'swipeDownThenRight', 'swipeUpThenLeft', 'swipeUpThenRight', 'twoFingerDoubleTap', 'threeFingerSwipeUp', 'threeFingerSwipeDown', 'threeFingerSwipeLeft', 'threeFingerSwipeRight', 'fourFingerSwipeUp', 'fourFingerSwipeDown', 'fourFingerSwipeLeft', 'twoFingerDoubleTapAndHold' }) do sf.onCommand(slot, function() return run(slot) end) end
