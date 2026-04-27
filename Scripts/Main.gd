extends Node


enum State { startup, greet, question, describe }
enum Language { EN, JP }

# TO-DO: a word, e.g. 'name' (key) corresponds to its phonetic equivalent (value)
var db: Dictionary = {
	"startup": [ "Hello %s, welcome to %s.\n" ],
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
	"language": ["en_US", "ja_JP"]
}

var volume: int = 100
var pitch: float = 2.0

var ratio: float = 0.0

var word_no: int = 0
var current_word: String = ""
var char_speed = 0.025 # Seconds per character

@onready var terminal: RichTextLabel = %Terminal


func _ready() -> void:
	randomize()

	if OS.is_debug_build():
		print(str(get_all_tts()) + "\n")

	set_voice(100, 2.0)
	speak(Language.EN, State.startup)


func get_all_tts() -> Array:
	return DisplayServer.tts_get_voices()


func set_voice(_volume: int = 100, _pitch: float = 2.0) -> void:
	volume = _volume
	pitch = _pitch


func start_text(_utter_id: int = DisplayServer.TTS_UTTERANCE_STARTED) -> void:
	if OS.is_debug_build():
		print("STARTED SPEAKING \n")


## Writes text on [param Terminal] like a typewriter.
func write_text(char_id: int = 0, utter_id: int = DisplayServer.TTS_UTTERANCE_BOUNDARY) -> void:
	var words: PackedStringArray = terminal.text.split(" ")
	if word_no <= words.size() - 1:
		current_word = words[word_no]
		word_no += 1

	var text_length: int = terminal.get_total_character_count()
	var word_length: int = current_word.length()
	var text_ratio: float = inverse_lerp(0.0, text_length, char_id + word_length)

	ratio = text_ratio

	# To animate the current word being written
	var tween: Tween = create_tween()
	var duration = word_length * char_speed
	tween.tween_property(terminal, "visible_ratio", ratio, duration)
	#terminal.visible_ratio = ratio

	if OS.is_debug_build():
		print("utter_id: " + str(utter_id))
		print("char_id: " + str(char_id))
		print("text_length: " + str(text_length))
		print("word_length: " +str(word_length))
		print("ratio: " + str(ratio) + "\n")


func quit_text(_utter_id: int = DisplayServer.TTS_UTTERANCE_ENDED) -> void:
	word_no = 0
	current_word = ""
	if OS.is_debug_build():
		print("ENDED SPEAKING \n")


## Handles the TTS speak function.
## [param lang] The language (e.g. [param "en_US"], [param "ja_JP"], etc.)
func speak(lang: int = Language.EN, type: int = State.startup) -> void:
	var available_tts: Array = DisplayServer.tts_get_voices_for_language(db["language"][lang])

	if not available_tts.is_empty():
		# Set callbacks for TTS events
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_STARTED, start_text)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_BOUNDARY, write_text)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, quit_text)

		var noun_name_id: int = randi_range(0, db["nouns"]["name"].size() - 1)

		match type:
			State.startup:
				terminal_print(startup(noun_name_id, "name"))
				DisplayServer.tts_speak(startup(noun_name_id, "sound"), available_tts[1], volume, pitch)

			State.greet:
				terminal_print(greet(noun_name_id, "name"))
				DisplayServer.tts_speak(greet(noun_name_id, "sound"), available_tts[1], volume, pitch)

			State.question:
				terminal_print(question(noun_name_id))
				DisplayServer.tts_speak(question(noun_name_id), available_tts[1], volume, pitch)


## Returns a string for [param State.startup]/n.
## [param noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param output] Use either the phonetic [param name] or [param sound].
func startup(noun_name_id: int = 0, output: String = "") -> String:
	var text: String = db["startup"][0] % [db["nouns"]["name"][noun_name_id], db["phonetics"]["name"]["meido"][output]]
	return text


## Returns a string for [param State.greet].
## [param noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param output] Use either the phonetic [param name] or [param sound].
func greet(noun_name_id: int = 0, output: String = "") -> String:
	var text: String = db["greetings"][0] % [db["nouns"]["name"][noun_name_id], db["phonetics"]["name"]["meido"][output]]
	return text


func question(noun_name_id: int = 0) -> String:
	return db["questions"][0] % db["nouns"]["name"][noun_name_id]


func terminal_print(text: String = "") -> void:
	terminal.text += text
