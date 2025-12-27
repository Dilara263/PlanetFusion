extends TextureRect

# Çok yavaş bir dönme hızı
var rotation_speed = 0.02 

func _process(delta):
	# Görselin merkezinden dönmesi için pivot noktasını ayarla (Manuel de yapabilirsin)
	pivot_offset = size / 2
	rotation += rotation_speed * delta
