extends PanelContainer

var _game_active :bool = false

@onready var riddle: Label = $Content/Riddle

signal game_finished(won: bool, answer: String, guesses_used: int)

const WORD_LENGTH := 5
const MAX_ATTEMPTS := 5

enum Result { ABSENT, PRESENT, CORRECT }

# Replace these with your own answer pool in the Inspector.
var answer_words: PackedStringArray = PackedStringArray([
	"PRICE", "MONEY", "STOCK", "SALES", "COSTS",
	"BILLS", "GREED", "SNACK", "DEBTS", "RATES", "PIZZA"
])

# Empty: accept any five A-Z letters.
# Populated: only accept these words, the answer pool, or the answer.
@export var valid_guesses: PackedStringArray = PackedStringArray()

@onready var _board: GridContainer = $Content/Board
@onready var _input: LineEdit = $Content/Entry/GuessInput
@onready var _submit: Button = $Content/Entry/Submit

var _letters: Array[Label] = []
var _markers: Array[Label] = []
var _answer_pool: Array[String] = []
var _dictionary: Dictionary = {}
var _answer := ""
var _attempt := 0
var _finished := false


func _ready() -> void:
	_build_board()

	_input.text_changed.connect(_preview_guess)
	_input.text_submitted.connect(_on_text_submitted)
	_submit.pressed.connect(_submit_guess)
	visibility_changed.connect(_on_visibility_changed)

	#start_new_game()


func _build_board() -> void:
	for index in range(WORD_LENGTH * MAX_ATTEMPTS):
		var tile := PanelContainer.new()
		tile.name = "Tile%d" % index
		tile.custom_minimum_size = Vector2(48, 56)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_board.add_child(tile)

		var content := VBoxContainer.new()
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_child(content)

		var letter := Label.new()
		letter.text = "_"
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(letter)
		_letters.append(letter)

		var marker := Label.new()
		marker.text = " "
		marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(marker)
		_markers.append(marker)


func _rebuild_word_lists() -> void:
	_answer_pool.clear()
	_dictionary.clear()

	for raw_word in answer_words:
		var word := raw_word.strip_edges().to_upper()
		if _is_valid_word(word):
			if not _answer_pool.has(word):
				_answer_pool.append(word)
			_dictionary[word] = true

	for raw_word in valid_guesses:
		var word := raw_word.strip_edges().to_upper()
		if _is_valid_word(word):
			_dictionary[word] = true

	if _answer_pool.is_empty():
		_answer_pool.append("CRANE")
		_dictionary["CRANE"] = true


# Call after the scene has entered the tree.
# Pass a word to use a specific answer, or omit it for a random answer.
func start_new_game(answer_override: String = "") -> void:
	var requested := answer_override.strip_edges().to_upper()

	if not requested.is_empty() and not _is_valid_word(requested):
		push_warning("Wordle answers must contain exactly five A-Z letters.")
		return
		
	_game_active = true

	_rebuild_word_lists()

	if requested.is_empty():
		_answer = _answer_pool[randi_range(0, _answer_pool.size() - 1)]
	else:
		_answer = requested

	match _answer:
		"PRICE":
			riddle.text = "I sit on every product, but I’m not for sale.\nWhen I grow too high, shoppers turn pale."

		"MONEY":
			riddle.text = "I can be earned, borrowed, saved, or spent."

		"STOCK":
			riddle.text = "I wait in rows until shoppers appear.\nWhen I run low, people start to fear."

		"SALES":
			riddle.text = "Prices fall when I arrive, and shoppers gather fast.\nBuy before I disappear, because I never last."

		"COSTS":
			riddle.text = "I follow every choice, even when no price tag is shown."

		"BILLS":
			riddle.text = "I can live in your wallet or arrive at your door.\nEither way, you’ll probably wish I cost less than before."

		"GREED":
			riddle.text = "The more I receive, the more I demand.\nEnough is a word I don’t understand."

		"SNACK":
			riddle.text = "Too small for dinner, too tempting to ignore."

		"DEBTS":
			riddle.text = "I belong to you, yet you wish you didn’t have me."

		"RATES":
			riddle.text = "When I rise, borrowing becomes harder."

		"PIZZA":
			riddle.text = "I’m cut into pieces before anyone gets a bite.\nI wear cheese on top and disappear slice by slice."

		_:
			riddle.text = "No hint available."

	_attempt = 0
	_finished = false

	for index in range(_letters.size()):
		_letters[index].text = "_"
		_markers[index].text = " "

	_input.clear()
	_input.editable = true
	_submit.disabled = false
	call_deferred("_focus_input")


func _is_valid_word(word: String) -> bool:
	if word.length() != WORD_LENGTH:
		return false

	for index in range(WORD_LENGTH):
		var code := word.unicode_at(index)
		if code < 65 or code > 90:
			return false

	return true


func _preview_guess(text: String) -> void:
	if _finished:
		return

	var word := text.to_upper()
	var row_start := _attempt * WORD_LENGTH

	for index in range(WORD_LENGTH):
		_letters[row_start + index].text = (
			word[index] if index < word.length() else "_"
		)


func _on_text_submitted(_text: String) -> void:
	_submit_guess()


func _submit_guess() -> void:
	if _finished or not is_visible_in_tree():
		return

	var guess := _input.text.to_upper()

	if not _is_valid_word(guess):
		_focus_input()
		return

	if (
		not valid_guesses.is_empty()
		and guess != _answer
		and not _dictionary.has(guess)
	):

		_focus_input()
		return

	var results := _score_guess(guess)
	var row_start := _attempt * WORD_LENGTH

	for index in range(WORD_LENGTH):
		_letters[row_start + index].text = guess[index]
		match results[index]:
			Result.CORRECT:
				_markers[row_start + index].text = "="
			Result.PRESENT:
				_markers[row_start + index].text = "+"
			Result.ABSENT:
				_markers[row_start + index].text = "-"

	_attempt += 1

	var won := guess == _answer
	_finished = won or _attempt == MAX_ATTEMPTS
	_input.clear()

	if _finished:
		_input.editable = false
		_submit.disabled = true
		
		_game_active = false
		game_finished.emit(won, _answer, _attempt)
	else:
		_preview_guess("")
		_focus_input()
		resume_input()


func resume_input() -> void:
	if not _finished:
		call_deferred("_focus_input")


func _score_guess(guess: String) -> Array[int]:
	var results: Array[int] = []
	results.resize(WORD_LENGTH)
	results.fill(Result.ABSENT)

	var remaining: Dictionary = {}

	# Exact matches consume their answer letters first.
	for index in range(WORD_LENGTH):
		if guess[index] == _answer[index]:
			results[index] = Result.CORRECT
		else:
			var letter := _answer[index]
			remaining[letter] = int(remaining.get(letter, 0)) + 1

	# Only mark as present while unmatched copies remain.
	for index in range(WORD_LENGTH):
		if results[index] == Result.CORRECT:
			continue

		var letter := guess[index]
		var count := int(remaining.get(letter, 0))
		if count > 0:
			results[index] = Result.PRESENT
			remaining[letter] = count - 1

	return results


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		call_deferred("_focus_input")


func _focus_input() -> void:
	if is_visible_in_tree() and not _finished:
		_input.grab_focus()
