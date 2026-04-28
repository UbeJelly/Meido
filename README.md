# Meido

> A 'Pseudo-e-Automaton' (PEA) companion with basic TTS commands.

A proof of concept barebones TTS bot made with Godot 4.

# Usage
- A bot assistant that isn't LLM, i.e. just like in good old days.
- Can process URLs, basic questions, file management, calendar, date and time, and more.

# Commands
All commands start with `:`
- `turn <bool> <what>` - accepts `on` or `off` as first arg, and toggles 2nd arg
    - Example: `:turn on crt` - makes CRT filter visible
- `search <url>` - searches url with or without the protocol `https://` or `http://`
    - Example: `:search github.com` - opens the browser and searches the url

# Process
1. Define `nouns`, `pronouns`, `greetings`, `questions`, etc. in `db` `Dictionary`.
2. Scan for available TTS in system.
3. Use TTS based on chosen language (e.g. `en_US`, `ja_JP`, etc.).
4. Write string in `RichTextLabel` `Terminal`, while let TTS read the formatted string, e.g. `{greetings} %s` % `{nouns}\n` - `Welcome, user.`
    - If possible, write the `phonetic name` in `Terminal`, while TTS speak the `phonetic sound` in background.
5. `DisplayServer.tts_speak()` calls `write_text()` which animates the printed text on `Terminal`.
    - This is possible thanks to `DisplayServer.tts_set_utterance_callback()` which sets callbacks, e.g., `TTS_UTTERANCE_BOUNDARY`

# TO-DO
- [x] Print text in `Terminal`
    - Apply *typewriter* effect
- [x] Add tween animation per word
    - Tween duration is determined by word length
- [x] Set callbacks for TTS events `TTS_UTTERANCE_STARTED` `TTS_UTTERANCE_ENDED` `TTS_UTTERANCE_CANCELED` `TTS_UTTERANCE_BOUNDARY`
    - This allows custom functions to be called depending on TTS' state
- [ ] Add companion/mascot sprite
- [ ] Improve definitions

# Motivation
- Create a *navi* that is inspired from Mega Man Battle Network and Mega Man Star Force, VTubers, VRoid, Angelic Layer, Medarot, and more!
    - The virtual navi, specifically its animated sprite, can navigate across the screen, be idle, and perform other actions.
    - Preferably speaks when is 'on top' of the screen and is either idle or entered focus.
        - `_notification()` `Timer.timeout()` etc. to handle idle and focus events
- A *'toy terminal'* to perform or test basic commands on.

# Credits
- Uses Noto Sans Mono font: https://fonts.google.com/noto/specimen/Noto+Sans+Mono
- CRT shader by [banwarfarms](https://godotshaders.com/author/banwarfarms/): https://godotshaders.com/shader/test-crt-vcr/

# License
- This project and its contents are under [MIT license](LICENSE.md) unless stated otherwise.
- Noto Sans Mono font is under [Open Font License](Resources/Fonts/Noto_Sans_Mono/OFL.txt)
- CRT shader by banwarfarms is under [CC0 license](https://creativecommons.org/publicdomain/zero/1.0/)