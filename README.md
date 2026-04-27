# Meido

> A 'Pseudo-e-Automaton' (PEA) companion with basic TTS commands.

A proof of concept barebones TTS bot made with Godot 4.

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
Create a *navi* that is inspired from Mega Man Battle Network and Mega Man Star Force, VTubers, VRoid, Angelic Layer, Medarot, and more!