# Meido

> A 'Pseudo-e-Automaton' (PEA) companion with basic TTS commands.

A proof of concept barebones TTS bot made with Godot 4.

## Process
1. Define `nouns`, `pronouns`, `greetings`, `questions`, etc. in `db` `Dictionary`.
2. Scan for available TTS in system.
3. Use TTS based on chosen language (e.g. `en_US`, `ja_JP`, etc.).
4. Write string in `RichTextLabel` `Terminal`, while let TTS read the formatted string, e.g. `{greetings} %s` % `{nouns}\n` - `Welcome, user.`
    - If possible, write the `phonetic name` in `Terminal`, while TTS speak the `phonetic sound` in background.


## TO-DO
- Add companion/mascot sprite
- Improve definitions