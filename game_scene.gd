extends Node2D

var particle_scene = preload("res://fusion_particles.tscn")
var merge_audio = preload("res://merge_sound.wav")
var gezegen_sahnesi = preload("res://planet.tscn")

@onready var spawner_position = $SpawnerPosition 
@onready var game_over_line = $GameOverLine 
@onready var score_label = $UI/ScoreLabel 
@onready var timer = Timer.new() 
@onready var pause_menu = $UI/PauseMenu

var current_planet: RigidBody2D = null 
var next_planet_level = 1 
var is_game_over = false
var score = 0 
var game_over_timer_active = false 

# Planet.gd ile AYNI
var planet_radii = [40, 60, 85, 110, 140, 175, 215, 260]

# Puanlar
var planet_scores = [5, 10, 20, 35, 55, 80, 120]

var planet_colors = [
	Color(0.7, 0.7, 0.7), # 1. Merkür (Gri)
	Color(0.8, 0.2, 0.1), # 2. Mars (Kırmızı)
	Color(0.9, 0.7, 0.3), # 3. Venüs (Sarı/Turuncu)
	Color(0.2, 0.5, 0.9), # 4. Dünya (Mavi)
	Color(0.1, 0.3, 0.8), # 5. Neptün (Koyu Mavi)
	Color(0.8, 0.6, 0.4), # 6. Jüpiter (Kahverengi/Çizgili)
	Color(0.9, 0.8, 0.5), # 7. Satürn (Açık Sarı)
	Color(1.0, 0.8, 0.0)  # 8. Güneş (Altın Sarısı/Parlak)
]

func _ready():
	add_child(timer)
	timer.timeout.connect(_on_game_over_timeout)
	
	game_over_line.body_entered.connect(_on_game_over_line_body_entered)
	game_over_line.body_exited.connect(_on_game_over_line_body_exited)

	create_new_planet()
	update_score_display()

func create_new_planet():
	if is_game_over:
		return

	current_planet = gezegen_sahnesi.instantiate() as RigidBody2D
	add_child(current_planet)
	current_planet.global_position = spawner_position.global_position 

	current_planet.set_planet_level(next_planet_level)
	next_planet_level = randi_range(1, 3) 

	current_planet.planet_merged.connect(_on_planet_merged)

	current_planet.set_physics_process(false)
	current_planet.freeze = true 
	current_planet.linear_velocity = Vector2.ZERO
	current_planet.angular_velocity = 0.0

func _input(event):
	# Oyun bittiyse ve 'R' tuşuna basılırsa hemen yeniden başlat
	if is_game_over and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
		return

	if is_game_over:
		return

	if current_planet: 
		var game_over_collision_shape = game_over_line.get_node("CollisionShape2D")
		var game_over_line_width = 600.0 
		if game_over_collision_shape and game_over_collision_shape.shape is RectangleShape2D:
			game_over_line_width = (game_over_collision_shape.shape as RectangleShape2D).size.x

		var planet_radius = current_planet.get_radius()

		if event is InputEventMouseMotion:
			var mouse_x = clamp(event.position.x, 
								game_over_line.global_position.x - game_over_line_width / 2 + planet_radius, 
								game_over_line.global_position.x + game_over_line_width / 2 - planet_radius)
			current_planet.global_position = Vector2(mouse_x, spawner_position.global_position.y)

		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			current_planet.set_physics_process(true)
			current_planet.freeze = false 
			current_planet = null 
			
			await get_tree().create_timer(0.5).timeout
			create_new_planet()

func update_score_display():
	score_label.text = "Score: " + str(score)

func _on_game_over_line_body_entered(body):
	if body.is_in_group("planets"):
		if not game_over_timer_active:
			timer.start(1.5) 
			game_over_timer_active = true

func _on_game_over_line_body_exited(body):
	if body.is_in_group("planets"):
		timer.stop()
		game_over_timer_active = false

func _on_game_over_timeout():
	is_game_over = true
	
	# 1. Terminale yaz (Sadece sen görürsün)
	print("Oyun Bitti!")
	
	# 2. Ekrana yaz (Oyuncu görür)
	# Mevcut skor tabelasını kullanıyoruz, \n alt satıra geçmek demek.
	score_label.text = "KAYBETTİNİZ!\nTOPLAM PUAN: " + str(score)
	
	# Yazının ortalanması için (Opsiyonel, daha güzel görünür)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# 3. Bekle (Önemli!)
	# Eğer hemen sahne değiştirirsek oyuncu yazıyı okuyamaz.
	await get_tree().create_timer(3.0).timeout
	
	# 4. Menüye Dön
	get_tree().change_scene_to_file("res://main_menu.tscn")
# Ortak bitiş fonksiyonu (Hem kaybetme hem kazanma için)
func game_over(win = false):
	is_game_over = true
	if win:
		print("KAZANDINIZ!")
		score_label.text = "KAZANDIN! Puan: " + str(score) + "\n(Menü için bekle)"
	else:
		print("KAYBETTİNİZ!")
		score_label.text = "OYUN BİTTİ! Puan: " + str(score) + "\n(Menü için bekle)"
	
	# 3 Saniye sonucu gösterip menüye dön
	await get_tree().create_timer(3.0).timeout
	
	# --- HATA BURADAYDI: Dosya ismi düzeltildi ---
	# "MainMenu.tscn" yerine "main_menu.tscn" (küçük harf)
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_planet_merged(new_planet_level, merge_position):
	var particles = particle_scene.instantiate()
	add_child(particles)
	particles.global_position = merge_position
	
	# --- YENİ: Rengi Ayarla ---
	# new_planet_level - 1 yapıyoruz çünkü dizi 0'dan başlıyor
	var color_index = clamp(new_planet_level - 1, 0, planet_colors.size() - 1)
	particles.modulate = planet_colors[color_index]
	# --------------------------

	# 2. Ses Efektini Çal (Daha önce yaptığımız kısım)
	var sfx = AudioStreamPlayer2D.new()
	add_child(sfx)
	sfx.stream = merge_audio
	sfx.global_position = merge_position
	sfx.play()
	sfx.finished.connect(func(): sfx.queue_free())
	
	# --- Mevcut Skor ve Spawn Kodların ---
	if new_planet_level - 2 >= 0 and new_planet_level - 2 < planet_scores.size():
		score += planet_scores[new_planet_level - 2]
	update_score_display()
	
	if new_planet_level == 8:
		call_deferred("spawn_merged_planet_safe", 8, merge_position)
		game_over(true)
		return

	call_deferred("spawn_merged_planet_safe", new_planet_level, merge_position)

func spawn_merged_planet_safe(level, pos):
	var new_planet = gezegen_sahnesi.instantiate()
	new_planet.position = pos
	add_child(new_planet) 
	
	new_planet.set_planet_level(level)
	new_planet.planet_merged.connect(_on_planet_merged)
	
	new_planet.set_physics_process(true)
	new_planet.freeze = false


# Sağ üstteki pause butonuna basınca
func _on_pause_button_pressed():
	open_pause_menu()

# Menüdeki Devam Et butonuna basınca
func _on_resume_button_pressed():
	close_pause_menu()

# Menüdeki Yeniden Başlat butonuna basınca
func _on_restart_button_pressed():
	get_tree().paused = false # Önce pause'u kaldır yoksa yeni sahne de donuk başlar
	get_tree().reload_current_scene()

func open_pause_menu():
	get_tree().paused = true # Oyunu dondurur (Process mode'u 'Always' olanlar hariç)
	pause_menu.visible = true

func close_pause_menu():
	get_tree().paused = false # Oyunu devam ettirir
	pause_menu.visible = false
	
