extends Area2D

func _ready():
	# Oluşturulduğu andaki global X pozisyonunu bir değişkene hapsediyoruz
	#var start_x = global_position.x
	
	# Sallanma Animasyonu
	# "global_position:x" kullanarak ekranın neresinde olursa olsun 
	# kendi merkezinden sağa sola gitmesini sağlıyoruz.
	var tween = create_tween().set_loops()
	#tween.tween_property(self, "global_position:x", start_x + 20, 2.0).set_trans(Tween.TRANS_SINE)
	#tween.tween_property(self, "global_position:x", start_x - 20, 2.0).set_trans(Tween.TRANS_SINE)

	# Otomatik Silinme Fonksiyonu
	auto_delete()

func auto_delete():
	# 10 saniye sonra silinme
	await get_tree().create_timer(10.0).timeout
	if is_instance_valid(self):
		var fade = create_tween()
		fade.tween_property(self, "modulate:a", 0.0, 0.5)
		fade.finished.connect(queue_free)

func _on_body_entered(body):
	# Gezegen mi kontrol et
	if body.is_in_group("planets"):
		# Sadece yukarıdan hızlıca düşen (fırlatılan) gezegenleri algıla
		# Duran gezegenlerin linear_velocity.y değeri 0'a yakındır
		if body.linear_velocity.y > 50:
			if get_parent().has_method("spawn_hard_penalty"):
				get_parent().spawn_hard_penalty()
			
			# Baloncuğu yok et
			queue_free()
