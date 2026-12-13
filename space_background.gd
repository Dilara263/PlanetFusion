extends TextureRect

var rotation_speed = 0.02 

func _process(delta):
	pivot_offset = size / 2
	rotation += rotation_speed * delta
