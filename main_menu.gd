extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_2_pressed(): # Senin fonksiyon ismin farklı olabilir, dikkat et
	# Bu satır, oyunu kapatır.
	get_tree().quit()


func _on_easy_button_pressed():
	# Kolay modu seç ve oyunu başlat
	DifficultyManager.current_difficulty = DifficultyManager.Level.EASY
	get_tree().change_scene_to_file("res://GameScene.tscn")

func _on_hard_button_pressed():
	# Zor modu seç ve oyunu başlat
	DifficultyManager.current_difficulty = DifficultyManager.Level.HARD
	get_tree().change_scene_to_file("res://GameScene.tscn")
