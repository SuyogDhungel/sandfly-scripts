local manifest = {
  id = 'suyog-braille-helper',
  name = 'Braille keyboard helper',
  author = 'Suyog Dhungel',
  version = '5',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'For Advanced Braille Keyboard: what you type reaches every text box, also in web pages and in dialogs of SandFly, and fields that refuse it, such as the amount in banking apps.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'screen', 'actions', 'speech', 'input', 'clipboard', 'dialogs', 'system', 'java' },
  commands = {
    { id = 'options', title = 'Braille keyboard helper', menu = true },
    { id = 'type', title = 'Type into this field' },
    { id = 'log', title = 'Copy the typing log' },
  },
}

local shell = {}
local typing
shell.box = function() typing.run() end
function shell.money(p)
  p = tostring(p):lower()
  for _, w in ipairs({ 'bank', 'wallet', 'esewa', 'khalti', 'pay', 'finance', 'otp', 'password' }) do if p:find(w) then return true end end
  return false
end
local dialogs = (function()
-- Small dialogs of SandFly itself, such as a script's question, are windows of the same kind as
-- the full-screen area of Advanced Braille Keyboard, and lie on top of it. Such a dialog also takes
-- the touches beside it, so the keyboard gets none, and Android doesn't even list it as shown.
-- While such a keyboard is open for a text box in a dialog, this moves the dialog to the edge of
-- the screen and lets touches beside it through. The text box keeps the cursor. When the
-- keyboard closes, the dialog comes back. As long as a dialog takes all touches, Android hides the
-- keyboard below it from every service, so that is turned off as soon as its text box has the cursor. Dialogs of other apps are never on top of the keyboard.
local M = {}
local SERVICE = 'io.github.aaron_gh.sandfly.screenreader.SandFlyService'
local OVERLAY, KEYBOARD_WINDOW, OVERLAY_WINDOW = 2032, 2, 4
local DIM, NOT_MODAL, NO_LIMITS = 0x2, 0x20, 0x200
local TOP_LEFT = 51

local function service() return java.import(SERVICE):getInstance() end

local function keyboardPackage(s)
  local id = java.import('android.provider.Settings$Secure'):getString(s:getContentResolver(), 'default_input_method')
  return tostring(id or ''):match('^([^/]+)/')
end

-- Braille keyboards that cover the screen.
local function braille(package)
  package = package or ''
  return package:match('^abk%.') ~= nil or package:match('^zendalona%.') ~= nil or package:lower():find('braille', 1, true) ~= nil
end

-- The dialog of SandFly whose text box has the cursor.
local function dialog()
  local views = java.import('android.view.inspector.WindowInspector'):getGlobalWindowViews()
  for i = views:size() - 1, 0, -1 do
    local view = views:get(i)
    local params = view:getLayoutParams()
    if params and params.type == OVERLAY then
      local box = view:findFocus()
      if box and box:onCheckIsTextEditor() then return view, params, box end
    end
  end
end

-- Whether Android shows a keyboard for this window. It can tell even with the keyboard underneath.
local function shownFor(view)
  local insets = view:getRootWindowInsets()
  return insets ~= nil and insets:isVisible(java.import('android.view.WindowInsets$Type'):ime())
end

local function listed(s, package)
  local list = s:getWindows()
  for i = 0, list:size() - 1 do
    local w = list:get(i)
    local kind = w:getType()
    if kind == KEYBOARD_WINDOW then return true end
    if kind == OVERLAY_WINDOW then
      local root = w:getRoot()
      if root and tostring(root:getPackageName()) == package then return true end
    end
  end
  return false
end

local moved
local function apply(s, view, params, to)
  local manager = s:getSystemService('window')
  view:post(java.proxy('java.lang.Runnable', { run = function()
    pcall(function()
      for k, v in pairs(to) do params[k] = v end
      manager:updateViewLayout(view, params)
    end)
  end }))
end

local function away(s, view, params)
  local screen = s:getResources():getDisplayMetrics()
  moved = { view = view, params = params, missing = 0,
    was = { x = params.x, y = params.y, width = params.width, gravity = params.gravity, flags = params.flags | NOT_MODAL } }
  -- It keeps its size, as a text box without any would lose the cursor, and two points stay on
  -- the screen, as Android takes the cursor from a window that isn't shown.
  apply(s, view, params, { x = screen.widthPixels - 2, y = 0, width = math.max(view:getWidth(), 200), gravity = TOP_LEFT,
    flags = (params.flags | NOT_MODAL | NO_LIMITS) & ~DIM })
end

local function back(s)
  local m = moved
  moved = nil
  if m then apply(s, m.view, m.params, m.was) end
end

local function note(text)
  if not shell then return end
  shell.keyboard = shell.keyboard or {}
  local all = shell.keyboard
  if all[#all] ~= text then all[#all + 1] = text end
  if #all > 30 then table.remove(all, 1) end
end

local function look()
  local s = service()
  local package = keyboardPackage(s)
  if not moved and not braille(package) then return false end
  local view, params = dialog()
  if moved then
    if not view or view ~= moved.view and tostring(view) ~= tostring(moved.view) then
      back(s)                                     -- closed, or another one has opened over it
    else
      -- Twice in a row, as the keyboard comes a moment after the dialog has moved.
      if listed(s, package) or shownFor(view) then moved.missing, moved.seen = 0, true else moved.missing = moved.missing + 1 end
      if moved.missing >= (moved.seen and 2 or 5) then back(s) note('dialog back') end
    end
  elseif view then
    if params.flags & NOT_MODAL == 0 then
      apply(s, view, params, { flags = params.flags | NOT_MODAL })
      note('dialog with a text box')
    end
    local shown = listed(s, package) or shownFor(view)
    note('dialog, keyboard shown ' .. tostring(shown) .. ', listed ' .. tostring(listed(s, package)))
    -- "opening": a tool of his has just asked for the keyboard here itself.
    if shown or shell and shell.opening then
      if shell then shell.opening = nil end
      away(s, view, params) note('dialog moved away')
    end
  end
  return view ~= nil
end

function M.start()
  local warned, near
  sf.run(function()
    while not M.stopped do
      sf.sleep(near and not moved and 100 or 300)
      local ok, why = pcall(look)
      near = ok and why
      if not ok and not warned then warned = true note('error ' .. tostring(why)) sf.log.warn('braille-dialogs', tostring(why)) end
    end
  end)
  sf.onAppLeave(function() pcall(function() back(service()) end) end)
end

function M.stop()
  M.stopped = true
  pcall(function() back(service()) end)
end

return M
end)()

typing = (function()
-- Some fields, such as the amount in banking and wallet apps, don't take what a Braille keyboard
-- types. This asks for the text in a plain box, where the keyboard always works. Then it clears
-- the field completely and pastes the text. If an app refuses to paste, it sets the text directly.
-- An amount can also be pressed on a
-- number pad of the app. Closing the keyboard is enough: the text goes in by itself. A field it
-- was used for opens the box by itself from then on, unless that is turned off in the box. It never presses a button that sends or pays.
local M = {}
local SERVICE = 'io.github.aaron_gh.sandfly.screenreader.SandFlyService'

local function service() return java.import(SERVICE):getInstance() end

local function log(text) if shell and shell.typed then shell.typed(text) end end

local function contents(f)
  local t = f.text or ''
  if t == f.hint or (f.hintText and t == f.hintText) then return '' end
  return t
end

-- The field with the cursor, or the one in focus, or the only one on the screen.
local function find()
  local a = sf.screen.focused()
  if a and a.editable then return a end
  local all = sf.screen.findAll({ editable = true, visible = true }, 20)
  for _, f in ipairs(all) do if f.focused then return f end end
  return all[1]
end

local function numeric(f)
  local class = (f.inputType or 0) & 15
  return class == 2 or class == 3
end

-- An amount: Nepali digits too, and Braille digits typed without the number sign (a to j).
local function amount(text)
  text = text:gsub('\u{0966}', '0')
  for i = 1, 9 do text = text:gsub(utf8.char(0x966 + i), tostring(i)) end
  text = text:gsub('[%s,]', '')
  if text:match('^[a-jA-J]+$') then
    text = text:lower():gsub('%a', function(c) return c == 'j' and '0' or tostring(c:byte() - 96) end)
  end
  return text
end

local function took(f, want, number)
  local now = f:refresh()
  if not now then return false end
  local t = contents(now)
  if number then
    local got = t:gsub('[^%d.]', ''):gsub('^%.', '')
    return got ~= '' and (got == want or (tonumber(got) ~= nil and tonumber(got) == tonumber(want))), now
  end
  return t == want or t:gsub('%s+$', '') == want, now
end

local function settled(f, want, number)
  for _ = 1, 10 do
    sf.sleep(60)
    if took(f, want, number) then return true end
  end
  return false
end

local NAMES = { zero = '0', one = '1', two = '2', three = '3', four = '4', five = '5', six = '6', seven = '7', eight = '8', nine = '9', dot = '.', point = '.', decimal = '.' }
local function digitOf(b)
  local name = (b.text and b.text ~= '' and b.text or b.contentDescription or ''):lower():match('^%s*(.-)%s*$')
  return name:match('^[%d.]$') or NAMES[name] or name:match('^(%d)%s*[,\n ]%s*[a-z ,\n]*$') or name:match('^number (%d)$')
end

local function clear(f)
  if contents(f) == '' and not f.password then return end
  f:setText('')
  sf.sleep(80)
  local now = f:refresh() or f
  local left = contents(now)
  if left ~= '' then now:setSelection(0, utf8.len(left) or #left) sf.sleep(60) end   -- pasting then replaces it
end

local function paste(f, text)
  sf.clipboard.set(text)
  sf.sleep(40)
  return f:perform('paste')
end

local function letters(text)
  local c = service():getInputMethod():getCurrentInputConnection()
  for _, code in utf8.codes(text) do
    c:commitText(utf8.char(code), 1, nil)
    sf.sleep(15)
  end
end

-- Only with Shizuku running.
local function keys(text)
  if sf.system.shizuku() ~= 'ready' then return end
  local list = {}
  for d in text:gmatch('.') do list[#list + 1] = d == '.' and 'KEYCODE_PERIOD' or 'KEYCODE_' .. d end
  sf.keys.press(list)
  sf.sleep(300)
end

-- The app's own number pad: a button for each digit. Without a text, whether there is one.
local function pad(text)
  local buttons = {}
  for _, b in ipairs(sf.screen.findAll({ kind = 'clickable', visible = true }, 200)) do
    local name = digitOf(b)
    if name and not buttons[name] then buttons[name] = b end
  end
  if not text then return buttons['1'] and buttons['5'] and buttons['9'] and true or false end
  for i = 1, #text do if not buttons[text:sub(i, i)] then return false end end
  for i = 1, #text do
    if not sf.screen.click(buttons[text:sub(i, i)]) then return false end
    sf.sleep(150)
  end
  return true
end

local function keyboardOpen()
  local list = service():getWindows()
  for i = 0, list:size() - 1 do if list:get(i):getType() == 2 then return true end end
  return false
end

-- Opens the keyboard in the box.
local function openKeyboard()
  local views = java.import('android.view.inspector.WindowInspector'):getGlobalWindowViews()
  for i = views:size() - 1, 0, -1 do
    local box = views:get(i):findFocus()
    if box and box:onCheckIsTextEditor() then
      if shell then shell.opening = true end      -- braille-dialogs.lua makes room for it
      box:post(java.proxy('java.lang.Runnable', { run = function()
        pcall(function() service():getSystemService('input_method'):showSoftInput(box, 0) end)
      end }))
      return
    end
  end
end

-- The fields that open the box by themselves. Only their names are kept, never what is typed.
local function keyOf_(f)
  local name = f.id or f.hint
  return not f.password and name and (tostring(f.packageName) .. '|' .. name) or nil
end
local function known(f)
  local k = keyOf_(f)
  return k and sf.storage.get('typetext.fields', {})[k] == true
end
local function remember(f, on)
  local k = keyOf_(f)
  if not k then return end
  local all = sf.storage.get('typetext.fields', {})
  all[k] = on and true or nil
  sf.storage.set('typetext.fields', all)
end

local function ask(f)
  local done, text = false, nil
  local form
  local auto = true
  local function ok(form_) done, text = true, form_:get('text')
    if f and keyOf_(f) then auto = form_:get('auto') ~= false end
    form_:close() end
  form = sf.ui.dialog({
    title = 'Type into this field',
    items = {
      { type = 'edit', id = 'text', label = f and (f.hint or f.contentDescription) or 'Number', password = f and f.password or nil,
        value = f and not f.password and contents(f) or '', onSubmit = function(_, x) ok(x) end },
      { type = 'button', id = 'ok', label = 'Put it in the field', onClick = ok },
      { type = 'switch', id = 'auto', label = 'Open this box by itself for this field', value = true, visible = f ~= nil and keyOf_(f) ~= nil },
      { type = 'button', id = 'cancel', label = 'Cancel', close = true },
    },
  })
  -- Closing the keyboard after typing puts the text in.
  sf.run(function()
    pcall(function()
      sf.sleep(300)
      form:focus('text')
      pcall(openKeyboard)
      local before, opened, shut = form:get('text'), false, 0
      while not done and not form.closed do
        sf.sleep(100)
        if keyboardOpen() then opened, shut = true, 0
        elseif opened then
          shut = shut + 1
          local now = form:get('text')
          if shut >= 3 and now and now ~= '' and now ~= before then ok(form) end
        end
      end
    end)
  end)
  form:wait()
  return done and text or nil, auto
end

local function work()
  local f = find()
  if not f and not pad() then
    sf.speak('No text field here')
    return
  end
  local text, auto = ask(f)
  if not text or text == '' then return end
  sf.sleep(300)                                   -- the app's window is back
  if not f then
    text = amount(text)
    if text:match('^[%d.]+$') and pad(text) then sf.speak('Pressed ' .. #text .. ' keys. Please check')
    else sf.speak('This number pad could not be used') end
    return
  end
  f = f:refresh() or find()
  if not f then sf.speak('The field is gone') return end
  remember(f, auto)
  local number = numeric(f) and not f.password
  if number then text = amount(text) end
  if not f.focused then
    if not f:perform('focusInput') then f:click() end
    sf.sleep(400)
    f = f:refresh() or f
  end
  pcall(clear, f)
  if f.password then                              -- not through the clipboard, and it can't be read back
    f:setText(text)
    sf.speak('Typed. Please check')
    return
  end
  local how = 'pasted'
  pcall(paste, f, text)
  if not settled(f, text, number) then
    pcall(clear, f:refresh() or f)
    pcall(f.setText, f, text)
    how = 'set as the contents'
  end
  -- As a keyboard types it, letter by letter, for boxes that only listen to a keyboard; then real keys.
  if not settled(f, text, number) then pcall(clear, f:refresh() or f) pcall(letters, text) how = 'letter by letter' end
  if number and not settled(f, text, number) then pcall(clear, f:refresh() or f) pcall(keys, text) how = 'with real keys' end
  if settled(f, text, number) then
    log('plain box: typed, ' .. how)
    sf.speak('The field now has ' .. contents(f:refresh() or f))
    return
  end
  if number and pad(text) then log('plain box: pressed the number pad of the app') sf.speak('Pressed ' .. #text .. ' keys. Please check') return end
  log('plain box: NOT typed in any way')
  local now = f:refresh()
  local left = now and not now.password and contents(now) or ''
  sf.speak('This field did not take the text. ' .. (left ~= '' and 'It has ' .. left or 'It is empty'))
end

local running, ended = false, -1e9
local function uptime() return java.import('android.os.SystemClock'):uptimeMillis() end
function M.run()
  if running then return end
  running = true
  local ok, why = pcall(work)
  running, ended = false, uptime()
  if not ok then sf.log.warn('type-text', tostring(why)) sf.playSound('end') end
end

function M.start()
  local function entered(e, clicked)
    local f = e.node
    if running or not f or not f.editable or uptime() - ended < 4000 or not known(f) then return end
    if clicked or contents(f) == '' then M.run() end
  end
  local a = sf.onInputFocus(function(e) entered(e) end)
  local b = sf.onClick(function(e) entered(e, true) end)
  M.stop = function() if a then a() end if b then b() end end
end

function M.actions(item)
  if item and item.editable then return { { title = 'Type into this field', run = M.run } } end
end

return M
end)()

local every = (function()
-- Advanced Braille Keyboard keeps what is typed in its own full screen and gives it to the text box
-- when it closes. In some boxes (web pages, pop-ups, some apps) nothing arrives then. The keyboard
-- keeps such a text and offers it in its recovery window the next time a box is entered. So after
-- each closing this looks whether the box has changed. If not, it enters the box again and presses
-- "Commit lost text". A box that has taken nothing twice is typed into through the plain box of
-- type-text.lua from then on. It never keeps or writes down what is typed. What happened with each
-- box is logged: when, which box, and how the text got in or why not. Copied from the SandFly menu.
local M = {}
local P = 'io.github.aaron_gh.sandfly.screenreader.'
local KEYBOARD, OVERLAY, INPUT = 2, 4, 1
local FOCUS, CLICK = 1, 16

local function service() return java.import(P .. 'SandFlyService'):getInstance() end
local function now() return java.import('android.os.SystemClock'):uptimeMillis() end
local function isBraille(package)
  package = tostring(package or '')
  return package:match('^abk%.') ~= nil or package:match('^zendalona%.abk') ~= nil
end
local function chosen()
  local ok, id = pcall(function()
    return java.import('android.provider.Settings$Secure'):getString(service():getContentResolver(), 'default_input_method')
  end)
  return ok and isBraille(id)
end

-- The log: the last 200 lines, without any text. For a bank or wallet only that it was one.
local function note(f, text)
  local line = (f and ((shell and shell.money and shell.money(f.package)) and 'bank or wallet app ' or f.key .. f.kind .. ' ') or '') .. text
  pcall(function()
    local all = sf.storage.get('typing.log') or {}
    all[#all + 1] = os.date('%d %b %H:%M:%S ') .. line
    while #all > 200 do table.remove(all, 1) end
    sf.storage.set('typing.log', all)
  end)
  if shell and shell.log then pcall(shell.log, 'typing', line) end
end
if shell then shell.typed = function(text) note(nil, text) end end

-- Whether the keyboard is open, and the button of its recovery window. Its own words, in English.
local function look()
  local open, button = false, nil
  local list = service():getWindows()
  for i = 0, list:size() - 1 do
    local w = list:get(i)
    local kind = w:getType()
    if kind == KEYBOARD or kind == OVERLAY then
      local root = w:getRoot()
      if root and isBraille(root:getPackageName()) then
        open = true
        local ok, found = pcall(function()
          local l = root:findAccessibilityNodeInfosByText('Commit lost text')
          return l:size() > 0 and l:get(0) or nil
        end)
        if ok and found then button = found end
      end
    end
  end
  return open, button
end

local function press(node)
  for _ = 1, 4 do
    if not node then return false end
    if node:isClickable() then return node:performAction(CLICK) end
    node = node:getParent()
  end
  return false
end

local function contents(node)
  if not node:refresh() then return nil end
  if node:isShowingHintText() then return '' end
  return tostring(node:getText() or '')
end

-- What sort of box it is, such as "(EditText, number, in a web page)".
local function kindOf(node, class)
  local out = { class }
  pcall(function()
    local kind = node:getInputType() & 15
    if node:isPassword() then out[#out + 1] = 'password' elseif kind == 2 or kind == 3 then out[#out + 1] = 'number' elseif kind == 0 then out[#out + 1] = 'no input type' end
    if node:isMultiLine() then out[#out + 1] = 'many lines' end
    local up = node:getParent()
    for _ = 1, 15 do
      if not up then break end
      if tostring(up:getClassName()):find('WebView') then out[#out + 1] = 'in a web page' break end
      up = up:getParent()
    end
  end)
  return ' (' .. table.concat(out, ', ') .. ')'
end

local function field()
  local node = service():findFocus(INPUT)
  if not node or not node:isEditable() then return nil end
  local package, class = tostring(node:getPackageName()), tostring(node:getClassName()):match('[^.]+$')
  local id = node:getViewIdResourceName()
  return { node = node, package = package, was = contents(node), at = now(),
    key = package .. '|' .. tostring(id or class), kind = kindOf(node, class) }
end

local changed = -1                                -- when a text last changed anywhere
local function arrived(f)
  if changed >= f.at then return true end
  local ok, text = pcall(contents, f.node)
  return ok and text ~= nil and text ~= f.was
end
local function wait(f, ms)
  local ends = now() + ms
  repeat
    if arrived(f) then return true end
    sf.sleep(60)
  until now() > ends
  return arrived(f)
end

local function hide()
  local keyboard = service():getSoftKeyboardController()
  pcall(function() keyboard:setShowMode(1) end)
  sf.sleep(300)
  keyboard:setShowMode(0)                         -- as it was: it opens by itself again
end

local function box()
  if shell and shell.box then return shell.box() end
  local core = shell and shell.current and shell.current()
  return core and core.tool and core.tool('type-text')
end

local failures, busy = {}, false
local function rescue(f)
  if not pcall(contents, f.node) or contents(f.node) == nil then
    local again = field()
    if not again or again.key ~= f.key then note(f, 'the box is gone') return end
    f.node = again.node
  end
  f.node:performAction(FOCUS)
  f.node:performAction(CLICK)
  local began, opened, button = now(), nil, nil
  repeat
    sf.sleep(60)
    local open
    open, button = look()
    if open and not opened then opened = now() end
  until button or opened and now() - opened > 500 or now() - began > 1600
  if button then
    f.at = now()
    press(button)
    if wait(f, 1500) then
      note(f, 'typed from the lost text, after ' .. now() - began .. ' ms')
      failures[f.key] = nil
      sf.speak('Typed')
      return
    end
    note(f, 'NOT typed: the box refused the lost text')
    failures[f.key] = { 2, now() }
  else
    if opened then hide() end
    note(f, 'nothing was lost: no text, or the app threw it away')
    -- Someone who only looked into the box closes it sooner. Two long tries within three minutes count.
    local before = failures[f.key]
    local n = before and now() - before[2] < 180000 and before[1] or 0
    failures[f.key] = { n + (f.long and 1 or 0), now() }
  end
  if failures[f.key][1] >= 2 then
    failures[f.key] = nil
    note(f, 'opening the plain box')
    sf.speak('This box does not take Braille typing. Type it here')
    sf.sleep(300)
    box()
  elseif f.long then sf.speak('Nothing was typed') end
end

local watching = false
local function watch()
  if watching or busy or M.stopped then return end
  watching = true
  sf.run(function()
    local ok, why = pcall(function()
      local f, open, left, shut = nil, look(), 14, 0
      while open or left > 0 do
        if open then
          if not f then f = field() left = 0 end
        elseif f then break
        else left = left - 1 end
        sf.sleep(f and 120 or 100)
        open = look()
        if not open and f then sf.sleep(80) open = look() end      -- a short gap isn't a closing
        if M.stopped then return end
      end
      if not f or shell and shell.opening then return end
      local open_for = now() - f.at
      local closed = now()
      local secs = string.format('open %.1f s, ', open_for / 1000)
      if wait(f, 600) then
        failures[f.key] = nil
        note(f, secs .. (changed >= f.at and changed < closed and 'typed' or 'typed, after ' .. now() - closed .. ' ms'))
        return
      end
      if open_for < 1200 then note(f, secs .. 'closed without text') return end          -- opened and closed at once
      f.long = open_for > 3000
      note(f, secs .. 'NOT typed, looking for the lost text')
      busy = true
      rescue(f)
    end)
    watching, busy = false, false
    if not ok then sf.log.warn('braille-typing', tostring(why)) note(nil, 'error ' .. tostring(why):sub(1, 120)) end
  end)
end

-- From the SandFly menu: "log" copies it.
function M.run(mode)
  if mode ~= 'log' then return false end
  local all = sf.storage.get('typing.log') or {}
  if #all == 0 then sf.speak('Nothing typed in Braille yet') return end
  sf.clipboard.set('Typing log, setup ' .. tostring(shell and shell.setup) .. '\n' .. table.concat(all, '\n'))
  sf.speak('Typing log copied, ' .. #all .. ' lines')
end

function M.start()
  local function entered(e) if e.node and e.node.editable and chosen() then watch() end end
  local stops = {
    sf.onTextChange(function() changed = now() end),
    sf.onInputFocus(entered), sf.onClick(entered),
    sf.onWindowChange(function() if chosen() then watch() end end),
  }
  M.stop = function() M.stopped = true for _, f in ipairs(stops) do pcall(f) end end
end

return M
end)()

sf.onCommand('type', function() typing.run() end)
sf.onCommand('log', function() every.run('log') end)
sf.onCommand('options', function()
  local what = sf.ui.choose('Braille keyboard helper', { { value = 'type', label = 'Type into this field' }, { value = 'log', label = 'Copy the typing log' } })
  if what == 'type' then typing.run() elseif what == 'log' then every.run('log') end
end)
sf.onActions(function(item) return typing.actions(item) end)
dialogs.start()
typing.start()
every.start()
