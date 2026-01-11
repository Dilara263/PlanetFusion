extends Control

# Sahneye eklediğiniz Label'ın adının 'HighScoreLabel' olduğunu varsayıyorum
@onready var high_score_label = $HighScoreLabel 

func _ready() -> void:
	# En yüksek skoru al ve yazdır
	var high_score = get_high_score()
	if high_score_label:
		high_score_label.text = "High Score: " + str(high_score)

# Yüksek skoru dosyadan okuyan yardımcı fonksiyon
func get_high_score() -> int:
	if FileAccess.file_exists("user://highscore.save"):
		var file = FileAccess.open("user://highscore.save", FileAccess.READ)
		return file.get_32()
	return 0

# Mevcut buton fonksiyonlarınız...
func _on_easy_button_pressed():
	DifficultyManager.current_difficulty = DifficultyManager.Level.EASY
	get_tree().change_scene_to_file("res://GameScene.tscn")

func _on_hard_button_pressed():
	DifficultyManager.current_difficulty = DifficultyManager.Level.HARD
	get_tree().change_scene_to_file("res://GameScene.tscn")

func _on_button_2_pressed():
	get_tree().quit()
	
