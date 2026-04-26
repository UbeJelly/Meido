extends Node


# TO-DO: a word, e.g. 'name' (key) corresponds to its phonetic equivalent (value)
var db: Dictionary = {
	"greetings": [
		"Hello %s, welcome to %s.\n",
	],
	"questions": [
		"What can I do for you, %s?\n",
	],
	"nouns": {
		"name": ["user", "master", "human", "client", "operator", "visitor"],
		"place": { },
		"thing": { },
		"idea": { },
	},
	"pronouns": {
		"subject": { },
		"possesive_adjectives": { },
		"possesive_pronouns": { },
		"reflexive_pronouns": { },
		"object_pronouns": { }
	},
	"phonetics": {
		"name": {
			"meido": { "name": "Meido", "sound": "mai doh" },
		}
	},
}

@onready var terminal: RichTextLabel = %Terminal


func _ready() -> void:
	randomize()
	if OS.is_debug_build():
		print(get_tts())
	speak("en_US")


func get_tts() -> Dictionary:
	return DisplayServer.tts_get_voices()[0]


## Handles the TTS speak function.
## [param lang] The language (e.g. [param "en_US"], [param "ja_JP"], etc.)
func speak(lang: String = "") -> void:
	var available_tts: Array = DisplayServer.tts_get_voices_for_language(lang)

	if not available_tts.is_empty():
		var noun_name_id: int = randi_range(0, db["nouns"]["name"].size() - 1)
		var volume: int = 100
		var pitch: float = 2.0

		terminal_print(greet(noun_name_id, "name"))
		DisplayServer.tts_speak(greet(noun_name_id, "sound"), available_tts[1], volume, pitch)

		terminal_print(question(noun_name_id))
		DisplayServer.tts_speak(question(noun_name_id), available_tts[1], volume, pitch)


## Returns a greeting string.
## [param noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param output] Use either the phonetic [param name] or [param sound].
func greet(noun_name_id: int = 0, output: String = "") -> String:
	var text: String = db["greetings"][0] % [db["nouns"]["name"][noun_name_id], db["phonetics"]["name"]["meido"][output]]
	return text


func question(noun_name_id: int = 0) -> String:
	return db["questions"][0] % db["nouns"]["name"][noun_name_id]


func terminal_print(text: String = "") -> void:
	terminal.text += text
