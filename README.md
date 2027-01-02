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
| [Nepali Reader](suyog-nepali-reader.zip) | Reads Preeti, Kantipur, Sagarmatha, Himali, PCS Nepali, Kruti Dev and other old fonts as proper Nepali, and repairs jumbled Nepali. Works while a PDF is open, in any app, and leaves everything else alone. The [Nepali Reader](https://github.com/SuyogDhungel/nepaliReader) add-on of NVDA, for SandFly. Works offline. |
| [Translator](suyog-translator.zip) | Swipe left then up, and every item you focus is read in your language, as the automatic translation of Jieshuo does. Over 110 languages, Nepali too. Uses Microsoft Translator, Google Cloud Translation or Google Gemini, with your own key. |
| [Button names](suyog-button-names.zip) | Gives names to buttons that apps left without one. |
| [Shortcut swipes](suyog-shortcut-swipes.lua) | Swipe up or down to end or answer calls, press Cancel or OK, Previous or Next, or buttons you name yourself, as the shortcut gestures of Jieshuo do. |
| [Text tools](suyog-text-tools.lua) | Reads fancy letters, such as 𝐇𝐞𝐥𝐥𝐨 or ⓗⓔⓛⓛⓞ, as plain letters, and reads the text in a picture or on the screen with Google Gemini and your own free key. Good with Nepali, Hindi, English and mixed text. |
| [Call](suyog-call.lua) | Everything for calls and volume: every volume step spoken at once, music volume during a call, loud speech while a call rings, and mute with two fingers. |
| [Chat gestures](suyog-chat-gestures.lua) | Swipes for voice messages, calls, reply, forward and more in WhatsApp, Messenger, Telegram and apps like it, Viber and Instagram. |
| [Braille keyboard helper](suyog-braille-helper.lua) | For Advanced Braille Keyboard: what you type reaches every text box. When a box, such as in Chrome, didn't get it, the script puts it in and says Typed. Also for dialogs of SandFly and its scripts, and for fields that refuse it, such as the amount in banking apps. |

Each script has **one entry in the SandFly menu**, with its name. It opens a window with a switch for each part. When you turn a switch on or off, SandFly says what it does. **What each option does** shows all of it as text. The same switches are on the script's page in SandFly settings, under **Settings**.

The scripts work as soon as they are installed. Gemini, for Text tools, the Translator and Button names, needs a free key, which is asked for once.

**From older versions**: Call took the place of Fast volume speech, Call media volume and Call audio fix. Text tools took the place of Fancy text reader and Gemini text reader. Chat gestures took the place of the five scripts for single apps. The new script turns the old ones off, and you can remove them.

These scripts ask for the Java permission, except the Nepali Reader. SandFly has no other way for a script to see that a call is going on, to change its own volume setting, to play silence as an alarm sound, to take a picture of the screen, to see that an app is recording or to reach the fields that don't take text.

## Call

| Switch | What it does |
| --- | --- |
| **Say every volume step** | Each press of a volume key is spoken at once: music, ring, SandFly, and during a call the call volume. |
| **Music volume with a finger on the screen** | During a call, keep a finger on the screen and press a volume key to change the music volume. Without a finger, the keys change the call volume. |
| **Loud speech while a call rings** | When a WhatsApp or Messenger call rings with the phone on vibrate, SandFly stays on the loudspeaker. It answers nothing and changes no volume. |
| **Two-finger double tap to mute** | Off until you turn it on. During a call, double-tap with two fingers to mute your microphone, and again to unmute it. At other times the gesture does what it always does. |

Mute presses the microphone button of the call screen. When another app is open, it mutes the microphone through Android instead, and turns it on again when the call ends. Some phones allow that only with Shizuku. SandFly says Muted or Unmuted only when the script could check it; otherwise it says that the button was pressed.

Before you remove the script, turn off **Say every volume step**, so that SandFly speaks the volume itself again. Otherwise, set **Volume keys** > **Volume change feedback** back to **Speech** yourself.

During a call, SandFly's own volume stays one step below its loudest, so that every press can be noticed, and goes back after the call. Holding two fingers still for 5 seconds starts turning SandFly off, so lift them between presses, or use one finger.

To save battery, the ringing part does nothing until Android tells that a call comes, and no script runs while the screen is off. The volume is asked for about 6 times a second, and more often for 5 seconds after a change.

## Nepali Reader

Nepali mode is on once the script is installed. It works only while a PDF is open, in whatever app: a PDF viewer, Drive, Gmail, WhatsApp, a browser. Outside PDFs, nothing is changed. Open the SandFly menu and choose **Nepali Reader**:

- **Nepali mode**: on or off. Off, everything is read as without the script.
- **Copy the item you were on, as Unicode Nepali**
- **Convert copied text to Unicode Nepali**: copy Preeti text in any app, then choose this. The result is copied and read.
- **Old Nepali fonts** (automatic, always, off) and **Usual old font**
- **Repair jumbled Unicode Nepali**: doubled, lost or misplaced signs are put right, in PDFs.
- **Compare damaged text with the printed page**: some PDFs hold wrong letters, such as लमलि where मिति is printed. The phone recognizes the text on the screen, offline, and the script learns the right words from it for the whole document. Needs Android 11 or later.
- **Copy a problem report**: the last 10 texts it changed, to send when something is read wrong. Read it before you send it.

**Nepali mode on or off** and the two copy commands are also in **Commands** > **Scripts**, where you can give them a gesture.

Unlike the NVDA add-on, it repairs the text the PDF app gives and does not open the PDF file, so very damaged PDFs are less exact than on a computer. Tables and headings of PDFs are not added. Scanned PDFs have no text to read; use **Text tools** for them. It is new and not yet tried on many phones.

License: GPL 2.0, as the add-on. The Nepali dictionary has its own license, in the zip.

## Translator

1. Swipe left then up. The first time, it tells you what is sent, and asks for your Gemini key unless SandFly has one, such as from the Gemini text reader. A free key, without a bank card, is at [aistudio.google.com/apikey](https://aistudio.google.com/apikey).
2. Move through the screen. Each item is read in your language.
3. Swipe left then up again to turn it off.

It translates from any language into English until you choose others: open the SandFly menu, **Translator**, then **Translate from** or **Translate to**. Each opens a list with a search field. Or run **Choose the language to translate from** and **Choose the language to translate into** in **Commands** > **Scripts**. **Translate the item you were on**, also there, translates one item without turning it on.

- All texts of a screen are sent together, so most items are ready before you reach them. An item that isn't ready within 3.5 seconds is read as it is.
- It uses the fastest service that has a key, and the next one when that one doesn't answer. The same window has **Translation service and key** and **Test the speed**.
- Keys stay on your phone, where SandFly keeps its own.
- For more speed, add a key of another service with **Choose the translation service**:
  - **Microsoft Translator**: make a Translator resource with the free F0 tier at [portal.azure.com](https://portal.azure.com/#create/Microsoft.CognitiveServicesTextTranslation), then open **Keys and Endpoint**. Free up to 2 million characters a month. An Azure account usually needs a bank card.
  - **Google Cloud Translation**: needs a Google Cloud project with billing. Free up to 500,000 characters a month; the script stops at 450,000 of its own, so that it costs nothing.
- With English as the target, text that is English already is read at once and isn't sent. The list of English words is made from [wordfreq](https://github.com/rspeer/wordfreq) (CC BY-SA 4.0).
- The free limit of Gemini is set by Google and can run out on a day with much use. The script then says so.
- Nothing is sent from banking and wallet apps, password fields, or a field you type in, and numbers of four and more digits stay on the phone. Messages in other apps are sent while it is on. With a free Gemini key, Google may use what is sent to improve its products.
- In **Settings** > **Translation service** you can choose the service of SandFly's own **Translation** settings instead, such as DeepL or on-device translation.

## Button names

It works by itself in every app. A button without a name gets one from, in this order:

1. The name you gave it: move to the button, then SandFly menu, **Button names**, **Name the button you were on**.
2. The shared list, [button-names.json](button-names.json), which the script gets once a day.
3. A bundle of 1,500 names, [button-bundle.txt](button-bundle.txt), made from the names apps use inside, such as "Voice note" for `voice_note_btn`. For names that are not in it, rules turn the app's own name into words.
4. The same icon seen before in any app.
5. Google Gemini, which gets only the small pictures of the unnamed buttons, their place on the screen and the name of the app. It asks you once, after you install the script, and works silently from then on. It uses your own free Gemini key, at most 80 requests a day, and never for banking and wallet apps.

Names can be wrong. Be careful with buttons that send, pay or delete.

**Share names**: choose **Copy my button names** in the same window and send them in an [issue](https://github.com/SuyogDhungel/sandfly-scripts/issues). Only names made of plain English words, by the app's own id, are copied, and none from banks. They then go to everyone.

## Shortcut swipes

**First use**

1. Install the script, then go to the home screen. It shows how to use it once.
2. Choose **Yes** when it asks about the reading control **Default**. The swipes work while Default is selected. In a call, they work with every reading control.

**What the swipes do**

| Where | Swipe up | Swipe down |
| --- | --- | --- |
| Call | End or decline | Answer, or change the speaker |
| Text field | Cursor back | Cursor forward |
| Slider | More | Less |
| List | Item above | Item below |
| Dialog | Cancel | OK |
| Screen with a button of your list | Previous, Rewind and more | Next, Fast forward and more |
| Home screen | Page before | Page after |
| Web page | Heading before | Heading after |
| Anywhere else | Item above | Item below |

**Your own buttons**

1. Go to the button you want, or remember its name.
2. Open the SandFly menu and choose **Shortcut swipes**, then **Shortcut buttons**.
3. Choose **Add a button name to swipe up** or **swipe down**, or add the button you were on.

Your own names come first, also in lists and calls. Capital or small letters make no difference, and only buttons are pressed. The first name in the list that is on the screen is pressed. A star stands for more text, as in `Skip*`. Double-tap a name to remove it. If you add nothing, the default names are used. They include Back and Navigate up for swipe up, so outside a list it can leave a screen; remove them if you do not want that.

The switch at the top of that window turns the swipes on or off. Except in a call, the swipes and your own buttons work only while the reading control is **Default**.

**More in that window**

- **Practice**: a swipe only says what it would press.
- **Names for this app only**: the lists then hold names that count in the app you came from, before all others.
- A name can also be an action that the app puts on an item, such as Reply.
- **When no button is found**: choose what the swipe does then, such as scroll, next track or back.

These four follow ideas of Smart Gestures by Adhikari Suman. The mute gesture of Call follows an idea of his Call Microphone.

In banks and wallets that the script knows, it never presses OK, Accept, Continue and the like. **Shortcut swipes**, **How to use shortcut swipes** in the SandFly menu shows the help again.

## Text tools

**Read fancy letters as plain letters** works by itself. The rest is about reading pictures.

**First use**

1. Get a free key at [aistudio.google.com/apikey](https://aistudio.google.com/apikey) and copy it.
2. Tap three times with two fingers. The script asks for the key.
3. Paste the key and choose OK. It isn't asked for again.

**Reading**

- With focus on a picture, or another large item, it reads only the text in it.
- Elsewhere, it lists the text on the screen, without the status bar. Double-tap a line to tap it on the screen. **Read all as one text** and **Copy all** are at the end of the list.
- **Read the picture or screen with Gemini** is also in the SandFly menu, **Text tools**.
- Without a key or internet, SandFly recognizes the text on the phone.

**Change the gesture**

1. In SandFly settings, open **Scripts**, then **Text tools**.
2. Under **Commands**, choose **Read text with Gemini**.
3. Choose **Choose gesture** to pick one from a list, or **Perform gesture or keys** to make the gesture yourself.
4. To stop using the old gesture, choose it in the same place, then choose **Remove**.

**Change the key**: SandFly menu, **Text tools**, **Change Gemini key**.

**Privacy**: the picture, or the screen when no picture has focus, is sent to Google each time you use it. Don't use it on private things. The key stays on your phone, in SandFly's own Gemini key setting, so SandFly's Gemini features can use it too. If SandFly already has a Gemini key, the script uses that one.

## Chat gestures

Turn off the apps you don't want in the SandFly menu, **Chat gestures**. The phone vibrates once when a voice message is really being recorded; that has a switch too.

The gestures work only inside their apps. All use one finger unless it says otherwise. The apps must be in English, as the scripts find the buttons by name.

**In all of them**

- **Swipe left then right**: record a voice message. The same swipe sends it.
- **Swipe right then left**: cancel the recording; in Messenger, send.

The scripts ask Android whether the microphone is in use, so they know when a recording has started, and try again when it hasn't. They never listen themselves.

**Viber** and **Instagram** hide their button from screen readers. The scripts work out its place from the message box, so open a chat first. In Instagram, the script takes a picture of the screen, on the phone only, to find the microphone, and keeps its place once it worked. They are new; please report a chat screen where the place is wrong.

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
- In the message box: up then right pastes, left then up clears the text, left then down opens granular editing.

**Telegraph** has its own set

- Two-finger double tap: video call. Double tap and hold with two fingers: voice call, or mute during a call.
- Three fingers: up reads more, down copies, left deletes the chat and right clears the history; you confirm both.
- Four fingers: up pins or unpins, down copies the message, left changes the play speed.

To change a gesture, open the script in SandFly settings under **Scripts**, then choose the command under **Commands**.

## Braille keyboard helper

For [Advanced Braille Keyboard](https://play.google.com/store/apps/details?id=abk.keyboard) and other Braille keyboards that cover the screen.

- **Dialogs of SandFly**: small dialogs with a text box, such as a question of a script, lie on top of the keyboard. While you type, the script moves the dialog out of the way, and brings it back when you close the keyboard. This works by itself.
- **Type into this field**: for fields that don't take the text. Focus the field, then choose **Braille keyboard helper** in the SandFly menu and **Type into this field**, or **Type into this field** in **Actions**, or give the command a gesture. Type in the box and close the keyboard. The text goes into the field, and SandFly says what the field has. On a number pad without a text field, the script presses the numbers.
- Always check an amount before you pay. The script never presses a button that sends or pays, and keeps nothing you type. SandFly can't check a password, so it only says that it was typed.
- A field you used it for opens the box by itself next time. A switch in the box turns that off.

## Add a script

Put one `.lua` or `.zip` file per script in this folder, not in a subfolder. Raise `version` in its manifest for each change, and keep its `id` and file name the same. The [scripting guide](https://github.com/aaron-gh/SandFly/blob/master/docs/scripting.md) describes the format.

## When something does not work

1. Do the gesture that fails, two or three times.
2. In SandFly settings, open **Scripts**, then the script, then **Log**, and choose **Copy log**.
3. Paste it where you report the problem.

For voice messages, the log has the app, its version, each step and, after a failure, the buttons beside the message box. It has no messages and no names of people.
