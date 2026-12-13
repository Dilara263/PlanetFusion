extends Control

# Reference to the label that displays the high score
@onready var high_score_label = $HighScoreLabel

func _ready() -> void:
	# Load and display the saved high score when the scene starts
	var high_score = get_high_score()
	if high_score_label:
		high_score_label.text = "High Score: " + str(high_score)

# Helper function to read the high score from the save file
func get_high_score() -> int:
	if FileAccess.file_exists("user://highscore.save"):
		var file = FileAccess.open("user://highscore.save", FileAccess.READ)
		return file.get_32()
	return 0

# Button callback for starting the game on easy difficulty
func _on_easy_button_pressed():
	DifficultyManager.current_difficulty = DifficultyManager.Level.EASY
	get_tree().change_scene_to_file("res://GameScene.tscn")

# Button callback for starting the game on hard difficulty
func _on_hard_button_pressed():
	DifficultyManager.current_difficulty = DifficultyManager.Level.HARD
	get_tree().change_scene_to_file("res://GameScene.tscn")

# Button callback for exiting the game
func _on_button_2_pressed():
	get_tree().quit()
