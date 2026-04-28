class_name Meido extends Node


enum State { startup, greet, question, describe, tell, queue, notify }
enum Language { EN, JP }

# TO-DO: a word, e.g. 'name' (key) corresponds to its phonetic equivalent (value)
var db: Dictionary = {
	"startup": [ "Hello %s, welcome to %s." ],
	"greetings": [
		"Hello %s, welcome to %s.",
		"Welcome back %s.",
	],
	"questions": [
		"What can I do for you, %s?",
		"How can I help you, %s?",
		"What do you want to do, %s?",
	],
	"describe": [
		"%s %s %s", # 'They/this' 'are/is' 'a' 'thing.' 
	],
	"queue": {
		"network": [ "Searching", "Browsing" ]
	},
	"notify": {
		"idle": ["Entering idle mode.", "Welcome back, %s."]
	},
	"nouns": {
		"name": ["user", "master", "human", "client", "operator", "visitor"],
		"place": { },
		"thing": { },
		"idea": { },
	},
	"pronouns": {
		"subject": [ "I", "you", "he", "she", "it", "we", "they" ],
		"object": [ "me", "you", "him", "her", "it", "us", "them" ],
		"possessive_adjective": [ "my", "your", "his", "her", "its", "our", "their" ],
		"possessive_pronoun": [ "mine", "yours", "his", "hers", "its", "ours", "theirs" ],
	},
	# Kinda complicated to pronounce, so we prioritize them here.
	"phonetics": {
		"name": {
			"meido": { "name": "Meido", "sound": "mai doh" },
		}
	},
	"language": ["en_US", "ja_JP"]
}

var volume: int = 100
var pitch: float = 2.0

var word_no: int = 0
var current_word: String = ""
var char_speed = 0.025 # Seconds per character
var ratio: float = 0.0

var noun_name_id: int = 0
var text_cursor: String = "▍"
var current_state: int = 0

var command_mode_on: bool = false

var time_since_last_input = 0.0
const IDLE_TIMEOUT = 30.0

@onready var terminal: RichTextLabel = %Terminal
@onready var text_cursor_timer: Timer = %TextCursorTimer
@onready var crt: CanvasLayer = %CRT


func _ready() -> void:
	randomize()
	noun_name_id = randi_range(0, db["nouns"]["name"].size() - 1)
	terminal.text = ""
	terminal.visible_ratio = 0.0

	if OS.is_debug_build():
		print(str(get_all_tts()) + "\n")

	set_voice(100, 2.0)
	speak(
		Language.EN,
		startup(noun_name_id, "name"),
		State.startup,
		["sound"]
	)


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

	manage_state(current_state)


func manage_state(_state: int = State.tell) -> void:
	match _state:
		State.startup:
			current_state = State.question
			terminal.text = ""
			terminal.visible_ratio = 0.0
			var question_id: int = randi_range(0, db["questions"].size() - 1)
			speak(
				Language.EN,
				question(noun_name_id, question_id),
				State.question,
				[question_id]
			)

		State.queue:
			current_state = State.tell
			terminal.text = ""
			terminal.visible_ratio = 0.0
			#speak(Language.EN, State.tell)


## Handles the TTS speak function.
## [param lang] The language (e.g. [param "en_US"], [param "ja_JP"], etc.)
## [param text] The text to print on [param Terminal]
## [param state] The [param State] e.g. [param State.startup], [param State.greet], [param State.question], etc.
## [param args] The extra arguments, each [param State] has its own extra arguments. Example: As the [param State.startup] uses the string 'Meido' it needs to use its phonetic value 'mai doh', so 
func speak(lang: int = Language.EN, text: String = "", state: int = State.startup, args: Array = []) -> void:
	var available_tts: Array = DisplayServer.tts_get_voices_for_language(db["language"][lang])

	if not available_tts.is_empty(): # Set callbacks for TTS events
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_STARTED, start_text)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_BOUNDARY, write_text)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, quit_text)

		terminal_print(text)

		match state:
			State.startup:
				DisplayServer.tts_speak(startup(noun_name_id, args[0]), available_tts[1], volume, pitch)
			State.greet:
				terminal_print(greet(noun_name_id, "name"))
				DisplayServer.tts_speak(greet(noun_name_id, "sound"), available_tts[1], volume, pitch)
			State.question:
				DisplayServer.tts_speak(question(noun_name_id, args[0]), available_tts[1], volume, pitch)
			State.queue:
				DisplayServer.tts_speak(queue(noun_name_id, args[0], args[1]), available_tts[1], volume, pitch)


## Returns a string for [param State.startup].
## [param _noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param output] Use either the phonetic [param name] or [param sound].
func startup(_noun_name_id: int = 0, output: String = "") -> String:
	var text: String = db["startup"][0] % [db["nouns"]["name"][_noun_name_id], db["phonetics"]["name"]["meido"][output]]
	return text


## Returns a string for [param State.greet].
## [param _noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param output] Use either the phonetic [param name] or [param sound].
func greet(_noun_name_id: int = 0, output: String = "") -> String:
	var text: String = db["greetings"][0] % [db["nouns"]["name"][_noun_name_id], db["phonetics"]["name"]["meido"][output]]
	return text


## Returns a string for [param State.question].
## [param _noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param _question_id] The id of a question in questions (e.g. [param "What can I do for you, %s?"])
func question(_noun_name_id: int = 0, _question_id: int = 0) -> String:
	var text: String = db["questions"][_question_id] % db["nouns"]["name"][_noun_name_id]
	return text


## Returns a string for [param State.queue] when [param command_mode_on] is [param true].
## [param _noun_name_id] The id of a name in nouns (e.g. [param "user"), [param "master"], etc.).
## [param _command_id] The id of a command in queue (e.g. [param "network"])
func queue(_noun_name_id: int = 0, _command_id: String = "", _queue_id: int = 0) -> String:
	var text: String = db["queue"][_command_id][_queue_id]
	return text


## Prints to the [param Terminal]
func terminal_print(text: String = "") -> void:
	terminal.text += text


func _on_TextCursorTimer_timeout() -> void:
	terminal.text = terminal.text.rstrip(text_cursor)
	await get_tree().create_timer(0.5).timeout
	text_cursor_timer.start()
	terminal.text += text_cursor


func _on_CommandLine_text_changed(new_text: String) -> void:
	if new_text.contains(":") and new_text.begins_with(":"):
		command_mode_on = true
	else:
		command_mode_on = false
	print("Command mode: " + str(command_mode_on))


func _on_CommandLine_text_submitted(new_text: String = "") -> void:
	think_about(new_text)


func think_about(user_input: String = "") -> void:
	# Make a method that will check what kind of user_input
	# was entered, e.g. 'description' 'request' 'question', etc.
	# Then the method will return its value and use it as basis
	# for the next behavior

	# commands start with ':'
	# available commands:
	# search {URL} | turn off/on crt | etc
	if command_mode_on == true:
		if user_input.contains("turn on"):
			if user_input.contains("CRT") or user_input.contains("crt"):
				crt.show()
				
		elif user_input.contains("turn off"):
			if user_input.contains("CRT") or user_input.contains("crt"):
				crt.hide()
				#speak(Language.EN, State.queue)

		if user_input.contains("search"):
			var url_string: String
			var search_id: int = randi_range(0, db["queue"]["network"].size() - 1)

			# No need to type protocols, e.g. 'https://' or 'http://'
			if user_input.contains(".com") or user_input.contains(".io") or user_input.contains(".org"):
				if user_input.contains("http://") or user_input.contains("https://"):
					url_string = user_input.split(":search ")[1]

			# For url with protocols included
			if is_url_valid(url_string):
				if OS.is_debug_build():
					print("VALID URL\n")
				if OS.shell_open(url_string) == OK:
					terminal.text = ""
					terminal.visible_ratio = 0.0
					speak(
						Language.EN,
						queue(noun_name_id, "network", search_id),
						State.queue,
						["network", search_id]
					)
					if OS.is_debug_build():
						print("SUCCESS\n")
				else:
					if OS.is_debug_build():
						print("ERROR OPENING LINK\n")
			else:
				url_string = user_input.split(":search ")[1]
				url_string = "https://%s" % url_string
				if OS.shell_open(url_string) == OK:
					terminal.text = ""
					terminal.visible_ratio = 0.0
					speak(
						Language.EN,
						queue(noun_name_id, "network", search_id),
						State.queue,
						["network", search_id]
					)
					if OS.is_debug_build():
						print("SUCCESS\n")

	# if not in command mode, wait for any question, request, description, etc.
	else:
		pass


func is_url_valid(url_string: String) -> bool:
	var regex = RegEx.new()
	# Pattern for basic web URLs
	var pattern = "^(https?:\\/\\/)?([\\da-z\\.-]+)\\.([a-z\\.]{2,6})([\\/\\w \\.-]*)*\\/?$"

	var error = regex.compile(pattern)
	if error != OK:
		print("Regex compilation failed")
		return false

	var result = regex.search(url_string)
	return result != null


func _notification(_what: int) -> void:
	pass
