# SandFly scripts by Suyog Dhungel

Scripts for the [SandFly](https://github.com/aaron-gh/SandFly) screen reader on Android.

## Add this source to SandFly

1. In SandFly settings, open **Scripts**, then **Script sources**, then **Add source**.
2. Enter `github.com/SuyogDhungel/sandfly-scripts`.
3. Open the source, choose a script and install it.

With **Update scripts automatically** on, SandFly checks for new versions once a day.

## Scripts

| Script | What it does |
| --- | --- |
| [Fancy text reader](suyog-fancy-text.lua) | Reads fancy letters, such as 𝐇𝐞𝐥𝐥𝐨 or ⓗⓔⓛⓛⓞ, as plain letters. Nepali, Hindi and emoji stay as they are. |
| [Fast volume speech](suyog-volume.lua) | Speaks the media, SandFly and ring volume at every step, at once. |
| [Call media volume](suyog-call-volume.lua) | During a call, keep one or two fingers on the screen and press a volume key to change the media volume. |
| [Call audio fix](suyog-call-audio.lua) | Keeps SandFly on the loudspeaker while a WhatsApp or Messenger call rings with the phone on vibrate. It answers nothing and changes no volume. |
| [Gemini text reader](suyog-gemini-text.lua) | Reads the text in a picture or on the screen with Google Gemini and your own free key. Good with Nepali, Hindi, English and mixed text. |
| [WhatsApp gestures](suyog-whatsapp.lua) | Swipes for voice messages and calls in WhatsApp and WhatsApp Business. |
| [Messenger gestures](suyog-messenger.lua) | Swipes for voice messages, calls, microphone and speaker in Messenger. |
| [Telegram gestures](suyog-telegram.lua) | Swipes for voice messages, reply, forward, edit and more in Telegram, Telegraph, Nekogram, OctoGram and other apps made from Telegram. |

The scripts work as soon as they are installed. Only the Gemini text reader needs a key, which it asks for the first time.

**Fast volume speech** turns off SandFly's own volume speech, which waits for the last press. Before you remove or turn off the script, run its command **Give volume speech back to SandFly**. Otherwise, set **Volume keys** > **Volume change feedback** back to **Speech** yourself.

**Call media volume** holds SandFly's own volume one step below its loudest during a call, so that every press can be noticed, and puts it back after the call. Holding two fingers still for 5 seconds starts turning SandFly off, so lift them between presses, or use one finger.

To save battery, the call scripts do nothing until Android tells them that a call starts, and no script runs while the screen is off. Fast volume speech asks Android for the volume about 6 times a second, and more often for 5 seconds after a change.

These scripts ask for the Java permission, except the fancy text reader and the three chat scripts. SandFly has no other way for a script to see that a call is going on, to change its own volume setting, to play silence as an alarm sound or to take a picture of the screen.

## Gemini text reader

**First use**

1. Get a free key at [aistudio.google.com/apikey](https://aistudio.google.com/apikey) and copy it.
2. Tap three times with two fingers. The script asks for the key.
3. Paste the key and choose OK. It isn't asked for again.

**Reading**

- With focus on a picture, or another large item, it reads only the text in it.
- Elsewhere, it lists the text on the screen, without the status bar. Double-tap a line to tap it on the screen. **Read all as one text** and **Copy all** are at the end of the list.
- **Read text with Gemini** is also in the SandFly menu.
- Without a key or internet, SandFly recognizes the text on the phone.

**Change the gesture**

1. In SandFly settings, open **Scripts**, then **Gemini text reader**.
2. Under **Commands**, choose **Read text with Gemini**.
3. Choose **Choose gesture** to pick one from a list, or **Perform gesture or keys** to make the gesture yourself.
4. To stop using the old gesture, choose it in the same place, then choose **Remove**.

**Change the key**: open SandFly's **Commands**, then **Scripts**, and give **Change Gemini key** a gesture or a place in the SandFly menu. Then run it.

**Privacy**: the picture, or the screen when no picture has focus, is sent to Google each time you use it. Don't use it on private things. The key stays on your phone, in SandFly's own Gemini key setting, so SandFly's Gemini features can use it too. If SandFly already has a Gemini key, the script uses that one.

## Chat gestures

The gestures work only inside their apps. All use one finger unless it says otherwise. The apps must be in English, as the scripts find the buttons by name.

**In all three**

- **Swipe left then right**: record a voice message. The same swipe sends it.
- **Swipe right then left**: cancel the recording in WhatsApp and Telegram; send in Messenger.

**WhatsApp**: with a call ringing, left then right answers and right then left declines. During a call, they turn the speaker on or off and end the call.

**Messenger**

- Right and hold: answer. Left and hold: decline or end the call.
- Up and hold, or down and hold: microphone on or off.
- Up then right and hold, or up then left and hold: speaker on or off.
- Down then left and hold: voice call. Down then right and hold: video call.

**Telegram** and apps made from it

- Up then right: reply. Up then left: forward. Down then right: edit.
- Right then up: copy or share. Left then up: save. Left then down: delete; you confirm it.
- Down then left: play or download. Right then down: actions.

**Telegraph** has its own set

- Two-finger double tap: video call. Double tap and hold with two fingers: voice call, or mute during a call.
- Three fingers: up reads more, down copies, left deletes the chat and right clears the history; you confirm both.
- Four fingers: up pins or unpins, down copies the message, left changes the play speed.

To change a gesture, open the script in SandFly settings under **Scripts**, then choose the command under **Commands**.

## Add a script

Put one `.lua` or `.zip` file per script in this folder, not in a subfolder. Raise `version` in its manifest for each change, and keep its `id` and file name the same. The [scripting guide](https://github.com/aaron-gh/SandFly/blob/master/docs/scripting.md) describes the format.
