extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed():
	# Bu satır, "GameScene.tscn" adlı sahneye geçiş yapmamızı sağlar
	get_tree().change_scene_to_file("res://GameScene.tscn")

func _on_button_2_pressed(): # Senin fonksiyon ismin farklı olabilir, dikkat et
	# Bu satır, oyunu kapatır.
	get_tree().quit()
