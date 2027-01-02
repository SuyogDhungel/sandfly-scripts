local manifest = {
  id = 'suyog-shortcut-swipes',
  name = 'Shortcut swipes',
  author = 'Suyog Dhungel',
  version = '5',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Swipe up or down to end or answer calls, press Cancel or OK, Previous or Next, or any buttons you name, as the shortcut gestures of Jieshuo do.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts#shortcut-swipes',
  permissions = { 'screen', 'actions', 'speech', 'input', 'dialogs', 'java' },
  commands = {
    { id = 'up', title = 'Shortcut swipe up', gesture = 'swipeUp' },
    { id = 'down', title = 'Shortcut swipe down', gesture = 'swipeDown' },
    { id = 'options', title = 'Shortcut swipes', menu = true },
    { id = 'edit', title = 'Shortcut buttons' },
    { id = 'help', title = 'How to use shortcut swipes' },
  },
}

local shell = {}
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

function shell.money(pkg)
  pkg = tostring(pkg):lower()
  for _, w in ipairs({ 'bank', 'wallet', 'esewa', 'khalti', 'imepay', 'ime.pay', 'globalime', 'connectips', 'fonepay', 'payment', '%.pay', 'paisa',
    'finance', 'mbl', 'nabil', 'smartplus', 'adbl', 'trading', 'dgtrade', 'meroshare', 'authenticator', 'otp', 'password', 'bitwarden', 'f1soft', 'moru', 'prabhu' }) do
    if pkg:find(w) then return true end
  end
  return false
end

shell.context, shell.prefs = context, prefs

-- The name that SandFly keeps for its reading control Default, in the language of SandFly.
local function default(value)
  if value == 'Default' then return true end
  local ok, name = pcall(function()
    local ctx = context()
    return ctx:getString(ctx:getResources():getIdentifier('granularity_default', 'string', ctx:getPackageName()))
  end)
  return ok and tostring(name) == value
end

-- WhatsApp's answer and decline buttons are held and slid up.
local function slide(item)
  local b = item.bounds
  local x, y = (b.left + b.right) // 2, (b.top + b.bottom) // 2
  local far = math.floor(250 * (sf.device.info().screen.density or 3))
  local points = { { x = x, y = y }, { x = x, y = y } }
  for i = 1, 10 do points[#points + 1] = { x = x, y = math.max(1, y - far * i // 10) } end
  return sf.touch.gesture({ { points = points, duration = 450 } }) ~= false
end

local tool = (function()
-- Swipe up and swipe down with the navigation type "Default", as in the Jieshuo screen reader, where left and
-- right move and up and down are its shortcut gestures. Read in Jieshuo's own code (version
-- 20261008, class w, methods P and Y): with left and right for moving, up is its left shortcut and
-- down its right one, and they try, in this order:
--   A call, with any navigation type: up declines or ends it, down answers or changes the speaker.
--   The text field that is typed in: the cursor goes back or on by a character.
--   A button name that he added himself: first of all, also in lists.
--   A slider: up is more, down is less.
--   A list: the item above or below.
--   A dialog without a text field: up is its second button (Cancel), down its first (OK).
--   The button names of the setting, anywhere on the screen.
--   The home screen: the page before or after. A web page: the heading before or after.
--   Anything else: the item above or below.
-- With another navigation type, the swipe stays SandFly's: "run" then answers false at once.
-- "run('edit')" is for changing the button names. Without changes, the default names are used.
-- As in Jieshuo, a * before or after a name stands for more text, and A&B is A where B is shown too.
-- Names count in any casing, and only for buttons: what can be pressed, or a text alone in something
-- that can be pressed, but no message, row of a list or text field.
-- Don't put a repeated group with | or repetition in a "matches": SandFly refuses the pattern with an
-- error (Macros.compilePattern), and version 2 pressed nothing at all in a call because of one.
-- OK, Accept and Continue are never pressed in banks and wallets, where they can pay.
-- Version 5, after ideas of Smart Gestures by Adhikari Suman (no code of it): names that count in one app only, a
-- practice mode that says what a swipe would press, an action for when no button is found, and the actions an app
-- puts on an item, such as "Reply", by their name.
local M = {}

M.words = {
  up = { 'Hang up', 'Reject', '*Swipe left to decline*', 'End call', 'Hang up the call', 'Decline voice call', 'Previous', 'Previous track',
    'Navigate up', 'Cancel&Speaker', 'Rewind 10 seconds', 'Decline', 'Cancel', 'Leave call', 'Turn camera off', 'Back' },
  down = { 'Answer', '*Swipe right to answer*', 'Speaker', 'Speaker phone', 'Answer a voice call', 'Next', 'Next track',
    'Fast forward 10 seconds', 'Turn on speakerphone', 'Turn off speakerphone', 'OK', 'Audio source, phone', 'Audio source, speaker',
    'Turn Speaker on', 'Continue', 'Next week', 'Accept' },
}
local PAYS = { ok = true, accept = true, continue = true, confirm = true, pay = true, send = true, submit = true, proceed = true, yes = true, next = true }

-- WhatsApp's own buttons, those Jieshuo looks for, and the actions of the setup that press them the right way.
local WHATSAPP = {
  up = { { 'decline_incoming_call_view', 'wa-cancel' }, { 'end_call_btn', 'wa-cancel' }, { 'footer_end_call_btn' }, { 'end_call_button' } },
  down = { { 'accept_incoming_call_view', 'wa-record' }, { 'speaker_btn' }, { 'audio_route_button' } },
}

-- Which of a call screen's buttons a name is: 1 comes before 2. A button that answers or declines with a
-- message is neither.
local CALL = {}
function CALL.up(t)
  if #t > 60 then return nil end
  if t:find('swipe left to decline', 1, true) then return 1 end
  if t:find('message', 1, true) or t:find('reply', 1, true) then return nil end
  if t:find('^hang ?up') or t:find('^reject') or t:find('^decline') or t:find('^leave call') or t:find('^end call') or t:find('^end %a+ call')
    or t == 'end' or t == 'leave' then return 1 end
end
function CALL.down(t, m)
  if #t > 60 then return nil end
  if t:find('swipe right to answer', 1, true) then return 1 end
  if t:find('message', 1, true) or t:find('reply', 1, true) then return nil end
  if t:find('^answer') or t == 'accept' or t:find('^accept %a* ?call') then return 1 end
  if m ~= 1 and (t:find('speaker', 1, true) or t:find('^audio source') or t:find('^audio output') or t:find('^audio route')) then return 2 end
end

local store
local function control()
  local ok, value = pcall(function()
    store = store or shell.prefs()
    return store:getString('pref_current_selector_setting_key', '')
  end)
  if not ok then store = nil end
  return ok and tostring(value) or ''
end

local function mode()
  local ok, m = pcall(function() return shell.context():getSystemService('audio'):getMode() end)
  return ok and m or 0
end

-- Also in the log of this script, with the app. Only what was pressed for: no names from the screen.
local function log(what)
  if shell.log then shell.log('shortcut', what) end
  pcall(function() local a = sf.app() sf.log.info('shortcut', a and a.package or '?', what) end)
end

local function trim(t) return (tostring(t):gsub('^%s+', ''):gsub('%s+$', '')) end

-- Small letters, also for the Latin, Greek and Cyrillic letters that Lua itself doesn't know.
local function fold(t)
  t = trim(t):lower():gsub('%s+', ' ')
  if not t:find('[\195-\209]') then return t end
  local ok, small = pcall(function()
    return (t:gsub('[\195-\209][\128-\191]', function(c)
      local n = utf8.codepoint(c)
      if n >= 0xC0 and n <= 0xDE and n ~= 0xD7 or n >= 0x391 and n <= 0x3A9 or n >= 0x410 and n <= 0x42F then return utf8.char(n + 32) end
      if n >= 0x400 and n <= 0x40F then return utf8.char(n + 80) end
      if (n >= 0x100 and n <= 0x137 or n >= 0x14A and n <= 0x177) and n % 2 == 0 then return utf8.char(n + 1) end
      if (n >= 0x139 and n <= 0x148 or n >= 0x179 and n <= 0x17E) and n % 2 == 1 then return utf8.char(n + 1) end
      return c
    end))
  end)
  return ok and small or t
end

local function label(i)
  for _, t in ipairs({ i.contentDescription or '', i.text or '', i.tooltip or '' }) do if trim(t) ~= '' then return t end end
end

-- Presses, and says the name. "done" tells later whether it worked, where that can be known.
local function press(item, what)
  if not item then return false end
  local target = item.press or item
  local name = item.name or label(item)
  if sf.storage.get('shortcuttry', false) and not what:find('^call') then
    sf.speak('Would press ' .. tostring(name or 'a button'))
    return true
  end
  log(what)
  if not sf.screen.click(target) and not (target.tap and target:tap()) then return false end
  if name and name ~= '' and #name <= 160 then sf.speak(name) end
  return true
end

-- What to press for an item with a name that fits, or nil when it is no button.
local function button(i)
  if i.editable or i.enabled == false then return nil end
  local class = tostring(i.className or '')
  local real = class:find('Button') or i.role == 'button' or i.role == 'image_button' or i.checkable
  if i.clickable then
    if not real and i.longClickable and class:find('TextView') then return nil end      -- a message
    return i
  end
  if real then return i end
  -- A text in something that can be pressed, when it is all that is in it.
  local own, at = fold(label(i) or ''), i
  for _ = 1, 3 do
    at = at.parent and at:parent()
    if not at or at.scrollable then return nil end
    if at.clickable then
      if at.longClickable or at.enabled == false then return nil end
      local ok, inside = pcall(function() return at:findAll({ matches = '\\S' }, 6) end)
      for _, x in ipairs(ok and inside or {}) do
        local t = fold(label(x) or '')
        if t ~= '' and t ~= own then return nil end
      end
      return at
    end
  end
end

-- The names a button can go by: its texts, and what stands before a comma, as in "Speaker, off".
local function names(i)
  local out = {}
  for _, t in ipairs({ i.contentDescription or '', i.text or '', i.tooltip or '' }) do
    t = fold(t)
    if t ~= '' then
      out[#out + 1] = t
      local first = trim(t:match('^([^,;:.(]+)') or '')
      if first ~= '' and first ~= t then out[#out + 1] = first end
    end
  end
  return out
end

-- An incoming call can be a small window over another app, so all windows are looked through.
local function roots()
  local out = {}
  local ok, list = pcall(sf.screen.windows)
  for _, w in ipairs(ok and list or {}) do if w.root and w.root.find then out[#out + 1] = w.root end end
  return out
end

local function call(way, m)
  for _, root in ipairs(roots()) do
    if tostring(root.packageName or ''):find('^com%.whatsapp') then
      for _, w in ipairs(WHATSAPP[way]) do
        local item = root:find({ contains = 'id/' .. w[1], field = 'id' })
        if item and w[2] then return slide(item) end
        if item then return press(item, 'call ' .. way) end
      end
    end
  end
  local best, rank
  for _, root in ipairs(roots()) do
    local ok, list = pcall(function()
      return root:findAll({ matches = way == 'up' and 'hang ?up|reject|decline|end|leave' or 'answer|accept|speaker|audio (source|output|route)', visible = true }, 60)
    end)
    for _, i in ipairs(ok and list or {}) do
      for _, t in ipairs(names(i)) do
        local r = CALL[way](t, m)
        if r and (not rank or r < rank) then
          local target = button(i)
          if target then best, rank = { press = target, name = label(i) }, r end
        end
      end
    end
  end
  if best and press(best, 'call ' .. way) then
    -- Some call screens take a press and do nothing: then through Android.
    if m == 1 and (way == 'up' or rank == 1) then
      sf.sleep(900)
      if mode() == 1 then sf.commands.run(way == 'up' and 'END_CALL' or 'ANSWER_CALL') end
    end
    return true
  end
  log('call ' .. way .. ': no button, audio mode ' .. m)
  -- A phone call, with no button on the screen: through Android, as Jieshuo does.
  if m == 1 or (m == 2 and way == 'up') then
    log('phone call ' .. way)
    sf.commands.run(way == 'up' and 'END_CALL' or 'ANSWER_CALL')
    return true
  end
  return false
end

-- What the item is in: 'list', 'web' or nil.
local function around(item)
  local at = item
  for _ = 1, 12 do
    at = at:parent()
    if not at then return nil end
    local class = tostring(at.className or '')
    if class:find('WebView') then return 'web' end
    if class:find('RecyclerView') or class:find('ListView') or class:find('GridView') then return 'list' end
    if at.scrollable and not class:find('Pager') and not class:find('Horizontal') then return 'list' end
  end
end

local function dialog(way, pkg)
  if shell.money(pkg) then return false end
  local item = sf.screen.find({ contains = way == 'up' and 'android:id/button2' or 'android:id/button1', field = 'id', visible = true })
  if not item or sf.screen.find({ editable = true, visible = true }) then return false end
  return press(item, 'dialog ' .. way)
end

function M.list(way)
  local own = sf.storage.get('shortcutwords', {})[way]
  return own and #own > 0 and own or M.words[way]
end

-- A name of the list in parts: the name, its stars, and the name that has to be shown as well, if any.
local function parts(word)
  local first, second = word:match('^(.-)&(.+)$')
  local name = trim(first or word)
  local open, close = name:sub(1, 1) == '*', #name > 1 and name:sub(-1) == '*'
  name = trim(name:gsub('^%*', ''):gsub('%*$', ''))
  if name == '' then return nil end
  return name, open, close, second and trim(second) or nil
end

local function safe(name) return (name:gsub('[%^%$%(%)%%%.%[%]%*%+%-%?{}|\\]', '\\%0'):gsub('%s+', '\\s+')) end

local function fits(texts, word)
  local name, open, close = parts(word)
  if not name then return false end
  name = fold(name)
  for _, text in ipairs(texts) do
    if open and close and text:find(name, 1, true) or open and not close and text:sub(-#name) == name
      or close and not open and text:sub(1, #name) == name or text == name then return true end
  end
  return false
end

-- Presses the first name of the list that is a button on the screen.
local function named(way, pkg, list)
  local money, words, any = shell.money(pkg), {}, {}
  for _, w in ipairs(list) do
    local name = parts(w)
    if name and not (money and PAYS[fold(name)]) then words[#words + 1] = w any[#any + 1] = safe(name) end
  end
  if #words == 0 then return false end
  local found = {}
  for _, i in ipairs(sf.screen.findAll({ matches = '(' .. table.concat(any, '|') .. ')', visible = true }, 200)) do
    found[#found + 1] = { item = i, texts = names(i) }
  end
  for _, w in ipairs(words) do
    for _, f in ipairs(found) do
      if fits(f.texts, w) then
        if f.press == nil then f.press = button(f.item) or false end
        local also = select(4, parts(w))
        if f.press and (not also or sf.screen.find({ contains = also, visible = true }))
          and press({ press = f.press, name = label(f.item) }, 'button ' .. way) then return true end
      end
    end
  end
  return false
end

-- The names he added himself.
local function added(way)
  local out, usual = {}, {}
  for _, w in ipairs(M.words[way]) do usual[fold(w)] = true end
  for _, w in ipairs(sf.storage.get('shortcutwords', {})[way] or {}) do if not usual[fold(w)] then out[#out + 1] = w end end
  return out
end

-- Those for this app only. They come before all others.
local function ofApp(way, pkg) return ((sf.storage.get('shortcutapps', {})[pkg]) or {})[way] or {} end

-- An action the app puts on the focused item, by the names he added.
local function itemAction(item, list)
  if not item or item.password or #list == 0 then return false end
  for _, w in ipairs(list) do
    for _, a in ipairs(item.actions or {}) do
      if type(a) == 'table' and a.id and a.label and fits({ fold(a.label) }, w) then
        if sf.storage.get('shortcuttry', false) then sf.speak('Would choose ' .. a.label) return true end
        log('item action')
        if item:perform(a.id) then sf.speak(a.label) return true end
      end
    end
  end
  return false
end

M.otherwise = { { value = '', label = 'The item above or below' }, { value = 'SCROLL_BACK', label = 'Scroll back' }, { value = 'SCROLL_FORWARD', label = 'Scroll forward' },
  { value = 'PREVIOUS_TRACK', label = 'Previous track' }, { value = 'NEXT_TRACK', label = 'Next track' }, { value = 'MEDIA_CONTROL', label = 'Play or pause' },
  { value = 'BACK', label = 'Back' }, { value = 'HOME', label = 'Home' }, { value = 'OVERVIEW', label = 'Recent apps' }, { value = 'READ_FROM_TOP', label = 'Read from top' },
  { value = 'READ_FROM_CURRENT', label = 'Read from here' }, { value = 'SPEAK_CURRENT_TIME', label = 'Speak the time' } }

-- YouTube's short videos.
local function short(way, pkg)
  if pkg ~= 'com.google.android.youtube' and pkg ~= 'anddea.yrf.tube' then return false end
  return press(sf.screen.find({ contains = way == 'up' and 'reel_prev_reel_button' or 'reel_next_reel_button', field = 'id' }), 'short ' .. way)
end

local function homePage(way, pkg)
  if not pkg:find('launcher', 1, true) then return false end
  local pages = sf.screen.find({ contains = 'id/workspace', field = 'id' })
  return pages ~= nil and pages:perform(way == 'up' and 'scrollBackward' or 'scrollForward') == true
end

local function go(way)
  if sf.storage.get('shortcutsoff', false) then return false end
  local app = sf.app()
  local pkg = app and app.package or ''
  local m = mode()
  if m >= 1 and m <= 3 then
    if m ~= 1 and (named(way, pkg, ofApp(way, pkg)) or named(way, pkg, added(way))) or call(way, m) then return true end
  end
  if not default(control()) then return false end
  local item = sf.screen.focused()
  local place
  if item then
    if item.editable and item.focused then
      item:moveCursor('character', way == 'up' and 'previous' or 'next')
      return true
    end
  end
  if named(way, pkg, ofApp(way, pkg)) or named(way, pkg, added(way)) then return true end
  if itemAction(item, ofApp(way, pkg)) or itemAction(item, added(way)) then return true end
  if item then
    if item.range and tostring(item.className or ''):find('SeekBar') then
      item:perform(way == 'up' and 'scrollForward' or 'scrollBackward')
      return true
    end
    place = around(item)
  end
  if place ~= 'list' then
    if short(way, pkg) or dialog(way, pkg) or named(way, pkg, M.list(way)) or homePage(way, pkg) then return true end
    if place == 'web' and item:nextHtmlElement('HEADING', way == 'up' and 'previous' or 'next') then return true end
  end
  local other = place ~= 'list' and sf.storage.get('shortcutelse', {})[way] or ''
  sf.commands.run(other ~= '' and other or way == 'up' and 'MOVE_TO_ITEM_ABOVE' or 'MOVE_TO_ITEM_BELOW')
  return true
end

----------------------------------------------------------------- own names
local scope                                       -- { package, label } while the names of one app are shown
local function shown(way) if scope then return ofApp(way, scope.package) end return M.list(way) end
local function keep(way, words)
  local name = scope and 'shortcutapps' or 'shortcutwords'
  local all = sf.storage.get(name, {})
  if scope then
    all[scope.package] = all[scope.package] or {}
    all[scope.package][way] = #words > 0 and words or nil
    if next(all[scope.package]) == nil then all[scope.package] = nil end
  else all[way] = words end
  sf.storage.set(name, all)
end

local function copy(list) local out = {} for i, w in ipairs(list) do out[i] = w end return out end

local function add(way, word)
  word = trim(word or '')
  if word == '' then return end
  local words = copy(shown(way))
  for _, w in ipairs(words) do if fold(w) == fold(word) then sf.speak(word .. ' is already in the list') return end end
  table.insert(words, 1, word)                               -- what is added counts before the rest
  keep(way, words)
  sf.speak(word .. ' added')
end

M.about = {
  on = 'Swipe up and down press the buttons listed here.',
  try = 'A swipe only says what it would press, and presses nothing. Calls are not affected.',
  only = 'The lists below now hold names for this app only. They come before the general names.',
}

-- One screen: the switches, then the names. No name has a box of its own to tick.
local function edit()
  -- The button that had the focus, before the window takes the focus.
  local ok, item = pcall(sf.screen.focused)
  local here = ok and item and label(item) or nil
  here = here and trim(here) or nil
  if here == '' or here and #here > 80 then here = nil end
  local fine, app = pcall(sf.app)
  app = fine and app and app.package and { package = app.package, label = app.label or app.package } or nil
  scope = nil
  local form
  local function rows(way)
    local out = {}
    for i, w in ipairs(shown(way)) do out[i] = { value = tostring(i), label = w } end
    return out
  end
  local function fresh() for _, way in ipairs({ 'up', 'down' }) do form:set(way, { items = rows(way) }) end end
  local function switch(key, text, value, set)
    return { type = 'switch', id = key, label = text, value = value, onChange = function(on) set(on) sf.speak((on and 'On. ' or 'Off. ') .. (on and M.about[key] or '')) end }
  end
  local items = {
    switch('on', 'Use shortcut swipes', not sf.storage.get('shortcutsoff', false), function(on) if on then sf.storage.remove('shortcutsoff') else sf.storage.set('shortcutsoff', true) end end),
    switch('try', 'Practice: say the button, press nothing', sf.storage.get('shortcuttry', false), function(on) sf.storage.set('shortcuttry', on) end),
  }
  if app then items[#items + 1] = switch('only', 'Names for ' .. app.label .. ' only', false, function(on) scope = on and app or nil fresh() end) end
  for _, way in ipairs({ 'up', 'down' }) do
    items[#items + 1] = { type = 'heading', label = 'Swipe ' .. way .. ' presses the first of these on the screen' }
    items[#items + 1] = { type = 'button', id = 'add' .. way, label = 'Add a button name to swipe ' .. way, onClick = function()
      add(way, sf.ui.prompt('Button name, as SandFly reads it', { hint = 'Name' })) fresh() end }
    if here then
      items[#items + 1] = { type = 'button', id = 'here' .. way, label = 'Add ' .. here .. ' to swipe ' .. way, onClick = function() add(way, here) fresh() end }
    end
    items[#items + 1] = { type = 'items', id = way, items = rows(way), empty = 'No names yet', onSelect = function(value)
      local words = copy(shown(way))
      local n = math.tointeger(tonumber(value))
      if not n or not words[n] or not sf.ui.confirm('Remove ' .. words[n] .. '?', { title = 'Swipe ' .. way, ok = 'Remove' }) then return end
      if #words == 1 and not scope then sf.speak('The last name stays. Add another first') return end
      local gone = table.remove(words, n)
      keep(way, words)
      fresh()
      sf.speak(gone .. ' removed')
    end }
    local function other()
      local now = sf.storage.get('shortcutelse', {})[way] or ''
      for _, x in ipairs(M.otherwise) do if x.value == now then return 'Swipe ' .. way .. ' when no button is found: ' .. x.label end end
    end
    items[#items + 1] = { type = 'button', id = 'else' .. way, label = other(), onClick = function()
      local v = sf.ui.choose('Swipe ' .. way .. ' when no button is found', M.otherwise)
      if v == nil then return end
      local all = sf.storage.get('shortcutelse', {})
      all[way] = v ~= '' and v or nil
      sf.storage.set('shortcutelse', all)
      form:set('else' .. way, { label = other() })
    end }
  end
  items[#items + 1] = { type = 'button', id = 'reset', label = 'Use the default names', onClick = function()
    if not sf.ui.confirm('Remove your own names, also those for single apps, and use the default ones?', { title = 'Shortcut buttons' }) then return end
    sf.storage.remove('shortcutwords')
    sf.storage.remove('shortcutapps')
    fresh()
    sf.speak('Default names are used')
  end }
  form = sf.ui.window({ title = 'Shortcut buttons', items = items })
end

function M.run(what)
  if what == 'edit' then edit() return true end
  return go(what)
end

return M
end)()

local HELP = [[Swipe up and swipe down with one finger now do what fits the place, while the reading control is Default.

Calls: up ends or declines, down answers or changes the speaker. This works with every reading control.
Text field: up and down move the cursor by a character.
Slider: up is more, down is less.
List: up and down go to the item above or below.
Dialog: up is Cancel, down is OK.
Players and other screens: up presses Previous or Rewind, down presses Next or Fast forward, when the screen has such a button.
Home screen: the page before or after. Web page: the heading before or after.
Anywhere else: the item above or below.

Your own buttons: open the SandFly menu and choose Shortcut swipes, then Shortcut buttons. Choose Add a button name to swipe up or down, or add the button you were on. Your own names come first, also in lists. Capital or small letters make no difference, and only buttons are pressed. A star before or after a name stands for more text, as in Skip*. Double-tap a name to remove it. If you add nothing, the default names are used. The switch at the top turns all of it on or off.

The default names have Back and Navigate up for swipe up, so outside a list it can leave a screen. Remove them if you do not want that.

In banks and wallets, OK, Accept, Continue and the like are never pressed.

To use another reading control, swipe up then down, or down then up, as usual. The swipes then belong to SandFly again.

One app only: turn on Names for this app only at the top of Shortcut buttons, and add names. They come before all others there.
Actions of an app: a name can also be an action the app puts on the item, such as Reply.
Practice: with this switch on, a swipe only says what it would press.
No button found: choose for each swipe what it does then, such as scroll, next track or back.

To read this again, choose Shortcut swipes in the SandFly menu, then How to use shortcut swipes.]]

local function turnOn()
  local p = prefs()
  if not p:getBoolean('pref_selector_granularity_key', false) then
    p:edit():putBoolean('pref_selector_granularity_key', true):commit()
    sf.sleep(500)
  end
  sf.commands.run('SET_READING_CONTROL:pref_selector_granularity_key')
end

sf.onCommand('up', function() return tool.run('up') end)
sf.onCommand('down', function() return tool.run('down') end)
sf.onCommand('edit', function() tool.run('edit') end)
sf.onCommand('help', function() sf.ui.text('Shortcut swipes', HELP) end)
sf.onCommand('options', function()
  local what = sf.ui.choose('Shortcut swipes', {{ {{ value = 'edit', label = 'Shortcut buttons' }}, {{ value = 'help', label = 'How to use shortcut swipes' }} }})
  if what == 'edit' then tool.run('edit') elseif what == 'help' then sf.ui.text('Shortcut swipes', HELP) end
end)

-- Once, after it is installed. Dialogs can't open on SandFly's own screens, so it waits for another.
sf.run(function()
  if sf.storage.get('told', false) then return end
  local spoken
  for _ = 1, 600 do
    local ok, app = pcall(sf.app)
    if ok and app and app.package and app.package ~= 'com.android.systemui' and app.package ~= context():getPackageName() then
      local shown = pcall(sf.ui.text, 'Shortcut swipes', HELP)
      if shown then
        sf.storage.set('told', true)
        if sf.ui.confirm('Use the reading control Default now, so that swipe up and down work as shortcuts?', { title = 'Shortcut swipes', ok = 'Yes', cancel = 'Not now' }) then turnOn() end
        return
      end
    elseif not spoken then
      spoken = true
      pcall(sf.speak, 'Shortcut swipes is installed. Go to the home screen to read how to use it')
    end
    sf.sleep(2000)
  end
end)
