local manifest = {
  id = 'suyog-whatsapp',
  name = 'WhatsApp gestures',
  author = 'Suyog Dhungel',
  version = '4',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Record, send and cancel voice messages, answer and end calls in WhatsApp with a swipe.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  apps = { 'com.whatsapp', 'com.whatsapp.w4b' },
  permissions = { 'screen', 'actions', 'speech', 'input', 'java' },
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

local shell = {}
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

-- What the last tries did, for the focus report. No names of people or texts.
local function note(text)
  if not shell then return end
  shell.keyboard = shell.keyboard or {}
  table.insert(shell.keyboard, uptime() % 1000000 .. ' voice ' .. text)
  if #shell.keyboard > 30 then table.remove(shell.keyboard, 1) end
end

local function service() return java.import('io.github.aaron_gh.sandfly.screenreader.SandFlyService'):getInstance() end

-- How many recordings are running, or nil when Android doesn't tell.
local function microphones()
  local ok, count = pcall(function()
    local n = 0
    local list = java.import('android.app.ActivityThread'):currentApplication():getSystemService('audio'):getActiveRecordingConfigurations()
    for i = 0, list:size() - 1 do
      local source = list:get(i):getClientAudioSource()
      if source ~= 7 and source < 1000 then n = n + 1 end       -- not a call, nor "Hey Google"
    end
    return n
  end)
  return ok and count or nil
end

-- Whether an app records. "others" are recordings that ran before and have nothing to do with it.
local others = 0
local function microphone()
  local n = microphones()
  if n then return n > others end
  return nil
end

-- While a script touches the screen, SandFly lets touches through to the app, but only as far down
-- as its own idea of the screen's height, which can leave out the lowest part. A button there, as
-- in chats without a keyboard, was explored instead of pressed. This opens the whole screen.
local function wholeScreen(touch)
  -- First the finger of the swipe itself has to be gone: opened too early, SandFly never hears it
  -- lift, and then holds back every later touch of a script. If it is still waiting, tell it.
  pcall(function()
    local Monitor = java.import('io.github.aaron_gh.sandfly.screenreader.TouchInteractionMonitor')
    for _ = 1, 15 do
      if not Monitor:isFingerDown() then return end
      sf.sleep(100)
    end
    note('finger never lifted')
    local field = Monitor:getDeclaredField('fingerDown')
    field:setAccessible(true)
    field:setBoolean(nil, false)
  end)
  local answer, pipeline, Part, Lock
  local ready = pcall(function()
    local s = service()
    local field = s:getClass():getDeclaredField('pipeline')
    field:setAccessible(true)
    pipeline = field:get(s)
    Part = java.import('io.github.aaron_gh.sandfly.screenreader.Feedback')
    Lock = java.import('io.github.aaron_gh.sandfly.screenreader.Feedback$PassThroughMode$Action').LOCK_PASS_THROUGH
    local b = s:getSystemService('window'):getMaximumWindowMetrics():getBounds()
    local region = java.new(java.import('android.graphics.Region'), 0, 0, b.right, b.bottom)
    pipeline:getFeedbackReturner():returnFeedback(nil, Part:passThroughMode(Lock, region))
  end)
  -- With a limit: a touch whose end is never told would leave the screen open for good, and no
  -- gesture would reach SandFly any more.
  local over, ok, why = false, true, nil
  sf.run(function()
    ok, why = pcall(function() answer = touch() end)
    over = true
  end)
  for _ = 1, 50 do
    if over then break end
    sf.sleep(100)
  end
  if not over then note('touch never ended') end
  if ready then
    pcall(function() pipeline:getFeedbackReturner():returnFeedback(nil, Part:passThroughMode(Lock, java.new(java.import('android.graphics.Region')))) end)
  end
  if not ok then error(why, 0) end
  return answer
end
if shell then shell.wholeScreen = wholeScreen end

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
  return wholeScreen(function() return sf.touch.gesture({ { points = points, duration = hold + slide + stay } }) end)
end
local function slideUp(item, hold, far)
  local b = item.bounds
  return slideFrom((b.left + b.right) // 2, (b.top + b.bottom) // 2, hold, far)
end

local function press(item) return wholeScreen(function() return item:tap() end) end

-- Waits until the microphone is on or off. nil when Android doesn't tell.
local function becomes(want)
  local same = 0
  for _ = 1, 8 do
    sf.sleep(120)
    local on = microphone()
    if on == nil then return nil end
    same = on == want and same + 1 or 0
    if same >= 2 then return true end
  end
  return false
end

local SEND, CANCEL = named('Send', true), named('Cancel', true)

local WHATSAPP = {
  record = { id('accept_incoming_call_view'), id('voice_note_btn'), id('speaker_btn'), id('fab') },
  cancel = { id('decline_incoming_call_view'), id('end_call_btn'), id('call_notification'), id('voice_note_cancel_btn'), id('voice_note_draft_discard_btn'), id('unread_divider_tv') },
}

-- A click, as a double tap makes, and proof that it did something. If not, a touch, and then the
-- double tap itself.
local function clickUntil(item, want)
  local ways = {
    function() return sf.screen.click(item) end,
    function() return press(item:refresh() or item) end,
    function() item:focus() sf.sleep(150) return sf.commands.run('PERFORM_CLICK_ACTION') end,
  }
  for _, way in ipairs(ways) do
    pcall(way)
    if becomes(want) ~= false then return true end
  end
  return false
end

local function whatsapp(mode)
  local rank, item
  if mode == 'record' then
    local on = microphone()
    -- Only by description: a message can have the text "Send", or be a "Voice message".
    rank, item = look({ SEND, named('Voice message', true), named('Voice message, button'), named('Record voice message') }, 'contentDescription')
    if rank == 1 then
      if on then return clickUntil(item, false) or true end
      return sf.screen.click(item)
    end
    local r, i = look(WHATSAPP.record, 'id')
    if r == 2 or not r and item then
      i = i or item
      pcall(function() sf.speech.stop() end)
      if clickUntil(i, true) then return true end
      slideUp(i, 600, 250)
      if becomes(true) == false then sf.speak('Recording did not start') end
      return true
    end
  end
  local r, i = look(WHATSAPP[mode], 'id')
  if r == 1 then return slideUp(i, 150, 250) end
  if r then return sf.screen.click(i) end
  if mode == 'cancel' and look({ SEND }) then     -- newer versions name their button only in words
    local _, bin = look({ named('Cancel'), named('Delete'), named('Discard') })
    if bin then return sf.screen.click(bin) end
  end
  return false
end

local function messenger(mode)
  if mode ~= 'record' then return false end
  local rank, item = look({ SEND, named('Record voice message'), named('Open audio recorder') }, 'contentDescription')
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
  for n, way in ipairs(ways) do
    local x, y = place(n)
    if not x then return nil end                  -- something else has opened, such as a question
    -- Watched while the finger is down too: an app that recorded but didn't lock has sent a short
    -- message when it was let go, and another try would send one more.
    local lifted, good, was = false, 0, false
    sf.run(function() pcall(slideFrom, x, y, way[1], way[2]) lifted = true end)
    for _ = 1, 100 do
      if lifted then break end
      if microphone() then was = true end
      sf.sleep(100)
    end
    for _ = 1, 8 do
      sf.sleep(150)
      local on = microphone()
      if on == nil then on = seen() end
      was = was or on
      good = on and good + 1 or 0
      if good >= 3 then return true, x end        -- locked: it goes on without the finger
    end
    if was then
      sf.speak('It recorded but did not lock. A short message may have been sent')
      return false
    end
  end
  sf.speak('Recording did not start')
  return false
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
    if cancel then return press(cancel) end
    local rank, item = look({ named('Cancel voice recording'), named('Stop', true), named('Unread Messages') })
    return rank and sf.screen.click(item) or false
  end
  local sending = on ~= false and drawn('Send')
  if sending then
    press(sending)
    if becomes(false) ~= false then return true end
  end
  if on then                                      -- it records, and Send is where its button was
    local _, button = look({ named('Record voice message') })
    if button then
      press(button)
      if becomes(false) ~= false then return true end
    end
    if sending then sf.speak('It was not sent') return true end
    -- Nothing was sent, so something else uses the microphone.
    others = microphones() or 0
    note('microphone in use elsewhere ' .. others)
  end
  -- On the list of chats: Saved Messages, as in Jieshuo.
  if look({ named('Open navigation menu') }) and look({ named('New Message', true) }) then
    local _, saved = look({ named('Saved Messages', true) })
    return saved and sf.screen.click(saved) or false
  end
  local rank, item = look({ SEND, named('Go to message'), named('Record voice message'), named('Record video message') })
  note('found ' .. tostring(rank))
  if rank == 1 and not item.contentDescription then  -- left over from the last recording
    rank, item = look({ named('Go to message'), named('Record voice message'), named('Record video message') })
    rank = rank and rank + 1
  end
  if not rank then return false end
  if rank <= 2 then return sf.screen.click(item) end
  if rank == 4 then                               -- set to video: a short touch changes it to voice
    press(item)
    sf.sleep(500)
    rank, item = look({ named('Record voice message') })
    if not rank then sf.speak('Voice messages are off in this chat') return true end
  end
  holdUntilRecording(function()
    local again, button = look({ named('Record voice message') })
    if again then return middle(button) end
  end, function() return drawn('Send') and drawn('Cancel') and true or false end, { { 600, 200 }, { 800, 250 }, { 1000, 200 } })
  return true
end

-- Apps whose button screen readers can't reach. "at" is where it is when nothing on the screen
-- tells: a part of the width of the screen, or so many points right of the message box.
local HIDDEN = {
  ['com.viber.voip'] = { send = { 'send_button', 'btn_send', 'send_message' }, voice = { 'record_voice', 'voice_message', 'btn_ptt', 'record_button' },
    across = 0.917, ways = { { 700, 400 }, { 1100, 450 } } },
  ['com.instagram.android'] = { send = { 'row_thread_composer_direct_send_button', 'row_thread_composer_button_send', 'row_thread_composer_button_send_prism', 'row_thread_composer_send_button_container', 'voice_send_button' },
    voice = { 'row_thread_composer_voice', 'row_thread_composer_button_voice', 'row_thread_composer_mic' }, beside = 24, eyes = true, ends = true, ways = { { 700, 220 }, { 1000, 260 } } },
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

-- Pictures without a name in the row of the message box, from a picture of the screen: columns
-- that aren't of one color, in groups as wide as an icon. Gives their middles, from left to right.
local function icons(from, to, y, d)
  local s = service()
  local got, failed
  s:takeScreenshot(0, s:getMainExecutor(),
    java.proxy('android.accessibilityservice.AccessibilityService$TakeScreenshotCallback', {
      onSuccess = function(_, r) got = r end,
      onFailure = function() failed = true end,
    }))
  for _ = 1, 40 do
    if got or failed then break end
    sf.sleep(50)
  end
  assert(got, 'no picture of the screen')
  local buffer = got:getHardwareBuffer()
  local hard = java.import('android.graphics.Bitmap'):wrapHardwareBuffer(buffer, got:getColorSpace())
  local bmp = hard:copy(java.import('android.graphics.Bitmap$Config').ARGB_8888, false)
  hard:recycle()
  buffer:close()
  local out, first, last = {}, nil, nil
  local function group()
    if first and last - first >= 8 * d and last - first <= 36 * d then out[#out + 1] = (first + last) // 2 end
    first, last = nil, nil
  end
  to = math.min(to, bmp:getWidth() - 1)
  for x = math.max(0, math.floor(from)), math.floor(to), 3 do
    local low, high = 255, 0
    for i = -4, 4 do
      local c = bmp:getPixel(x, math.max(0, math.min(bmp:getHeight() - 1, math.floor(y + i * 2.2 * d))))
      local light = ((c >> 16 & 255) * 3 + (c >> 8 & 255) * 6 + (c & 255)) // 10
      low, high = math.min(low, light), math.max(high, light)
    end
    if high - low > 45 then
      first = first or x
      last = x
    elseif last and x - last > 5 * d then group() end
  end
  group()
  bmp:recycle()
  return out
end

local lastY = {}
local function place(app, package, try)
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
  lastY[package] = y
  if app.eyes then
    -- Where it was when it last worked, else where the first icon after the text is drawn.
    local known = sf.storage.get('voice.x', {})[package .. info.width]
    if known and (try or 1) == 1 then return known, y end
    local from = b.right < info.width * 0.85 and b.right - 6 * d or b.left + (b.right - b.left) * 0.45
    local ok, seen = pcall(icons, from, info.width, y, d)
    if ok and seen[1] then return seen[1], y end
    if not ok then sf.log.warn('voice-message', tostring(seen)) end
  end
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

-- A button that has no name at the end of the row while it records: Send right, the bin left.
local function rowEnd(package, right)
  local info = sf.device.info().screen
  local d = info.density or 3
  if d > 20 then d = d / 160 end
  local y = lastY[package] or math.floor(info.height - 48 * d)
  wholeScreen(function() return sf.touch.tap(right and math.floor(info.width - 30 * d) or math.floor(30 * d), y) end)
  return becomes(false) ~= false
end

local function hidden(app, mode, package)
  local on = microphone()
  if mode == 'cancel' then
    if not on then return false end
    local _, item = look({ CANCEL, named('Delete'), named('Discard'), named('Trash'), named('Remove') })
    if item then return sf.screen.click(item) end
    if app.ends then
      if not rowEnd(package, false) then sf.speak('Cancel button not found') end
      return true
    end
    return false
  end
  local _, item = look({ SEND, named('Send voice'), named('Send message') })
  item = item or byId(app.send)
  if item then return sf.screen.click(item) end
  if on and app.ends then
    if not rowEnd(package, true) then sf.speak('Send button not found') end
    return true
  end
  local f = box()
  local typed = f and f.text and f.text ~= '' and f.text ~= f.hint and not f.text:find('^Message') and not f.text:find('^Write') and not f.text:find('^Type')
  if on or typed then                             -- Send is where the microphone was
    if not app.across then sf.speak('Send button not found') return true end
    local x, y = place(app, package)
    if x then return wholeScreen(function() return sf.touch.tap(x, y) end) end
    sf.speak('Send button not found')
    return true
  end
  if not f and not byId(app.voice) then return false end
  local good, x = holdUntilRecording(function(try) return place(app, package, try) end, function() return look({ CANCEL, named('Delete'), named('Discard'), SEND }) and true or false end, app.ways)
  if app.eyes then
    local all, name = sf.storage.get('voice.x', {}), package .. sf.device.info().screen.width
    if good and x or good == false then all[name] = good and x or nil sf.storage.set('voice.x', all) end
  end
  return true
end

local busy, last = false, -1e9
-- mode: record (or send) and cancel. False, without having waited, when there is nothing to do here.
function M.run(mode)
  if busy and uptime() - busy < 15000 or uptime() - last < 700 then return true end   -- one swipe never records and sends
  local app = sf.app()
  local package = app and app.package or ''
  local kind = package:find('^com%.whatsapp') and whatsapp or package:find('^com%.facebook%.') and messenger
    or HIDDEN[package] and function(m) return hidden(HIDDEN[package], m, package) end
    or M.telegram(package) and telegram
  if not kind then return false end
  busy = uptime()
  others = 0
  -- Buttons drawn by the app itself, as Telegram's Send and Cancel, stay in what Android remembers
  -- of the screen after they have gone. Forget it, so that this looks at the real screen.
  pcall(function() service():clearCache() end)
  note(mode .. ', microphones ' .. tostring(microphones()))
  local ok, done = pcall(kind, mode)
  busy = false
  note('done ' .. tostring(done) .. ', microphones ' .. tostring(microphones()))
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
