local manifest = {
  id = 'suyog-braille-helper',
  name = 'Braille keyboard helper',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Lets Advanced Braille Keyboard type in dialogs of SandFly, and puts text into fields that do not take it, such as the amount in banking apps.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'screen', 'actions', 'speech', 'input', 'clipboard', 'dialogs', 'java' },
  commands = {
    { id = 'type', title = 'Type into this field', menu = true },
  },
}

local shell = {}
local dialogs = (function()
-- Small dialogs of SandFly itself, such as a script's question, are windows of the same kind as
-- the full-screen area of Advanced Braille Keyboard, and lie on top of it. Such a dialog also takes
-- the touches beside it, so the keyboard gets none, and Android doesn't even list it as shown.
-- While such a keyboard is open for a text box in a dialog, this moves the dialog to the edge of
-- the screen and lets touches beside it through. The text box keeps the cursor. When the
-- keyboard closes, the dialog comes back. Dialogs of other apps are never on top of the keyboard.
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
    was = { x = params.x, y = params.y, width = params.width, gravity = params.gravity, flags = params.flags } }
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
  if not moved and not braille(package) then return end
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
    local shown = shownFor(view)
    note('dialog, keyboard shown ' .. tostring(shown) .. ', listed ' .. tostring(listed(s, package)))
    -- "opening": a tool of his has just asked for the keyboard here itself.
    if shown or shell and shell.opening then
      if shell then shell.opening = nil end
      away(s, view, params) note('dialog moved away')
    end
  end
end

function M.start()
  local warned
  sf.run(function()
    while not M.stopped do
      sf.sleep(300)
      local ok, why = pcall(look)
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

local typing = (function()
-- Some fields, such as the amount in banking and wallet apps, don't take what a Braille keyboard
-- types. This asks for the text in a plain box, where the keyboard always works, and then gives it
-- to the field in every way SandFly has, one after another, until the field shows it: as key
-- presses, as typed text, as new contents, and by pasting. An amount can also be pressed on a
-- number pad of the app. Closing the keyboard is enough: the text goes in by itself. A field it
-- was used for opens the box by itself from then on, unless that is turned off in the box. It never presses a button that sends or pays.
local M = {}
local SERVICE = 'io.github.aaron_gh.sandfly.screenreader.SandFlyService'

local function service() return java.import(SERVICE):getInstance() end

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
  for _ = 1, 6 do
    sf.sleep(100)
    if took(f, want, number) then return true end
  end
  return false
end

local function connection()
  local method = service():getInputMethod()
  return method and method:getCurrentInputConnection()
end

local function selectAll(f)
  local now = f:refresh() or f
  local n = #contents(now) > 0 and utf8.len(contents(now)) or 0
  if n > 0 then now:setSelection(0, n) sf.sleep(60) end
end

local KEYS = { ['.'] = 56, [' '] = 62, ['-'] = 69, ['@'] = 77, ['+'] = 81, ['/'] = 76, ['*'] = 17, ['#'] = 18 }
local function keyOf(c)
  if c:match('%d') then return 7 + tonumber(c) end
  if c:match('%l') then return 29 + c:byte() - 97 end
  return KEYS[c]
end

local NAMES = { zero = '0', one = '1', two = '2', three = '3', four = '4', five = '5', six = '6', seven = '7', eight = '8', nine = '9', dot = '.', point = '.', decimal = '.' }
local function digitOf(b)
  local name = (b.text and b.text ~= '' and b.text or b.contentDescription or ''):lower():match('^%s*(.-)%s*$')
  return name:match('^[%d.]$') or NAMES[name] or name:match('^(%d)%s*[,\n ]%s*[a-z ,\n]*$') or name:match('^number (%d)$')
end

local WAYS = {
  keys = function(f, text)
    for i = 1, #text do if not keyOf(text:sub(i, i)) then return false end end
    local c = connection()
    if not c then return false end
    selectAll(f)
    local Event, clock = java.import('android.view.KeyEvent'), java.import('android.os.SystemClock')
    for i = 1, #text do
      local code, t = keyOf(text:sub(i, i)), clock:uptimeMillis()
      c:sendKeyEvent(java.new(Event, t, t, 0, code, 0))
      c:sendKeyEvent(java.new(Event, t, t, 1, code, 0))
      sf.sleep(30)
    end
    return true
  end,
  typed = function(f, text)
    local c = connection()
    if not c then return false end
    selectAll(f)
    c:commitText(text, 1, nil)
    return true
  end,
  contents = function(f, text) return f:setText(text) end,
  paste = function(f, text)
    if f.password then return false end
    local before = sf.clipboard.get()
    selectAll(f)
    sf.clipboard.set(text)
    local ok = f:perform('paste')
    sf.sleep(400)
    if before then sf.clipboard.set(before) end
    return ok
  end,
}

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
        sf.sleep(200)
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
  sf.sleep(500)                                   -- the app's window is back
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
  local order = number and { 'keys', 'typed', 'contents', 'paste' } or { 'typed', 'contents', 'paste', 'keys' }
  for _, way in ipairs(order) do
    local ok, did = pcall(WAYS[way], f, text)
    if not ok then sf.log.warn('type-text', way, 'failed') end
    if ok and did and f.password then             -- scripts can't read a password, so it is typed once
      sf.speak('Typed. Please check')
      return
    end
    if ok and did and settled(f, text, number) then
      sf.speak('The field now has ' .. contents(f:refresh() or f))
      return
    end
  end
  if number and pad(text) then sf.speak('Pressed ' .. #text .. ' keys. Please check') return end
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

sf.onCommand('type', function() typing.run() end)
sf.onActions(function(item) return typing.actions(item) end)
dialogs.start()
typing.start()
