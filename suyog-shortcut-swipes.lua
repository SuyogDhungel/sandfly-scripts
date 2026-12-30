local manifest = {
  id = 'suyog-shortcut-swipes',
  name = 'Shortcut swipes',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Swipe up or down to end or answer calls, press Cancel or OK, Previous or Next, or any buttons you name, as the shortcut gestures of Jieshuo do.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts#shortcut-swipes',
  permissions = { 'screen', 'actions', 'speech', 'input', 'dialogs', 'java' },
  commands = {
    { id = 'up', title = 'Shortcut swipe up', gesture = 'swipeUp' },
    { id = 'down', title = 'Shortcut swipe down', gesture = 'swipeDown' },
    { id = 'edit', title = 'Shortcut buttons', menu = true },
    { id = 'help', title = 'How to use shortcut swipes', menu = true },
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
--   A slider: up is more, down is less.
--   A list: the item above or below.
--   A dialog without a text field: up is its second button (Cancel), down its first (OK).
--   The button names of the setting, anywhere on the screen.
--   The home screen: the page before or after. A web page: the heading before or after.
--   Anything else: the item above or below.
-- With another navigation type, the swipe stays SandFly's: "run" then answers false at once.
-- "run('edit')" is for changing the button names. Without changes, the default names are used.
-- As in Jieshuo, a * before or after a name stands for more text, and A&B is A where B is shown too.
-- OK, Accept and Continue are never pressed in banks and wallets, where they can pay.
local M = {}

M.words = {
  up = { 'Hang up', 'Reject', '*Swipe left to decline*', 'End call', 'Hang up the call', 'Decline voice call', 'Previous', 'Previous track',
    'Navigate up', 'Cancel&Speaker', 'Rewind 10 seconds', 'Decline', 'Cancel', 'Leave call', 'Turn camera off', 'Back' },
  down = { 'Answer', '*Swipe right to answer*', 'Speaker', 'Speaker phone', 'Answer a voice call', 'Next', 'Next track',
    'Fast forward 10 seconds', 'Turn on speakerphone', 'Turn off speakerphone', 'OK', 'Audio source, phone', 'Audio source, speaker',
    'Turn Speaker on', 'Continue', 'Next week', 'Accept' },
}
local PAYS = { ok = true, accept = true, continue = true, confirm = true, pay = true, send = true, submit = true, proceed = true, yes = true, next = true }

local CALL = {
  up = { [[^(hang ?up( the call)?|reject( call)?|decline( voice| video)?( call)?|end( voice| video)? call|leave call|.*swipe left to decline.*)$]] },
  down = { [[^(answer( a| voice| video)*( call)?|accept( call)?|.*swipe right to answer.*)$]],
    [[^(speaker( ?phone)?( on| off)?|turn (on|off) speaker( ?phone)?|turn speaker( ?phone)? (on|off)|audio source, (phone|speaker))$]] },
}
-- WhatsApp's own buttons, those Jieshuo looks for, and the actions of the setup that press them the right way.
local WHATSAPP = {
  up = { { 'decline_incoming_call_view', 'wa-cancel' }, { 'end_call_btn', 'wa-cancel' }, { 'footer_end_call_btn' }, { 'end_call_button' } },
  down = { { 'accept_incoming_call_view', 'wa-record' }, { 'speaker_btn' }, { 'audio_route_button' } },
}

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

local function log(what) if shell.log then shell.log('shortcut', what) end end

local function press(item, what)
  if not item then return false end
  local name = item.contentDescription or item.text
  log(what)
  if not sf.screen.click(item) then return false end
  if name and name ~= '' and #name <= 160 then sf.speak(name) end
  return true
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
  for _, words in ipairs(CALL[way]) do
    for _, root in ipairs(roots()) do
      local item = root:find({ matches = words, kind = 'clickable', visible = true })
      if item then return press(item, 'call ' .. way) end
    end
  end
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

local function trim(t) return (tostring(t):gsub('^%s+', ''):gsub('%s+$', '')) end

function M.list(way)
  local own = sf.storage.get('shortcutwords', {})[way]
  return own and #own > 0 and own or M.words[way]
end

-- A name of the list as a pattern, with the name that has to be shown as well, if any.
local function pattern(word)
  local first, second = word:match('^(.-)&(.+)$')
  local name = trim(first or word)
  local open, close = name:sub(1, 1) == '*', #name > 1 and name:sub(-1) == '*'
  name = trim(name:gsub('^%*', ''):gsub('%*$', ''))
  if name == '' then return nil end
  local safe = name:gsub('[%^%$%(%)%%%.%[%]%*%+%-%?{}|\\]', '\\%0')
  return (open and '.*' or '') .. safe .. (close and '.*' or ''), second and trim(second) or nil, name
end

local function fits(text, word)
  text = trim(text or ''):lower()
  local name = trim(word:match('^(.-)&') or word):lower()
  local open, close = name:sub(1, 1) == '*', #name > 1 and name:sub(-1) == '*'
  name = trim(name:gsub('^%*', ''):gsub('%*$', ''))
  if text == '' or name == '' then return false end
  if open and close then return text:find(name, 1, true) ~= nil end
  if open then return text:sub(-#name) == name end
  if close then return text:sub(1, #name) == name end
  return text == name
end

local function named(way, pkg)
  local money, words, parts = shell.money(pkg), {}, {}
  for _, w in ipairs(M.list(way)) do
    local p, _, name = pattern(w)
    if p and not (money and PAYS[name:lower()]) then words[#words + 1] = w parts[#parts + 1] = p end
  end
  if #parts == 0 then return false end
  local found = sf.screen.findAll({ matches = '^\\s*(' .. table.concat(parts, '|') .. ')\\s*$', kind = 'clickable', visible = true }, 20)
  if #found == 0 then return false end
  for _, w in ipairs(words) do                               -- the first name of the list counts first
    for _, i in ipairs(found) do
      if fits(i.contentDescription, w) or fits(i.text, w) then
        local also = select(2, pattern(w))
        if not also or sf.screen.find({ contains = also, visible = true }) then return press(i, 'button ' .. way) end
      end
    end
  end
  return false
end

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
  local app = sf.app()
  local pkg = app and app.package or ''
  local m = mode()
  if m >= 1 and m <= 3 and call(way, m) then return true end
  if not default(control()) then return false end
  local item = sf.screen.focused()
  local place
  if item then
    if item.editable and item.focused then
      item:moveCursor('character', way == 'up' and 'previous' or 'next')
      return true
    end
    if item.range and tostring(item.className or ''):find('SeekBar') then
      item:perform(way == 'up' and 'scrollForward' or 'scrollBackward')
      return true
    end
    place = around(item)
  end
  if place ~= 'list' then
    if short(way, pkg) or dialog(way, pkg) or named(way, pkg) or homePage(way, pkg) then return true end
    if place == 'web' and item:nextHtmlElement('HEADING', way == 'up' and 'previous' or 'next') then return true end
  end
  sf.commands.run(way == 'up' and 'MOVE_TO_ITEM_ABOVE' or 'MOVE_TO_ITEM_BELOW')
  return true
end

----------------------------------------------------------------- own names
local function keep(way, words)
  local all = sf.storage.get('shortcutwords', {})
  all[way] = words
  sf.storage.set('shortcutwords', all)
end

local function copy(list) local out = {} for i, w in ipairs(list) do out[i] = w end return out end

local function add(way, word)
  word = trim(word or '')
  if word == '' then return end
  local words = copy(M.list(way))
  for _, w in ipairs(words) do if w:lower() == word:lower() then sf.speak(word .. ' is already in the list') return end end
  table.insert(words, 1, word)                               -- what is added counts before the rest
  keep(way, words)
  sf.speak(word .. ' added')
end

local function edit()
  -- The button that had the focus, before the dialogs take the focus.
  local ok, item = pcall(sf.screen.focused)
  local here = ok and item and (item.contentDescription or item.text) or nil
  here = here and trim(here) or nil
  if here == '' or here and #here > 80 then here = nil end
  while true do
    local way = sf.ui.choose('Shortcut buttons', { { value = 'up', label = 'Swipe up, ' .. #M.list('up') .. ' names' },
      { value = 'down', label = 'Swipe down, ' .. #M.list('down') .. ' names' }, { value = 'reset', label = 'Use the default names' } })
    if not way then return end
    if way == 'reset' then
      if sf.ui.confirm('Remove your own names and use the default ones?', { title = 'Shortcut buttons' }) then
        sf.storage.remove('shortcutwords')
        sf.speak('Default names are used')
      end
    else
      while true do
        local choices = { { value = 'add', label = 'Add a button name' } }
        if here then choices[2] = { value = 'here', label = 'Add the focused button: ' .. here } end
        for i, w in ipairs(M.list(way)) do choices[#choices + 1] = { value = i, label = w } end
        local pick = sf.ui.choose('Swipe ' .. way .. ' presses the first of these it finds', choices)
        if not pick then break end
        if pick == 'add' then add(way, sf.ui.prompt('Button name, as SandFly reads it', { hint = 'Name' }))
        elseif pick == 'here' then add(way, here)
        else
          local words = copy(M.list(way))
          if sf.ui.confirm('Remove ' .. words[pick] .. '?', { title = 'Swipe ' .. way, ok = 'Remove' }) then
            if #words == 1 then sf.speak('The last name stays. Add another first')
            else
              local gone = table.remove(words, pick)
              keep(way, words)
              sf.speak(gone .. ' removed')
            end
          end
        end
      end
    end
  end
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

Your own buttons: open the SandFly menu and choose Shortcut buttons. Choose Swipe up or Swipe down, then Add a button name, or Add the focused button. The first name in the list that is on the screen is pressed. A star before or after a name stands for more text, as in Skip*. Double-tap a name to remove it. If you add nothing, the default names are used.

The default names have Back and Navigate up for swipe up, so outside a list it can leave a screen. Remove them if you do not want that.

In banks and wallets, OK, Accept, Continue and the like are never pressed.

To use another reading control, swipe up then down, or down then up, as usual. The swipes then belong to SandFly again.

To read this again, choose How to use shortcut swipes in the SandFly menu.]]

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
