local manifest = {
  id = 'suyog-chat-gestures',
  name = 'Chat gestures',
  author = 'Suyog Dhungel',
  version = '1',
  minApiVersion = 8,
  testedApiVersion = 10,
  description = 'Voice messages, calls, reply, forward and more with swipes in WhatsApp, Messenger, Telegram and apps like it, Viber and Instagram. Each app has a switch.',
  homepage = 'https://github.com/SuyogDhungel/sandfly-scripts',
  permissions = { 'screen', 'actions', 'speech', 'input', 'dialogs', 'java' },
  settings = {
    { key = 'whatsapp', type = 'switch', title = 'WhatsApp', summary = 'Swipe left then right records and sends a voice message, right then left cancels it. In a call they answer and end it.', default = true },
    { key = 'messenger', type = 'switch', title = 'Messenger', summary = 'Voice messages, and swipes with a hold for calls, microphone and speaker.', default = true },
    { key = 'telegram', type = 'switch', title = 'Telegram and apps like it', summary = 'Voice messages, reply, forward, edit, save, copy, delete and more with swipes. Also in Telegraph, Nekogram and OctoGram.', default = true },
    { key = 'viber', type = 'switch', title = 'Viber', summary = 'Swipe left then right records and sends a voice message, right then left cancels it.', default = true },
    { key = 'instagram', type = 'switch', title = 'Instagram', summary = 'Swipe left then right records and sends a voice message in chats, right then left cancels it. Swipe down then left plays or pauses a reel.', default = true },
    { key = 'buzz', type = 'switch', title = 'Vibrate when recording has started', summary = 'One short vibration tells that the recording has really begun.', default = true },
  },
  commands = {
    { id = 'options', title = 'Chat gestures', menu = true },
    { id = 'swipeRightThenLeft', title = 'WhatsApp, Telegram, Viber, Instagram: Cancel or stop; Messenger: Send', gesture = 'swipeRightThenLeft' },
    { id = 'swipeLeftThenRight', title = 'Record or send a voice message', gesture = 'swipeLeftThenRight' },
    { id = 'swipeRightAndHold', title = 'Answer call', gesture = 'swipeRightAndHold' },
    { id = 'swipeLeftAndHold', title = 'Decline or end call', gesture = 'swipeLeftAndHold' },
    { id = 'swipeUpAndHold', title = 'Microphone on or off', gesture = 'swipeUpAndHold' },
    { id = 'swipeDownAndHold', title = 'Microphone on or off', gesture = 'swipeDownAndHold' },
    { id = 'swipeUpThenRightAndHold', title = 'Speaker on or off', gesture = 'swipeUpThenRightAndHold' },
    { id = 'swipeUpThenLeftAndHold', title = 'Speaker on or off', gesture = 'swipeUpThenLeftAndHold' },
    { id = 'swipeDownThenLeftAndHold', title = 'Voice call', gesture = 'swipeDownThenLeftAndHold' },
    { id = 'swipeDownThenRightAndHold', title = 'Video call', gesture = 'swipeDownThenRightAndHold' },
    { id = 'swipeLeftThenUp', title = 'Save', gesture = 'swipeLeftThenUp' },
    { id = 'swipeLeftThenDown', title = 'Delete (you confirm)', gesture = 'swipeLeftThenDown' },
    { id = 'swipeRightThenDown', title = 'Actions', gesture = 'swipeRightThenDown' },
    { id = 'swipeDownThenLeft', title = 'Telegram: Play or download; Instagram: Play or pause reel', gesture = 'swipeDownThenLeft' },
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

-- Which gestures each app has.
local MAPS = {
  ['com.whatsapp'] = { ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record' },
  ['com.facebook.orca'] = { ['swipeRightThenLeft'] = 'DO:ms-send', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeRightAndHold'] = 'DO:ms-answer', ['swipeLeftAndHold'] = 'DO:ms-end', ['swipeUpAndHold'] = 'DO:ms-mic', ['swipeDownAndHold'] = 'DO:ms-mic', ['swipeUpThenRightAndHold'] = 'DO:ms-speaker', ['swipeUpThenLeftAndHold'] = 'DO:ms-speaker', ['swipeDownThenLeftAndHold'] = 'DO:ms-call', ['swipeDownThenRightAndHold'] = 'DO:ms-video' },
  ['org.telegram.messenger'] = { ['swipeLeftThenUp'] = 'DO:tm-save', ['swipeLeftThenDown'] = 'DO:tm-delete', ['swipeRightThenDown'] = 'SHOW_CUSTOM_ACTIONS', ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeDownThenLeft'] = 'DO:tm-play', ['swipeRightThenUp'] = 'DO:tm-copy', ['swipeDownThenRight'] = 'DO:tm-edit', ['swipeUpThenLeft'] = 'DO:tm-forward', ['swipeUpThenRight'] = 'DO:tm-reply' },
  ['ir.ilmili.telegraph'] = { ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['twoFingerDoubleTap'] = 'DO:tg-video', ['threeFingerSwipeUp'] = 'DO:tg-more', ['threeFingerSwipeDown'] = 'COPY', ['threeFingerSwipeLeft'] = 'DO:tg-delchat', ['threeFingerSwipeRight'] = 'DO:tg-clear', ['fourFingerSwipeUp'] = 'DO:tg-pin', ['fourFingerSwipeDown'] = 'DO:tg-copy', ['fourFingerSwipeLeft'] = 'DO:tg-speed', ['twoFingerDoubleTapAndHold'] = 'DO:tg-call' },
  ['it.octogram.android'] = { ['swipeLeftThenUp'] = 'DO:tm-save', ['swipeLeftThenDown'] = 'DO:tm-delete', ['swipeRightThenDown'] = 'SHOW_CUSTOM_ACTIONS', ['swipeRightThenLeft'] = 'RUN:voice-message.cancel', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeDownThenLeft'] = 'DO:tm-play', ['swipeRightThenUp'] = 'DO:tm-copy', ['swipeDownThenRight'] = 'DO:tm-edit', ['swipeUpThenLeft'] = 'DO:tm-forward', ['swipeUpThenRight'] = 'DO:tm-reply', ['twoFingerDoubleTap'] = 'DO:tg-video', ['threeFingerSwipeUp'] = 'DO:tg-more', ['threeFingerSwipeDown'] = 'COPY', ['fourFingerSwipeUp'] = 'DO:tg-pin', ['fourFingerSwipeDown'] = 'DO:tg-copy', ['fourFingerSwipeLeft'] = 'DO:tg-speed', ['twoFingerDoubleTapAndHold'] = 'DO:tg-call' },
  ['com.viber.voip'] = { ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeRightThenLeft'] = 'RUN:voice-message.cancel' },
  ['com.instagram.android'] = { ['swipeDownThenLeft'] = 'DO:ig-play', ['swipeLeftThenRight'] = 'RUN:voice-message.record', ['swipeRightThenLeft'] = 'RUN:voice-message.cancel' },
}
local SAME = { ['com.whatsapp'] = 'com.whatsapp', ['com.whatsapp.w4b'] = 'com.whatsapp', ['com.facebook.orca'] = 'com.facebook.orca', ['org.telegram.messenger'] = 'org.telegram.messenger', ['org.telegram.messenger.web'] = 'org.telegram.messenger', ['org.telegram.messenger.beta'] = 'org.telegram.messenger', ['org.telegram.plus'] = 'org.telegram.messenger', ['ir.ilmili.telegraph'] = 'ir.ilmili.telegraph', ['tw.nekomimi.nekogram'] = 'org.telegram.messenger', ['tw.nekomimi.nekogram.beta'] = 'org.telegram.messenger', ['nekox.messenger'] = 'org.telegram.messenger', ['xyz.nextalone.nagram'] = 'org.telegram.messenger', ['it.octogram.android'] = 'it.octogram.android', ['com.exteragram.messenger'] = 'org.telegram.messenger', ['com.radolyn.ayugram'] = 'org.telegram.messenger', ['uz.unnarsx.cherrygram'] = 'org.telegram.messenger', ['it.owlgram.android'] = 'org.telegram.messenger', ['org.forkgram.messenger'] = 'org.telegram.messenger', ['it.belloworld.mercurygram'] = 'org.telegram.messenger', ['cc.sukazyo.nukogram'] = 'org.telegram.messenger', ['org.vidogram.messenger'] = 'org.telegram.messenger', ['com.viber.voip'] = 'com.viber.voip', ['com.instagram.android'] = 'com.instagram.android' }
local SWITCH = { ['com.whatsapp'] = 'whatsapp', ['com.whatsapp.w4b'] = 'whatsapp', ['com.facebook.orca'] = 'messenger', ['org.telegram.messenger'] = 'telegram', ['org.telegram.messenger.web'] = 'telegram', ['org.telegram.messenger.beta'] = 'telegram', ['org.telegram.plus'] = 'telegram', ['ir.ilmili.telegraph'] = 'telegram', ['tw.nekomimi.nekogram'] = 'telegram', ['tw.nekomimi.nekogram.beta'] = 'telegram', ['nekox.messenger'] = 'telegram', ['xyz.nextalone.nagram'] = 'telegram', ['it.octogram.android'] = 'telegram', ['com.exteragram.messenger'] = 'telegram', ['com.radolyn.ayugram'] = 'telegram', ['uz.unnarsx.cherrygram'] = 'telegram', ['it.owlgram.android'] = 'telegram', ['org.forkgram.messenger'] = 'telegram', ['it.belloworld.mercurygram'] = 'telegram', ['cc.sukazyo.nukogram'] = 'telegram', ['org.vidogram.messenger'] = 'telegram', ['com.viber.voip'] = 'viber', ['com.instagram.android'] = 'instagram' }
-- The steps of each action: what to look for on the screen and what to press.
local ACTIONS = {
  ['ms-send'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Send$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Send$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'BACK' }, { ['type'] = 'end_if' } } },
  ['ms-answer'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Answer', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Answer', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'No call to answer' }, { ['type'] = 'end_if' } } },
  ['ms-end'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^End call', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^End call', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else_if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Decline', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Decline', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'No call to end' }, { ['type'] = 'end_if' } } },
  ['ms-mic'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Unmute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Unmute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else_if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Mute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Mute microphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Microphone button not found' }, { ['type'] = 'end_if' } } },
  ['ms-speaker'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Turn on speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Turn on speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else_if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Turn off speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Turn off speakerphone', ['regex'] = true, ['field'] = 'description', ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Speaker button not found' }, { ['type'] = 'end_if' } } },
  ['ms-call'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Start (an )?)?(audio|voice) call', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Start (an )?)?(audio|voice) call', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['ms-video'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Start (a )?)?video ?(call|chat)', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Start (a )?)?video ?(call|chat)', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['tm-save'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'editing' } } }, { ['type'] = 'command', ['command'] = 'CLEAR_TEXT' }, { ['type'] = 'else' }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^Save', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Save', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Save', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Save', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tm-delete'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'editing' } } }, { ['type'] = 'command', ['command'] = 'GRANULAR_EDITING' }, { ['type'] = 'else' }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^Delete$', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Delete$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Delete$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Delete$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tm-play'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Play|Pause|Download' } } }, { ['type'] = 'perform', ['label'] = 'Play|Pause|Download' }, { ['type'] = 'else' }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Play|Pause|Download)', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Play|Pause|Download)', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tm-copy'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^(Copy|Share)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tm-edit'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^Edit$', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Edit$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Edit$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Edit$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tm-forward'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^Forward$', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Forward$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Forward$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Forward$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tm-reply'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'editing' } } }, { ['type'] = 'command', ['command'] = 'PASTE' }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'SWIPE_LEFT_ON_ITEM' }, { ['type'] = 'end_if' } } },
  ['tg-video'] = { ['steps'] = { { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Video call', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 } } },
  ['tg-more'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Read more', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Read more', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['tg-delchat'] = { ['steps'] = { { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Delete chat', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 } } },
  ['tg-clear'] = { ['steps'] = { { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Clear history', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 } } },
  ['tg-pin'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^(Pin|Unpin)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tg-copy'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'action', ['label'] = 'Message options' } } }, { ['type'] = 'perform', ['label'] = 'Message options' }, { ['type'] = 'tap', ['label'] = '^Copy$', ['regex'] = true, ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'command', ['command'] = 'PERFORM_LONG_CLICK_ACTION' }, { ['type'] = 'wait', ['ms'] = 600 }, { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^Copy$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^Copy$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^(Message options|More options)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Copy$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' }, { ['type'] = 'end_if' } } },
  ['tg-speed'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = 'speed|^2x', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = 'speed|^2x', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'Button not found' }, { ['type'] = 'end_if' } } },
  ['tg-call'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = '^(Mute|Unmute)$', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = '^(Mute|Unmute)$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'tap', ['label'] = '^More options$', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'tap', ['label'] = '^Call', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 3000 }, { ['type'] = 'end_if' } } },
  ['ig-play'] = { ['steps'] = { { ['type'] = 'if', ['condition'] = { { ['test'] = 'item', ['label'] = 'Reel by', ['regex'] = true, ['kind'] = 'clickable' } } }, { ['type'] = 'tap', ['label'] = 'Reel by', ['regex'] = true, ['kind'] = 'clickable', ['timeout'] = 1000 }, { ['type'] = 'else' }, { ['type'] = 'speak_text', ['text'] = 'No reel found' }, { ['type'] = 'end_if' } } },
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
  local function touch() return sf.touch.gesture({ { points = pts, duration = math.min(10000, ms + slideMs) } }) end
  if shell.wholeScreen then return shell.wholeScreen(touch) end
  return touch()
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

-- Writes down an app gesture that did not work, for extras/gesture-report.lua. Only the app, the
-- gesture and the reason: nothing from the screen.
local doing
local function report(why)
  if not doing or not doing.pkg or doing.pkg == '' then return end
  pcall(function()
    local log, key = sf.storage.get('gesturelog', {}), doing.pkg .. '|' .. doing.slot .. '|' .. why
    local e = log[key]
    if not e then
      local count, oldest = 0, nil
      for k, x in pairs(log) do
        count = count + 1
        if not oldest or x.at < log[oldest].at then oldest = k end
      end
      if count >= 60 then log[oldest] = nil end
      e = { app = doing.pkg, slot = doing.slot, what = doing.what, why = why, n = 0 }
      log[key] = e
    end
    e.n, e.at = e.n + 1, os.time()
    pcall(function() e.version = tostring(context():getPackageManager():getPackageInfo(doing.pkg, 0).versionName) end)
    sf.storage.set('gesturelog', log)
  end)
end
shell.report = report

local function nameOf(s) return table.concat({ s.label or '', tostring(s.regex), s.field or '', s.kind or '' }, '|') end

-- An action that the focused item, or one around it, offers to screen readers: { item, id }.
-- "names" are beginnings, with | between them.
local function offered(names)
  local item = sf.screen.focused()
  for _ = 1, 4 do
    if not item then return nil end
    for _, a in ipairs(item.actions or {}) do
      for name in names:gmatch('[^|]+') do
        if a.label and a.label:lower():sub(1, #name) == name:lower() then return { item = item, id = a.id } end
      end
    end
    item = item:parent()
  end
end

local function editing()
  local item = sf.screen.focused()
  return item ~= nil and item.editable == true
end

-- "seen" keeps the item that a test found, so that the tap after it needn't search again.
local function met(tests, seen)
  seen.name = nil
  for _, t in ipairs(tests or {}) do
    local item = t.test == 'item' and sf.screen.find(query(t)) or nil
    local yes = item ~= nil
    if yes then seen.name, seen.item = nameOf(t), item end
    if t.test == 'action' then yes = offered(t.label) ~= nil elseif t.test == 'editing' then yes = editing() end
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
    elseif s.type == 'perform' then
      local a = offered(s.label)
      if not a or not a.item:perform(a.id) then report('action not offered: ' .. tostring(s.label)) sf.playSound('end') return end
    elseif s.type == 'speak_text' then
      sf.speak(s.text)
      if tostring(s.text):lower():find('not found', 1, true) then       -- what it looked for, from the setup
        local first
        for _, x in ipairs(steps) do for _, t in ipairs(x.condition or {}) do first = first or t.label end end
        report('button not found: ' .. tostring(first))
      end
    elseif s.type == 'tap' then
      local item = seen.name == nameOf(s) and seen.item or sf.screen.waitFor(query(s), s.timeout or 3000, 100)
      seen.name = nil
      if not item then report('button not found: ' .. tostring(s.label)) sf.playSound('end') sf.speak('Button not found') return end
      local name = item.contentDescription or item.text       -- say what was pressed
      if not sf.screen.click(item) then report('click refused: ' .. tostring(s.label)) sf.playSound('end') return end
      if name and name ~= '' and utf8.len(name) and utf8.len(name) <= 80 then sf.speak(name) end
    elseif s.type == 'touch_hold' then
      local start = s.record and record or hold
      if not start(s) then report('hold failed: ' .. tostring(s.label)) sf.playSound('end') return end
    end
    i = i + 1
  end
end

local voice = (function()
-- One gesture records a voice message and the same one sends it; another cancels it.
-- As his Jieshuo gesture does ("Record voice message", then "swipe up"), it moves to the button and
-- has SandFly itself hold it and swipe up, so that the recording locks. Messenger's button is
-- clicked. It says what it pressed, before a recording and after it, never into it.
-- While Telegram records,
-- its Send and Cancel say yes to a click but do nothing, so they are touched. All apps made from
-- Telegram's code, such as Telegraph, Nekogram and OctoGram, have the same buttons.
-- Viber hides its button from screen readers, so its place is worked out from the message box beside it.
-- Instagram's is looked for by name, as one press starts and locks a recording there; if the row has
-- only More, it is looked for in that. A button with another name is never pressed for it.
-- What a gesture does is decided by the buttons on the screen, read anew: Send there means send, the
-- button for a new recording means record. The microphone decides only when both are there, as buttons
-- of the last recording can stay for a moment. Afterwards either of them can tell that it has worked.
-- Phones open microphones of their own (source 16 on his Samsung), and apps can use others than usual.
local M = {}

local function uptime()
  local ok, t = pcall(function() return java.import('android.os.SystemClock'):uptimeMillis() end)
  return ok and t or os.time() * 1000
end

-- What one gesture did, step by step with its time, for the log of this script and the report.
local try
-- Says what went wrong and has it written down for the gesture report.
local function failed(text)
  if try then try.failed = true try[#try + 1] = uptime() - try.at .. ' ' .. text end
  if shell and shell.report then shell.report(text) end
  sf.speak(text)
end

-- What the last tries did, for the focus report. No names of people or texts.
local function note(text)
  if try and #try < 40 then try[#try + 1] = uptime() - try.at .. ' ' .. text end
  if not shell then return end
  shell.keyboard = shell.keyboard or {}
  table.insert(shell.keyboard, uptime() % 1000000 .. ' voice ' .. text)
  if #shell.keyboard > 30 then table.remove(shell.keyboard, 1) end
end

-- Android's kinds of recording that an app's voice message can be: default, microphone, camera, speech,
-- unprocessed and performance. Left out: calls, sound of the phone itself, "Hey Google" (1999), and what the
-- maker of the phone adds. His Samsung opens a source 16 of its own now and then, with no app recording;
-- counted as one, it made a first swipe try to send instead of record.
local APP_SOURCES = { [0] = true, [1] = true, [5] = true, [6] = true, [9] = true, [10] = true }

local function service() return java.import('io.github.aaron_gh.sandfly.screenreader.SandFlyService'):getInstance() end

-- How many recordings are running, or nil when Android doesn't tell.
local function microphones()
  local ok, count = pcall(function()
    local n = 0
    local list = java.import('android.app.ActivityThread'):currentApplication():getSystemService('audio'):getActiveRecordingConfigurations()
    for i = 0, list:size() - 1 do
      local one = list:get(i)
      local source = one:getClientAudioSource()
      -- Nor an app in the background, which Android gives only silence.
      local ok, silent = pcall(function() return one:isClientSilenced() end)
      if APP_SOURCES[source] and not (ok and silent == true) then n = n + 1 end
    end
    return n
  end)
  return ok and count or nil
end

-- Whether an app records. "others" are recordings that ran before and have nothing to do with it.
local others = 0
local function microphone()
  local n = microphones()
  if n and n < others then others = n end          -- one that ran before has ended meanwhile
  if n then return n > others end
  return nil
end

-- A private field of SandFly's service. The service that runs is TalkBackService, which is only a
-- small class on top of SandFlyService, so the field is looked for in the classes below it too.
local function inner(s, name)
  local class = s:getClass()
  for _ = 1, 4 do
    local ok, field = pcall(function() return class:getDeclaredField(name) end)
    if ok and field then
      field:setAccessible(true)
      return field:get(s)
    end
    class = class:getSuperclass()
  end
  error('no field ' .. name)
end

local function fingerUp()
  -- First the finger of the swipe itself has to be gone: opened too early, SandFly never hears it
  -- lift, and then holds back every later touch of a script. If it is still waiting, tell it.
  pcall(function()
    local Monitor = java.import('io.github.aaron_gh.sandfly.screenreader.TouchInteractionMonitor')
    for k = 1, 38 do
      if not Monitor:isFingerDown() then
        if k > 1 then note('his finger lifted') end
        return
      end
      sf.sleep(40)
    end
    note('finger never lifted')
    local field = service():getClass():getClassLoader():loadClass('io.github.aaron_gh.sandfly.screenreader.TouchInteractionMonitor'):getDeclaredField('fingerDown')
    field:setAccessible(true)
    field:setBoolean(nil, false)
  end)
end

-- A touch that was cut off can leave the screen open to the app, and then SandFly refuses its own
-- "Hold then swipe up on item". This closes it.
local function closeScreen()
  pcall(function()
    local Part = java.import('io.github.aaron_gh.sandfly.screenreader.Feedback')
    local Lock = java.import('io.github.aaron_gh.sandfly.screenreader.Feedback$PassThroughMode$Action').LOCK_PASS_THROUGH
    if java.import('io.github.aaron_gh.sandfly.screenreader.macros.PassThroughTouch'):isRunning() then return end
    local s = service()
    inner(s, 'pipeline'):getFeedbackReturner():returnFeedback(nil, Part:passThroughMode(Lock, java.new(java.import('android.graphics.Region'))))
  end)
end

-- While a script touches the screen, SandFly lets touches through to the app, but only as far down
-- as its own idea of the screen's height, which can leave out the lowest part. A button there, as
-- in chats without a keyboard, was explored instead of pressed. This opens the whole screen.
local function wholeScreen(touch)
  fingerUp()
  local answer, pipeline, Part, Lock
  local ready = pcall(function()
    local s = service()
    pipeline = inner(s, 'pipeline')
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
  for _ = 1, 170 do
    if over then break end
    sf.sleep(30)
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
-- SandFly's own touch in the middle of an item, over the whole screen.
local function press(item, wait)
  local sent
  local ok = pcall(function()
    local b = item.bounds
    local rect = java.new(java.import('android.graphics.Rect'), b.left, b.top, b.right, b.bottom)
    local Touch, s = java.import('io.github.aaron_gh.sandfly.screenreader.macros.PassThroughTouch'), service()
    s:getMainExecutor():execute(java.proxy('java.lang.Runnable', { run = function() sent = Touch:tap(s, rect) end }))
    for _ = 1, 10 do
      if sent ~= nil then break end
      sf.sleep(50)
    end
  end)
  if ok and sent then sf.sleep(wait or 500) return true end
  return wholeScreen(function() return item:tap() end)
end

-- When a recording was last sent or cancelled here.
local stopped = -1e9
local function say(text)
  note('said ' .. text)
  if try then try.sent = text end
  if text == 'Sent' or text == 'Cancelled' then stopped = uptime() end
  sf.speak(text, { interrupt = true })
end

-- Moves the focus to an item and makes sure it is there: SandFly's command acts on the focus, and
-- just after a recording the focus can still be moving somewhere else.
local function focusOn(item)
  for _ = 1, 4 do
    item:focus()
    for k = 1, 5 do
      sf.sleep(50)
      local f = sf.screen.focused()
      local a, b = f and f.bounds, item.bounds
      if a and b and a.left == b.left and a.top == b.top and a.right == b.right and a.bottom == b.bottom then return true end
      if not b or not a and k >= 3 then return true end
    end
  end
  note('focus did not arrive')
  return false
end

-- Waits until the microphone is on or off. nil when Android doesn't tell.
local function becomes(want)
  local same = 0
  for _ = 1, 16 do
    sf.sleep(60)
    local on = microphone()
    if on == nil then return nil end
    same = on == want and same + 1 or 0
    if same >= (want and 3 or 1) then return true end
  end
  return false
end

local function forget() pcall(function() service():clearCache() end) end

-- After Send or Cancel was pressed: whether the recording has ended. "before" is what the microphone was,
-- "gone" looks whether the buttons of the recording have gone. nil when neither tells.
local function ended(before, gone)
  for k = 1, 16 do
    sf.sleep(60)
    local on = microphone()
    if before and on == false then note('microphone off') return true end
    if k % 4 == 0 then
      forget()
      if gone() then note('its buttons are gone') return true end
      if on == nil and k >= 8 then return nil end
    end
  end
  return false
end

local SEND, CANCEL = named('Send', true), named('Cancel', true)

local WHATSAPP = {
  record = { id('fab'), id('speaker_btn') },
  cancel = { id('decline_incoming_call_view'), id('end_call_btn'), id('call_notification'), id('voice_note_cancel_btn'), id('voice_note_draft_discard_btn'), id('unread_divider_tv') },
}

-- Jieshuo's { "the button", "swipe up" }: focus on the button, then SandFly's command Hold then
-- swipe up on item. "find" gives the button, "seen" tells about recording when Android doesn't.
-- One short vibration: it is recording now, and goes on by itself. A sound or a word would be in the message.
-- Not sf.vibrate, which is silent when SandFly's own vibration is off, as his is. It counts as an alarm,
-- as the phone's setting for touch feedback can be off too.
local function buzz()
  if not try or try.buzzed then return end
  try.buzzed = true
  local ok, on = pcall(function() return sf.settings.get('buzz') end)      -- a setting of the public scripts
  if ok and on == false then return end
  ok, on = pcall(function()
    local vibrator = java.import('android.app.ActivityThread'):currentApplication():getSystemService('vibrator')
    local effect = java.import('android.os.VibrationEffect'):createOneShot(80, 255)
    if not pcall(function() vibrator:vibrate(effect, java.import('android.os.VibrationAttributes'):createForUsage(17)) end) then vibrator:vibrate(effect) end
  end)
  note(ok and 'vibrated' or 'no vibration: ' .. tostring(on))
end
local function recorded() if try then try.recording = true end buzz() end

-- Whether this phone lets a script make a touch in parts.
local function canDrag()
  return (pcall(function() java.new(java.import('android.graphics.Path')):moveTo(1, 1) end))
end

-- Holds a button only until the app records, pulls up at once, and lets go when the app shows that it has
-- locked. SandFly's own "Hold then swipe up" holds for the long-press time and 0.3 s more, for every app;
-- Telegram records after 0.15 s. The finger stays down between the parts of the touch, so each part can
-- wait for what the app does. nil when this can't be done here, else whether it recorded and locked.
local function dragWhenRecording(x, y, seen)
  local up, bad, down, stroke, at = uptime(), nil, false, nil, y
  local function part(toX, toY, time, more)
    local path = java.new(java.import('android.graphics.Path'))
    path:moveTo(at == y and not down and x or x + 1, at)
    path:lineTo(toX, toY)
    if stroke then stroke = stroke:continueStroke(path, 0, time, more)
    else stroke = java.new(java.import('android.accessibilityservice.GestureDescription$StrokeDescription'), path, 0, time, more) end
    local builder = java.new(java.import('android.accessibilityservice.GestureDescription$Builder'))
    builder:addStroke(stroke)
    if service():dispatchGesture(builder:build(), nil, nil) ~= true then error('touch refused', 0) end
    down, at = more, toY
  end
  local d = sf.device.info().screen.density or 3
  if d > 20 then d = d / 160 end
  local far = math.min(math.floor(220 * d), y - 60)
  if far < 80 * d then return nil end
  if shell then shell.holding = uptime() + 4000 end
  local on, locked = false, false
  local ok, why = pcall(wholeScreen, function()
    sf.sleep(350)                                 -- Android lets touches through to the app a moment later
    note('finger down')
    part(x + 1, y, 50, true)
    up = uptime()
    sf.sleep(150)
    while uptime() - up < 700 do
      if microphone() then on = true break end
      sf.sleep(20)
    end
    note(on and 'microphone on, drag' or 'no microphone, drag')
    part(x + 1, y - far, 250, true)
    sf.sleep(300)
    -- An app that was busy starting may have seen only the end of the drag: then pull on, not let go,
    -- as letting go would send what there is.
    for k = 1, 8 do
      forget()
      locked = seen() and true or false
      if locked then buzz() break end
      if k == 4 and at > 60 + 80 * d then
        note('not locked yet, drag on')
        part(x + 1, math.floor(at - 80 * d), 200, true)
        sf.sleep(200)
      end
      sf.sleep(50)
    end
    note(locked and 'locked, finger up' or 'lock not seen, finger up')
    part(x + 1, at - 1, 20, false)
    sf.sleep(60)
  end)
  if not ok then note('own touch: ' .. tostring(why)) end
  if down then pcall(part, x + 1, at - 1, 20, false) sf.sleep(60) end
  if shell then shell.holding = uptime() + 500 end
  if locked then return true, true end
  -- The lock can't be seen in every app: it still records with the finger up.
  local still = 0
  for _ = 1, 6 do
    sf.sleep(70)
    local now = microphone()
    if now == nil or not on then forget() now = seen() end
    if now then on = true end
    still = now and still + 1 or 0
    if still >= 3 then return true, true end
  end
  return on, false
end

local function middle(item)
  local b = item.bounds
  return (b.left + b.right) // 2, (b.top + b.bottom) // 2
end

local function holdAndSwipeUp(find, seen, name)
  others = microphones() or 0                     -- this app isn't recording: its button is there
  -- Spoken while the screen opens for the touch, so it isn't in the message and takes no time.
  local first = find()
  if first and canDrag() then
    sf.speak(name, { interrupt = true })
    local x, y = middle(first)
    local on, locked = dragWhenRecording(x, y, seen)
    if locked then recorded() return true end
    if on then failed('It recorded but did not lock. A short message may have been sent') return true end
    note('own touch did nothing, now SandFly\'s')
  else
    sf.speak(name, { interrupt = true, wait = true })
  end
  local before = sf.screen.focused()
  local good
  fingerUp()
  for try = 1, 3 do
    if try > 1 then closeScreen() sf.sleep(300) end
    local item
    for _ = 1, 6 do                                 -- it comes back a moment after the last recording
      item = find()
      if item then break end
      sf.sleep(100)
    end
    if not item then failed('Recording did not start') break end
    local mute = sf.feedback.mute({ speech = true, sounds = true }, 4000)
    local there = focusOn(item)
    note(there and 'touch' or 'no focus, no touch')
    if there then sf.commands.run('HOLD_SWIPE_UP_ON_ITEM') end
    local was, steady, from = false, 0, uptime()
    -- Recording after the finger has gone up is recording that has locked. Its end is SandFly's to tell;
    -- without that, it takes less than 1.4 seconds.
    for k = 1, 40 do
      sf.sleep(70)
      local on = microphone()
      if not on and (on == nil or k % 3 == 0 and uptime() - from >= 900) then
        if on == false then forget() end
        on = seen() and true or false
        if on then steady = 2 end
      end
      if on and not was then note('microphone on') end
      was = was or on
      steady = on and steady + 1 or 0
      local took = uptime() - from
      local fine, running = pcall(function() return java.import('io.github.aaron_gh.sandfly.screenreader.macros.PassThroughTouch'):isRunning() end)
      local up = took >= 1500 or took >= 800 and fine and running == false
      if up and steady >= 3 then good = true break end
      if up and was and not on and k % 3 == 0 then break end
      if took > 2300 then break end
    end
    pcall(function() mute.release() end)
    note(name .. ', try ' .. try .. ', recorded ' .. tostring(was) .. ', locked ' .. tostring(good))
    if good then recorded() break end
    if was then failed('It recorded but did not lock. A short message may have been sent') break end
    if try == 3 then failed('Recording did not start') end
  end
  -- Back to where he was, without a word.
  if before then
    pcall(function()
      local back = before:refresh()
      if not back then return end
      local mute = sf.feedback.mute({ speech = true, sounds = true }, 1000)
      back:focus()
      sf.sleep(60)
      mute.release()
    end)
  end
  return true
end

-- Clicks, and touches it if the app didn't notice. "done" is said once it has worked.
local function clickAway(item, gone, done)
  for _, way in ipairs({ function() return sf.screen.click(item) end, function() return press(item:refresh() or item, 150) end }) do
    local before = microphone()
    note('press')
    pcall(way)
    if ended(before, gone) ~= false then say(done) return true end
  end
  failed(done .. ': did not work')
  return true
end

-- In the order of his Jieshuo gestures.
local function whatsapp(mode)
  if mode == 'record' then
    local function button()
      local n, item = look({ id('accept_incoming_call_view'), id('voice_note_btn') }, 'id')
      return item, n
    end
    local function sending() return (select(2, look({ SEND }, 'contentDescription'))) end
    local send = sending()
    local item, n = button()
    if item and n == 1 then
      focusOn(item)
      sf.commands.run('HOLD_SWIPE_UP_ON_ITEM')
      return true
    end
    note((send and 'Send ' or '') .. (item and 'voice button' or ''))
    if send and microphone() then return clickAway(send, function() return not sending() end, 'Sent') end
    if item then return holdAndSwipeUp(button, function() return sending() ~= nil end, 'Record') end
    if send then
      sf.screen.click(send)
      say('Sent')
      return true
    end
  end
  local r, i = look(WHATSAPP[mode], 'id')
  if mode == 'cancel' and r == 1 then
    focusOn(i)
    sf.commands.run('HOLD_SWIPE_UP_ON_ITEM')
    return true
  end
  if not i and mode == 'cancel' and look({ SEND }, 'contentDescription') then     -- newer versions name it only in words
    r, i = look({ named('Cancel'), named('Delete'), named('Discard') }, 'contentDescription')
  end
  if not i then return false end
  local name = i.contentDescription or i.text or tostring(i.id):match('([^/]+)$'):gsub('_', ' ')
  sf.screen.click(i)
  say(mode == 'cancel' and microphone() ~= nil and name:lower():find('cancel') and 'Cancelled' or name)
  return true
end

local function messenger(mode)
  if mode ~= 'record' then return false end
  local rank, item = look({ SEND, named('Record voice message'), named('Open audio recorder') }, 'contentDescription')
  if not rank then return false end
  if rank == 1 then
    sf.screen.click(item)
    say('Sent')
    return true
  end
  -- It records at once, so what is being said would be in the message.
  sf.speak('Record', { interrupt = true, wait = true })
  sf.sleep(200)
  others = microphones() or 0
  local done = sf.screen.click(item:refresh() or item)
  if becomes(true) then recorded() end
  return done
end

-- Holds until the app really records, and goes on after the finger is lifted. "seen" is what to
-- go by when Android doesn't tell. A touch that never came through is made again.
local function holdUntilRecording(place, seen, ways)
  others = microphones() or 0
  local fast = canDrag()
  sf.speak('Record', { interrupt = true, wait = not fast })
  if fast then
    local x, y = place(1)
    if not x then return nil end
    local on, locked = dragWhenRecording(x, y, seen)
    if locked then recorded() return true, x end
    if on then
      failed('It recorded but did not lock. A short message may have been sent')
      return false
    end
  end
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
      if not on then on = seen() end
      was = was or on
      good = on and good + 1 or 0
      if good >= 3 then return true, x end        -- locked: it goes on without the finger
    end
    if was then
      failed('It recorded but did not lock. A short message may have been sent')
      return false
    end
  end
  failed('Recording did not start')
  return false
end

-- What Telegram draws itself while a recording is locked, "Send" and "Cancel", are texts without a
-- description in the lower half of the screen. Android can call them not visible, so that isn't asked.
local function drawn(name)
  local half, best = (sf.device.info().screen.height or 0) // 2, nil
  for _, i in ipairs(sf.screen.findAll({ matches = '^' .. name .. '$' }, 20)) do
    if not i.contentDescription and (i.text or ''):lower() == name:lower() and i.bounds and i.bounds.bottom > half
      and not i.editable and (not best or i.bounds.top > best.bounds.top) then best = i end
  end
  return best
end

-- For the log: which of the buttons for recording the app shows now, and which microphones are in use.
local function shown()
  local out = {}
  for _, i in ipairs(sf.screen.findAll({ matches = '^(send|cancel|pause|resume|stop|slide to cancel|record (voice|video) message.*)$' }, 12)) do
    out[#out + 1] = (i.contentDescription or i.text or '?'):sub(1, 24) .. (i.visible == false and ' (hidden)' or '')
  end
  pcall(function()
    local list = java.import('android.app.ActivityThread'):currentApplication():getSystemService('audio'):getActiveRecordingConfigurations()
    for k = 0, list:size() - 1 do
      local ok, silent = pcall(function() return list:get(k):isClientSilenced() end)
      out[#out + 1] = 'mic source ' .. list:get(k):getClientAudioSource() .. (ok and silent == true and ' silenced' or '')
    end
  end)
  return #out > 0 and table.concat(out, ', ') or 'nothing'
end

-- Telegram's Send and Cancel while a recording is locked. Its button for a new recording is hidden
-- then; if that is shown as well, one of them is left over, and the microphone decides.
local function locked()
  local send, cancel = drawn('Send')
  if not send then return nil end
  cancel = drawn('Cancel')
  if not cancel then return nil end
  local _, button = look({ named('Record voice message'), named('Record video message') })
  if button and (send.visible == false or microphone() == false) then return nil end
  return send, cancel
end

local function telegram(mode)
  local send, cancel = locked()
  for _ = 1, 3 do                                 -- just locked: they are drawn a moment later
    if send or look({ named('Record voice message'), named('Record video message'), SEND, named('Open navigation menu') }) then break end
    sf.sleep(120)
    forget()
    send, cancel = locked()
  end
  note(send and 'Send and Cancel are there' or 'no Send')
  local function over() return not locked() end
  if send then
    local item = mode == 'cancel' and cancel or send
    for _ = 1, 2 do
      local before = microphone()
      note('press')
      press(item, 100)
      if ended(before, over) ~= false then say(mode == 'cancel' and 'Cancelled' or 'Sent') return true end
      forget()
      send, cancel = locked()
      item = mode == 'cancel' and cancel or send
      if not item then say(mode == 'cancel' and 'Cancelled' or 'Sent') return true end
    end
    failed(mode == 'cancel' and 'It was not cancelled' or 'It was not sent')
    return true
  end
  if mode == 'cancel' then
    local rank, item = look({ named('Cancel voice recording'), named('Stop', true), named('Unread Messages') })
    if not rank then return false end
    local name = item.contentDescription or item.text
    sf.screen.click(item)
    say(name)
    return true
  end
  -- On the list of chats: Saved Messages, as in Jieshuo.
  if look({ named('Open navigation menu') }) and look({ named('New Message', true) }) then
    local _, saved = look({ named('Saved Messages', true) })
    if not saved then return false end
    sf.screen.click(saved)
    say('Saved Messages')
    return true
  end
  local rank, item = look({ SEND, named('Go to message'), named('Record voice message'), named('Record video message') })
  -- A chat that is still being drawn has a text box before it has the button.
  for _ = 1, 5 do
    if rank or not sf.screen.find({ editable = true, visible = true }) then break end
    sf.sleep(200)
    pcall(function() service():clearCache() end)
    rank, item = look({ SEND, named('Go to message'), named('Record voice message'), named('Record video message') })
  end
  if rank == 2 then                               -- further up in the chat: record all the same
    local r, i = look({ named('Record voice message'), named('Record video message') })
    if r then rank, item = r + 2, i end
  end
  note('found ' .. tostring(rank))
  if rank == 1 and not item.contentDescription then  -- left over from the last recording
    rank, item = look({ named('Go to message'), named('Record voice message'), named('Record video message') })
    rank = rank and rank + 1
  end
  if not rank then return false end
  if rank <= 2 then
    sf.screen.click(item)
    say(rank == 1 and 'Sent' or 'Go to message')
    return true
  end
  if rank == 4 then                               -- set to video: a short touch changes it to voice
    press(item, 100)
    for _ = 1, 10 do
      sf.sleep(80)
      forget()
      rank, item = look({ named('Record voice message') })
      if rank then break end
    end
    if not rank then failed('Voice messages are off in this chat') return true end
  end
  local done = holdAndSwipeUp(function()
    local _, button = look({ named('Record voice message') })
    return button
  end, function() return locked() ~= nil end, 'Record')
  if try and not try.failed and not try.sent then
    forget()
    if not drawn('Send') then try.unsure = true note('Telegram shows no Send') end
  end
  return done
end

-- Apps whose button screen readers can't reach. "at" is where it is when nothing on the screen
-- tells: a part of the width of the screen, or so many points right of the message box.
local HIDDEN = {
  ['com.viber.voip'] = { send = { 'send_button', 'btn_send', 'send_message' }, voice = { 'record_voice', 'voice_message', 'btn_ptt', 'record_button' },
    across = 0.917, ways = { { 700, 400 }, { 1100, 450 } } },
  ['com.instagram.android'] = { send = { 'row_thread_composer_direct_send_button', 'row_thread_composer_button_send', 'row_thread_composer_button_send_prism', 'row_thread_composer_send_button_container', 'voice_send_button' },
    voice = { 'row_thread_composer_voice', 'row_thread_composer_button_voice', 'row_thread_composer_mic' }, beside = 24, eyes = true, ends = true, press = true, ways = { { 700, 220 }, { 1000, 260 } } },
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

-- What the names of a button for voice messages have in them, and what those of other things have.
local function voiceName(i)
  for _, t in ipairs({ i.contentDescription or '', i.text or '', i.tooltip or '', i.hint or '' }) do
    t = t:lower()
    if #t <= 80 and (t:find('voice', 1, true) or t:find('record', 1, true) or t:find('microphone', 1, true) or t:find('audio message', 1, true) or t:find('audio clip', 1, true))
      and not (t:find('play', 1, true) or t:find('pause', 1, true) or t:find('call', 1, true) or t:find('video', 1, true) or t:find('sent', 1, true)
        or t:find('seen', 1, true) or t:find('%d:%d%d') or t:find('second', 1, true) or t:find(' from ', 1, true) or t:find('effect', 1, true)) then return true end
  end
  return false
end

-- The button by name, also when the app says that it isn't shown. In the row of the message box, or
-- anywhere below "above".
local function voiceButton(f, above)
  local top, bottom = above or f and f.bounds.top - 40, above and 1e9 or f and f.bounds.bottom + 40
  if not top then return nil end
  local best
  for _, i in ipairs(sf.screen.findAll({ matches = 'voice|record|microphone|audio (message|clip)' }, 60)) do
    local b = i.bounds
    if b and not i.editable and b.right > b.left and b.bottom > top and b.top < bottom and voiceName(i) and (not best or i.clickable and not best.clickable) then best = i end
  end
  if best or above or not f or not sf.screen.at then return best end
  -- What a finger would find there, step by step.
  local info = sf.device.info().screen
  local y = (f.bounds.top + f.bounds.bottom) // 2
  for x = math.floor(info.width * 0.4), info.width - 10, math.max(20, info.width // 40) do
    local ok, i = pcall(sf.screen.at, x, y)
    if ok and i and not i.editable and voiceName(i) then return i end
  end
end

-- The names in the row of the message box, for the report: buttons only, nothing that somebody wrote.
local function rowNames(f)
  local out = {}
  for _, i in ipairs(sf.screen.findAll({ kind = 'clickable' }, 200)) do
    local b = i.bounds
    if b and not i.editable and b.bottom > f.bounds.top and b.top < f.bounds.bottom then
      out[#out + 1] = tostring(i.contentDescription or i.id or i.className):match('([^/]*)$'):gsub('[\128-\255]+', '~'):sub(1, 40)
    end
  end
  return table.concat(out, ' | ')
end

-- Instagram: one press on the button. nil when there is no button with such a name.
local function pressToRecord(f)
  local item = byId({ 'row_thread_composer_voice', 'row_thread_composer_button_voice', 'row_thread_composer_mic' }) or voiceButton(f)
  if not item then
    -- The row can be folded up behind More.
    for _, i in ipairs(sf.screen.findAll({ matches = '^(more|open more|see more|show more|expand|plus$|add$)', kind = 'clickable' }, 20)) do
      local b = i.bounds
      if b and not i.editable and b.bottom > f.bounds.top and b.top < f.bounds.bottom then
        sf.screen.click(i)
        for _ = 1, 6 do
          sf.sleep(200)
          item = voiceButton(nil, f.bounds.top - (sf.device.info().screen.height or 2340) // 2)
          if item then break end
        end
        if not item then sf.commands.run('BACK') sf.sleep(300) end
        break
      end
    end
  end
  if not item then return nil end
  note('button ' .. tostring(item.contentDescription or item.id or item.className):sub(1, 60))
  sf.speak('Record', { interrupt = true, wait = true })
  sf.sleep(150)
  others = microphones() or 0
  for _, way in ipairs({ function() return sf.screen.click(item) end, function() return press(item:refresh() or item) end }) do
    note('press')
    pcall(way)
    local ok = becomes(true)
    if not ok then
      if ok == nil then sf.sleep(300) end
      forget()
      ok = look({ CANCEL, named('Delete'), named('Discard'), SEND }) and true or false
    end
    if ok then note('recording') recorded() return true end
  end
  return false, item
end

-- Whether what is drawn at a place has a name that is not one for voice messages.
local function otherButton(x, y)
  if not sf.screen.at then return false end
  local ok, i = pcall(sf.screen.at, x, y)
  if not ok or not i or i.editable then return false end
  local name = i.contentDescription or i.text or ''
  return i.clickable and name ~= '' and not voiceName(i)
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
    local known = sf.storage.get('voice.x2', {})[package .. info.width]
    if known and (try or 1) == 1 and not otherButton(known, y) then return known, y end
    local from = b.right < info.width * 0.85 and b.right - 6 * d or b.left + (b.right - b.left) * 0.45
    local ok, seen = pcall(icons, from, info.width, y, d)
    for _, x in ipairs(ok and seen or {}) do if not otherButton(x, y) then return x, y end end
    if ok and seen[1] then return nil end      -- every picture there is another button
    if not ok then sf.log.warn('voice-message', tostring(seen)) end
  end
  -- An unnamed picture just right of the text is the microphone.
  local first
  for _, i in ipairs(sf.screen.findAll({ kind = 'clickable', visible = true }, 200)) do
    local c = i.bounds
    if c and not i.editable and c.left >= b.right - 60 * d and c.top < y and c.bottom > y and c.right - c.left < 80 * d
      and c.left > (b.left + b.right) // 2 and (not first or c.left < first.bounds.left) then first = i end
  end
  if first and not (app.press and (first.contentDescription or first.text) and not voiceName(first)) then return middle(first) end
  local x = math.min(math.floor(b.right + app.beside * d), info.width - 20)
  if otherButton(x, y) then return nil end
  return x, y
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
    if app.press then                             -- by its buttons: a recording has Send, no voice button
      local f = box()
      local sending = look({ SEND, named('Send voice'), named('Send message') }) or byId(app.send)
      if not sending and (not on or f and voiceButton(f)) then return false end
    elseif not on then return false end
    local _, item = look({ CANCEL, named('Delete'), named('Discard'), named('Trash'), named('Remove') })
    if item then
      sf.screen.click(item)
      say('Cancelled')
      return true
    end
    if app.ends then
      if rowEnd(package, false) then say('Cancelled') else failed('Cancel button not found') end
      return true
    end
    return false
  end
  local _, item = look({ SEND, named('Send voice'), named('Send message') })
  item = item or byId(app.send)
  if item then
    if not app.press or not on then
      sf.screen.click(item)
      say('Sent')
      return true
    end
    return clickAway(item, function() return not look({ SEND, named('Send voice'), named('Send message') }) and not byId(app.send) end, 'Sent')
  end
  local f = box()
  if on and app.press and not item and f and voiceButton(f) then
    -- The button for a new recording is there and Send is not: something else has the microphone.
    others = microphones() or 0
    on = false
    note('no Send, but the voice button. Shown: ' .. shown())
  end
  if on and app.ends then
    if rowEnd(package, true) then say('Sent') else failed('Send button not found') end
    return true
  end
  local typed = f and f.text and f.text ~= '' and f.text ~= f.hint and not f.text:find('^Message') and not f.text:find('^Write') and not f.text:find('^Type')
  if on or typed then                             -- Send is where the microphone was
    if not app.across then failed('Send button not found') return true end
    local x, y = place(app, package)
    if x then
      wholeScreen(function() return sf.touch.tap(x, y) end)
      say('Sent')
      return true
    end
    failed('Send button not found')
    return true
  end
  if not f and not byId(app.voice) then return false end
  if app.press and f then
    local done = pressToRecord(f)
    if done then return true end
    if done == false then failed('Recording did not start') return true end
    note('no button by name')
    if not place(app, package) then
      failed('Voice message button not found')
      return true
    end
  end
  local good, x = holdUntilRecording(function(try) return place(app, package, try) end, function() return look({ CANCEL, named('Delete'), named('Discard'), SEND }) and true or false end, app.ways)
  if app.eyes then
    local all, name = sf.storage.get('voice.x2', {}), package .. sf.device.info().screen.width
    if good and x or good == false then all[name] = good and x or nil sf.storage.set('voice.x2', all) end
  end
  return true
end

-- One line for each gesture, by app: in the log of this script, which "Copy log" on its page copies, in
-- the last 15 minutes, and the last five of each app in the gesture report. After a failure also the
-- names of the buttons beside the message box. No messages and no names of people.
local function writeDown(package, mode, done)
  local t = try
  try = nil
  if not t then return end
  t.took = uptime() - t.at
  pcall(function()
    if t.failed or done == false then
      local f = box()
      t[#t + 1] = f and 'row: ' .. rowNames(f) or 'no message box'
    end
  end)
  pcall(function() t[#t + 1] = 'now shown: ' .. shown() end)
  pcall(function()
    local version = '?'
    pcall(function() version = tostring(java.import('android.app.ActivityThread'):currentApplication():getPackageManager():getPackageInfo(package, 0).versionName) end)
    local on = microphones()
    -- What the phone tells, not what this tool hoped for.
    local line = (t.failed or done == false) and 'FAILED ' or t.unsure and 'UNSURE ' or t.sent and t.sent:upper() .. ' ' or mode == 'record' and ((t.recording or on and on > 0) and 'RECORDING ' or 'UNSURE ') or 'ok '
    line = line .. package .. ' ' .. version .. ', ' .. mode .. ', took ' .. t.took .. ' ms: ' .. table.concat(t, '; ')
    if #line > 1200 then line = line:sub(1, (utf8.offset(line, 0, 1200) or 1200) - 1) end
    pcall(function() if t.failed or t.unsure or done == false then sf.log.warn('voice', line) else sf.log.info('voice', line) end end)
    if shell and shell.log then shell.log('voice', line) end
    local all = sf.storage.get('voicelog', {})
    local list = all[package] or {}
    list[#list + 1] = os.date('%d %b %H:%M ') .. line
    while #list > 5 do table.remove(list, 1) end
    all[package] = list
    sf.storage.set('voicelog', all)
  end)
end

local busy, last = false, -1e9
-- mode: record (or send) and cancel. False, without having waited, when there is nothing to do here.
local waiting                                      -- a gesture made while the one before was still at work
function M.run(mode)
  if busy and uptime() - busy < 15000 then
    -- Made again long after: he means to send or cancel. At once is the same swipe felt twice.
    if uptime() - busy > 1200 then waiting = mode note(mode .. ' again, kept for after this') else note(mode .. ' again at once, left out') end
    return true
  end
  if uptime() - last < 300 then return true end   -- one swipe never records and sends
  local app = sf.app()
  local package = app and app.package or ''
  local kind = package:find('^com%.whatsapp') and whatsapp or package:find('^com%.facebook%.') and messenger
    or HIDDEN[package] and function(m) return hidden(HIDDEN[package], m, package) end
    or M.telegram(package) and telegram
  if not kind then return false end
  busy = uptime()
  try = { at = busy }
  others = 0
  -- Buttons drawn by the app itself, as Telegram's Send and Cancel, stay in what Android remembers
  -- of the screen after they have gone. Forget it, so that this looks at the real screen.
  pcall(function() service():clearCache() end)
  note(mode .. ', microphones ' .. tostring(microphones()))
  -- Just after sending or cancelling, the app needs a moment until its button and the microphone
  -- are free again. A gesture made then waits for them, so that it is never lost.
  local soon = mode == 'record' and uptime() - stopped < 4000
  for _ = 1, 10 do
    if not soon or (microphones() or 0) == 0 then break end
    sf.sleep(150)
  end
  local ok, done = pcall(kind, mode)
  for _ = 1, 6 do
    if not soon or not ok or done ~= false then break end
    sf.sleep(200)
    pcall(function() service():clearCache() end)
    ok, done = pcall(kind, mode)
  end
  if mode == 'cancel' and ok and done ~= false then stopped = uptime() end
  busy = false
  note('done ' .. tostring(done) .. ', microphones ' .. tostring(microphones()))
  if not ok then note('error ' .. tostring(done)) if try then try.failed = true end end
  writeDown(package, mode, ok and done)
  if not ok then sf.log.warn('voice-message', tostring(done)) sf.playSound('end') return true end
  if done == false then waiting = nil return false end
  last = uptime()
  if waiting then
    local again = waiting
    waiting, last = nil, -1e9
    return M.run(again)
  end
  return true
end

return M
end)()

-- False leaves the gesture to SandFly.
local function run(slot)
  local app = sf.app()
  local map = app and MAPS[SAME[app.package] or '']
  local what = map and map[slot]
  if not what or sf.settings.get(SWITCH[app.package]) == false then return false end
  local mode = what:match('^RUN:voice%-message%.(.+)$')
  if mode then return voice.run(mode) end
  local id = what:match('^DO:(.+)$')
  if id then return runAction(id) end
  return sf.commands.run(what)
end
for _, slot in ipairs({ 'swipeRightThenLeft', 'swipeLeftThenRight', 'swipeRightAndHold', 'swipeLeftAndHold', 'swipeUpAndHold', 'swipeDownAndHold', 'swipeUpThenRightAndHold', 'swipeUpThenLeftAndHold', 'swipeDownThenLeftAndHold', 'swipeDownThenRightAndHold', 'swipeLeftThenUp', 'swipeLeftThenDown', 'swipeRightThenDown', 'swipeDownThenLeft', 'swipeRightThenUp', 'swipeDownThenRight', 'swipeUpThenLeft', 'swipeUpThenRight', 'twoFingerDoubleTap', 'threeFingerSwipeUp', 'threeFingerSwipeDown', 'threeFingerSwipeLeft', 'threeFingerSwipeRight', 'fourFingerSwipeUp', 'fourFingerSwipeDown', 'fourFingerSwipeLeft', 'twoFingerDoubleTapAndHold' }) do sf.onCommand(slot, function() return run(slot) end) end
sf.onCommand('options', function() window('Chat gestures') end)
replaces({ 'suyog-whatsapp', 'suyog-messenger', 'suyog-telegram', 'suyog-viber', 'suyog-instagram' })
