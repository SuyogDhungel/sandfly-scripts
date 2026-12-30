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
| [Call audio fix](suyog-call-audio.lua) | Keeps SandFly on the loudspeaker while a WhatsApp or Messenger call rings with the phone on vibrate. It answers nothing and changes no volume. |

The call audio fix asks for the Java permission, because SandFly has no other way for a script to play silence as an alarm sound.

## Add a script

Put one `.lua` or `.zip` file per script in this folder, not in a subfolder. Raise `version` in its manifest for each change, and keep its `id` and file name the same. The [scripting guide](https://github.com/aaron-gh/SandFly/blob/master/docs/scripting.md) describes the format.
