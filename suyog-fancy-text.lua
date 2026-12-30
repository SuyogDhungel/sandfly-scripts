local manifest = {
  id = 'suyog-fancy-text',
  name = 'Fancy text reader',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Reads fancy letters, such as bold or circled ones made from symbols, as plain letters.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'speech' },
}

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

function M.fix(text)
  if type(text) ~= 'string' or not text:find('[\xC7\xCC\xC9\xCA\xCB\xE1\xE2\xEA\xEF\xF0]') or not utf8.len(text) then return nil end
  local codes = {}
  for _, c in utf8.codes(text) do codes[#codes + 1] = c end
  local out, changed = {}, false
  for i, c in ipairs(codes) do
    local new = letter(c)
    -- 🅰 🅱 🅾 🅿 are also emoji, so these squares count only next to another one.
    if c >= 0x1F170 and c <= 0x1F189 then
      local function square(x) return x and x >= 0x1F170 and x <= 0x1F189 end
      if square(codes[i - 1]) or square(codes[i + 1]) then new = string.char(65 + c - 0x1F170) end
    end
    if (c >= 0x332 and c <= 0x338) then new = '' end        -- lines drawn through or under letters
    if new then changed = true end
    out[i] = new or utf8.char(c)
  end
  return changed and table.concat(out) or nil
end

function M.start()
  M.stop = sf.onSpeech(function(text) return M.fix(text) end)
end

sf.run(M.start)
