local manifest = {
  id = 'suyog-text-tools',
  name = 'Text tools',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Reads fancy letters made from symbols as plain letters, and reads the text in pictures and on the screen with Google Gemini and your own free key. Good with Nepali and mixed text.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'speech', 'screen', 'actions', 'input', 'network', 'clipboard', 'dialogs', 'java' },
  settings = {
    { key = 'fancy', type = 'switch', title = 'Read fancy letters as plain letters', summary = 'Bold, circled and other letters made from symbols are spoken as normal letters.', default = true },
    { key = 'gesture', type = 'switch', title = 'Two-finger triple tap reads a picture', summary = 'Triple-tap with two fingers to read the text in the picture you are on, or on the screen. Only that picture is sent to Google Gemini.', default = true },
  },
  commands = {
    { id = 'options', title = 'Text tools', menu = true },
    { id = 'read', title = 'Read text with Gemini', gesture = 'twoFingerTripleTap' },
    { id = 'key', title = 'Change Gemini key' },
  },
}

-- The one entry in the SandFly menu: a switch for each part, from the settings above.
local function window(title, more, changed)
  local items, all = {}, {}
  for _, s in ipairs(sf.manifest().settings) do
    if s.type == 'switch' then
      all[#all + 1] = s.title .. ': ' .. (s.summary or '')
      items[#items + 1] = { type = 'switch', id = s.key, label = s.title, value = sf.settings.get(s.key), onChange = function(on)
        sf.settings.set(s.key, on)
        if changed then changed(s.key, on) end
        sf.speak((on and 'On. ' or 'Off. ') .. (s.summary or ''))
      end }
    end
  end
  for _, x in ipairs(more or {}) do items[#items + 1] = x end
  items[#items + 1] = { type = 'button', id = 'about', label = 'What each option does', onClick = function() sf.ui.text(title, table.concat(all, '\n\n')) end }
  return sf.ui.window({ title = title, items = items })
end

-- This script took the place of older, smaller ones. Together they would do everything twice, so those are turned off, once.
local function replaces(list)
  if sf.storage.get('replaced', false) then return end
  sf.storage.set('replaced', true)
  local n = 0
  pcall(function()
    local store = java.import('io.github.aaron_gh.sandfly.screenreader.scripting.ScriptStore').Companion:get(java.import('android.app.ActivityThread'):currentApplication())
    for _, id in ipairs(list) do
      local s = store:find(id)
      if s and s:getEnabled() then store:setEnabled(id, false) n = n + 1 end
    end
  end)
  if n > 0 then sf.speak(sf.manifest().name .. ' replaces ' .. n .. (n == 1 and ' older script, which is' or ' older scripts, which are') .. ' now off. You can remove ' .. (n == 1 and 'it' or 'them')) end
end

local shell
local fancy = (function()
-- Text such as 𝐇𝐞𝐥𝐥𝐨, 𝘩𝘦𝘭𝘭𝘰, ⓗⓔⓛⓛⓞ or ʜᴇʟʟᴏ is made of symbols that only look like
-- letters, so many voices spell out codes or say nothing. This turns them back into
-- plain letters just before SandFly speaks. Nepali, Hindi and emoji stay as they are.
local M = {}

local SMALL = {
  ['ᴀ'] = 'a', ['ʙ'] = 'b', ['ᴄ'] = 'c', ['ᴅ'] = 'd', ['ᴇ'] = 'e', ['ꜰ'] = 'f', ['ɢ'] = 'g', ['ʜ'] = 'h', ['ɪ'] = 'i',
  ['ᴊ'] = 'j', ['ᴋ'] = 'k', ['ʟ'] = 'l', ['ᴍ'] = 'm', ['ɴ'] = 'n', ['ᴏ'] = 'o', ['ᴘ'] = 'p', ['ǫ'] = 'q', ['ꞯ'] = 'q',
  ['ʀ'] = 'r', ['ꜱ'] = 's', ['ᴛ'] = 't', ['ᴜ'] = 'u', ['ᴠ'] = 'v', ['ᴡ'] = 'w', ['ʏ'] = 'y', ['ᴢ'] = 'z',
  ['ᵃ'] = 'a', ['ᵇ'] = 'b', ['ᶜ'] = 'c', ['ᵈ'] = 'd', ['ᵉ'] = 'e', ['ᶠ'] = 'f', ['ᵍ'] = 'g', ['ʰ'] = 'h', ['ⁱ'] = 'i',
  ['ʲ'] = 'j', ['ᵏ'] = 'k', ['ˡ'] = 'l', ['ᵐ'] = 'm', ['ⁿ'] = 'n', ['ᵒ'] = 'o', ['ᵖ'] = 'p', ['ʳ'] = 'r', ['ˢ'] = 's',
  ['ᵗ'] = 't', ['ᵘ'] = 'u', ['ᵛ'] = 'v', ['ʷ'] = 'w', ['ˣ'] = 'x', ['ʸ'] = 'y', ['ᶻ'] = 'z',
  ['ℂ'] = 'C', ['ℊ'] = 'g', ['ℋ'] = 'H', ['ℌ'] = 'H', ['ℍ'] = 'H', ['ℎ'] = 'h', ['ℐ'] = 'I', ['ℑ'] = 'I', ['ℒ'] = 'L',
  ['ℓ'] = 'l', ['ℕ'] = 'N', ['ℙ'] = 'P', ['ℚ'] = 'Q', ['ℛ'] = 'R', ['ℜ'] = 'R', ['ℝ'] = 'R', ['ℤ'] = 'Z', ['ℨ'] = 'Z',
  ['ℬ'] = 'B', ['ℭ'] = 'C', ['ℯ'] = 'e', ['ℰ'] = 'E', ['ℱ'] = 'F', ['ℳ'] = 'M', ['ℴ'] = 'o',
}
local plain = {}
for k, v in pairs(SMALL) do plain[utf8.codepoint(k)] = v end

local function letter(c)
  if c < 0x250 then return plain[c] end
  if c >= 0x1D400 and c <= 0x1D6A3 then
    local i = (c - 0x1D400) % 52
    return string.char(i < 26 and 65 + i or 71 + i)
  end
  if c >= 0x1D7CE and c <= 0x1D7FF then return string.char(48 + (c - 0x1D7CE) % 10) end
  if c >= 0xFF01 and c <= 0xFF5E then return string.char(c - 0xFEE0) end
  if c >= 0x24B6 and c <= 0x24CF then return string.char(65 + c - 0x24B6) end
  if c >= 0x24D0 and c <= 0x24E9 then return string.char(97 + c - 0x24D0) end
  if c >= 0x249C and c <= 0x24B5 then return string.char(97 + c - 0x249C) end
  if c >= 0x1F130 and c <= 0x1F149 then return string.char(65 + c - 0x1F130) end
  if c >= 0x1F150 and c <= 0x1F169 then return string.char(65 + c - 0x1F150) end
  return plain[c]
end

local known = {}                                  -- symbol to letter, so that each is worked out once
local function one(mark)
  local new = known[mark]
  if new == nil then
    local c = utf8.codepoint(mark)
    new = c >= 0x332 and c <= 0x338 and '' or letter(c) or false       -- '': lines through or under letters
    known[mark] = new
  end
  return new or nil
end

-- 🅰 🅱 🅾 🅿 are also emoji, so these squares count only next to another one.
local function squares(text)
  local codes, out = {}, {}
  for _, c in utf8.codes(text) do codes[#codes + 1] = c end
  local function square(x) return x and x >= 0x1F170 and x <= 0x1F189 end
  for i, c in ipairs(codes) do
    out[i] = square(c) and (square(codes[i - 1]) or square(codes[i + 1])) and string.char(65 + c - 0x1F170) or utf8.char(c)
  end
  return table.concat(out)
end

-- SandFly gives scripts 30 milliseconds before each phrase, so this must be quick: only the
-- symbols are looked at, and long texts, which are not written in fancy letters, not at all.
function M.fix(text)
  if type(text) ~= 'string' or #text > 1200 or not text:find('[\xC7\xCC\xC9\xCA\xCB\xE1\xE2\xEA\xEF\xF0]') or not utf8.len(text) then return nil end
  local new = text
  if #text < 300 and text:find('\xF0\x9F\x85[\xB0-\xBF]') or #text < 300 and text:find('\xF0\x9F\x86[\x80-\x89]') then new = squares(new) end
  new = new:gsub('[\xC7\xCC\xC9\xCA\xCB\xE1\xE2\xEA\xEF\xF0][\x80-\xBF]+', one)
  return new ~= text and new or nil
end

function M.start()
  M.stop = sf.onSpeech(function(text) return M.fix(text) end)
end

return M
end)()

local gemini = (function()
-- Reads text with Gemini, in its own language. With focus on a picture or another large item,
-- only that part of the screen is sent and read. Otherwise it is the screen below the status
-- bar, and the lines come in a list, where choosing one taps it.
-- The first use asks for the key, which stays on the phone, where SandFly keeps its Gemini key.
-- Without a key or internet, the phone reads the text itself.
local MODELS = { 'gemini-3.5-flash-lite', 'gemini-3.1-flash-lite' }
local MAX_SIDE, QUALITY = 1280, 75
local URL = 'https://generativelanguage.googleapis.com/v1beta/models/'
local KEY = 'pref_gemini_api_key'
local PROMPT = [[OCR for a blind user's screen reader.
Read ALL text in this image exactly as written, in its original language and script (Nepali/Devanagari, English, Hindi). Do not translate, correct, summarize, or explain.
Copy numbers, dates, times, prices, phone numbers, and symbols exactly. Keep Nepali digits as written.
Keep every line separate: never join text from different columns, buttons, or list items into one line. Do not describe pictures.
For icon-only buttons, write a 1 to 3 word label in square brackets, like [search icon] or [back button].
Output one line per text line, top to bottom, left to right, in this exact format and nothing else:
ymin xmin ymax xmax|text
The 4 numbers are the bounding box as integers from 0 to 1000. If there is no text, output only: NONE]]

local M = { busy = false }

local function store()
  local ctx = java.import('android.app.ActivityThread'):currentApplication()
  local name = ctx:getPackageName() .. '_preferences'
  local a = ctx:createDeviceProtectedStorageContext():getSharedPreferences(name, 0)
  local b = ctx:getSharedPreferences(name, 0)
  if b:getAll():size() > a:getAll():size() then return b end
  return a
end

-- The first key, without what a paste can bring along.
local function clean(text)
  return (tostring(text or ''):match('[^\r\n]+') or ''):gsub('[^!-~]', '')
end

local function savedKey()
  local ok, key = pcall(function() return clean(store():getString(KEY, '')) end)
  return ok and key ~= '' and key or nil
end

local function askKey()
  local key = clean(sf.ui.prompt('Paste your Gemini key. A free one is at aistudio.google.com/apikey. It is kept only on this phone', { hint = 'Gemini API key' }))
  if key == '' then return nil end
  store():edit():putString(KEY, key):commit()
  sf.sleep(500)                                   -- let the dialog leave the screen
  return key
end

-- On the phone: his own reader where the receiver has it, else SandFly's.
local function offline()
  local core = shell and shell.current and shell.current()
  if core and core.tool and core.tool('phone-text') then return end
  sf.commands.run('KEYCOMBO:keycombo_shortcut_recognize_screen_text')
end

-- The part of the screen to read, and whether it is the focused picture.
local function area()
  local ok, a, inPicture = pcall(function()
    local item, root = sf.screen.focused(), sf.screen.root()
    local b, r = item and item.bounds, root and root.bounds
    if b and r and not item.scrollable then
      local w, h, W, H = b.right - b.left, b.bottom - b.top, r.right - r.left, r.bottom - r.top
      local image = tostring(item.className or ''):find('Image', 1, true) and w * h >= W * H * 0.02
      if image or (w >= W * 0.25 and h >= H * 0.12) then return b, true end
    end
    local res = java.import('android.app.ActivityThread'):currentApplication():getResources()
    return { top = res:getDimensionPixelSize(res:getIdentifier('status_bar_height', 'dimen', 'android')) }, false
  end)
  if ok then return a, inPicture end
  return {}, false
end

-- The picture for Gemini, with its size and place on the screen.
local function screenshot(part)
  local service = java.import('io.github.aaron_gh.sandfly.screenreader.SandFlyService'):getInstance()
  local got, failed
  service:takeScreenshot(0, service:getMainExecutor(),
    java.proxy('android.accessibilityservice.AccessibilityService$TakeScreenshotCallback', {
      onSuccess = function(_, r) got = r end,
      onFailure = function(_, code) failed = code or 0 end,
    }))
  for _ = 1, 60 do
    if got or failed then break end
    sf.sleep(50)
  end
  assert(got, 'no screenshot ' .. tostring(failed))
  local Bitmap = java.import('android.graphics.Bitmap')
  local buffer = got:getHardwareBuffer()
  local hard = Bitmap:wrapHardwareBuffer(buffer, got:getColorSpace())
  local bmp = hard:copy(java.import('android.graphics.Bitmap$Config').ARGB_8888, false)
  hard:recycle()
  buffer:close()
  local w, h = bmp:getWidth(), bmp:getHeight()
  local x, y = math.max(0, math.floor(part.left or 0)), math.max(0, math.floor(part.top or 0))
  local cw = math.min(w, math.floor(part.right or w)) - x
  local ch = math.min(h, math.floor(part.bottom or h)) - y
  if cw >= 32 and ch >= 32 and (cw < w or ch < h) then
    local cut = Bitmap:createBitmap(bmp, x, y, cw, ch)
    bmp:recycle()
    bmp, w, h = cut, cw, ch
  else x, y = 0, 0 end
  local scale = math.min(1, MAX_SIDE / math.max(w, h))
  local small = bmp
  if scale < 1 then
    small = Bitmap:createScaledBitmap(bmp, math.floor(w * scale), math.floor(h * scale), true)
    bmp:recycle()
  end
  local out = java.new(java.import('java.io.ByteArrayOutputStream'))
  small:compress(java.import('android.graphics.Bitmap$CompressFormat').JPEG, QUALITY, out)
  small:recycle()
  return java.import('android.util.Base64'):encodeToString(out:toByteArray(), 2), w, h, x, y
end

local function why(status, body)
  local l = tostring(body or ''):lower()
  if l:find('api key not valid', 1, true) or l:find('api_key_invalid', 1, true) then return 'key' end
  if status == 429 then return 'The free limit of Gemini is used up for now' end
  if status == 503 then return 'Gemini is busy' end
  if l:find('location is not supported', 1, true) then return 'Gemini is not offered in this region' end
  return 'Gemini did not answer'
end

local function ask(key, image)
  local reason = 'Gemini did not answer'
  for _, model in ipairs(MODELS) do
    local ok, r = pcall(sf.fetch, URL .. model .. ':generateContent', {
      method = 'POST', timeout = 12000, headers = { ['x-goog-api-key'] = key },
      body = {
        contents = { { parts = { { text = PROMPT }, { inline_data = { mime_type = 'image/jpeg', data = image } } } } },
        generationConfig = { thinkingConfig = { thinkingLevel = 'MINIMAL' } },
      },
    })
    if not ok then reason = 'No internet'
    elseif not r.ok then
      reason = why(r.status, r.body)
      sf.log.warn('gemini-text', model, tostring(r.status))
      if reason == 'key' then return nil, reason end
    else
      local fine, text = pcall(function()
        local t = {}
        for _, p in ipairs(json.decode(r.body).candidates[1].content.parts) do t[#t + 1] = p.text or '' end
        return table.concat(t)
      end)
      if fine and text ~= '' then return text end
    end
  end
  return nil, reason
end

local function lines(answer, w, h, x, y)
  local out = {}
  for line in answer:gmatch('[^\r\n]+') do
    local y1, x1, y2, x2, text = line:match('^%s*%[?(%d+)%D+(%d+)%D+(%d+)%D+(%d+)%s*%]?%s*|%s*(.-)%s*$')
    if text and text ~= '' then
      out[#out + 1] = { text = text, x = x + (x1 + x2) * w // 2000, y = y + (y1 + y2) * h // 2000 }
    end
  end
  return out
end

local function read()
  local part, inPicture = area()                  -- before a dialog takes the focus
  local key = savedKey() or askKey()
  if not key then offline() return end
  local image, w, h, x, y = screenshot(part)
  sf.speak('Reading')
  local answer, reason = ask(key, image)
  if not answer then
    if reason == 'key' then
      store():edit():remove(KEY):commit()
      sf.speak('The Gemini key is not valid. Try again to paste another', { wait = true })
    else
      sf.speak(reason .. '. Reading on the phone', { wait = true })
      offline()
    end
    return
  end
  local list = lines(answer, w, h, x, y)
  if #list == 0 then sf.speak('No text found') return end
  local choices, all = {}, {}
  for i, l in ipairs(list) do
    choices[i] = { value = i, label = l.text }
    all[i] = l.text
  end
  if inPicture then sf.ui.text('Text in picture', table.concat(all, '\n')) return end
  choices[#choices + 1] = { value = 'all', label = 'Read all as one text' }
  choices[#choices + 1] = { value = 'copy', label = 'Copy all' }
  local pick = sf.ui.choose('Text on screen', choices)
  if pick == 'all' then sf.ui.text('Text on screen', table.concat(all, '\n'))
  elseif pick == 'copy' then
    sf.clipboard.set(table.concat(all, '\n'))
    sf.speak('Copied')
  elseif pick then
    sf.sleep(600)                                 -- the list closes first
    sf.touch.tap(list[pick].x, list[pick].y)
  end
end

function M.run()
  if M.busy then return end
  M.busy = true
  local ok, err = pcall(read)
  M.busy = false
  if not ok then
    sf.log.warn('gemini-text', tostring(err))
    offline()
  end
end

-- Asks for another key.
function M.key()
  if askKey() then sf.speak('Key saved') end
end

return M
end)()

local function look() if sf.settings.get('fancy') then if not fancy.on then fancy.on = true sf.run(fancy.start) end elseif fancy.on then fancy.on = false pcall(fancy.stop) end end
sf.onSettingChange(look)
-- The command also runs from the window and from a gesture chosen by hand; the switch is only for its own gesture.
sf.onCommand('read', function(event)
  if event and event.via == 'gesture' and not sf.settings.get('gesture') then return false end
  gemini.run()
end)
sf.onCommand('key', function() gemini.key() end)
sf.onCommand('options', function()
  local form
  form = window('Text tools', {
    { type = 'button', id = 'read', label = 'Read the picture or screen with Gemini', onClick = function() form:close() sf.sleep(500) gemini.run() end },
    { type = 'button', id = 'key', label = 'Change Gemini key', onClick = function() gemini.key() end },
  }, look)
end)
replaces({ 'suyog-fancy-text', 'suyog-gemini-text' })
look()
