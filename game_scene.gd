extends Node2D

var particle_scene = preload("res://fusion_particles.tscn")
var merge_audio = preload("res://merge_sound.wav")
var planet_scene = preload("res://planet.tscn")
var meteor_scene = preload("res://meteor.tscn")
var bubble_scene = preload("res://penalty_bubble.tscn")

@onready var spawner_position = $SpawnerPosition 
@onready var game_over_line = $GameOverLine 
@onready var score_label = $UI/GlobalUI/ScoreLabel 
@onready var timer = Timer.new() 
@onready var pause_menu = $UI/GlobalUI/PauseMenu
@onready var next_planet_preview = $UI/GlobalUI/NextPlanetContainer/NextPlanetSprite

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
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		$SpaceBackground.texture = load("res://SpaceBackground4.png")
	else:
		$SpaceBackground.texture = load("res://SpaceBackground3.png")

	add_child(timer)
	timer.timeout.connect(_on_game_over_timeout)
	
	game_over_line.body_entered.connect(_on_game_over_line_body_entered)
	game_over_line.body_exited.connect(_on_game_over_line_body_exited)

	create_new_planet()
	update_score_display()
	update_next_planet_preview()
	
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		# Her 105 saniyede bir meteor çıkaran bir Timer oluştur
		var meteor_timer = Timer.new()
		add_child(meteor_timer)
		meteor_timer.wait_time = 105.0 
		meteor_timer.timeout.connect(spawn_meteor)
		meteor_timer.start()
		
		spawn_meteor()
		
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
	# Her 20 saniyede bir ceza baloncuğu çıksın
		var bubble_timer = Timer.new()
		add_child(bubble_timer)
		bubble_timer.wait_time = 20.0
		bubble_timer.timeout.connect(spawn_random_bubble)
		bubble_timer.start()

func create_new_planet():
	if is_game_over:
		return

	current_planet = planet_scene.instantiate() as RigidBody2D
	add_child(current_planet)
	current_planet.global_position = spawner_position.global_position 

	current_planet.set_planet_level(next_planet_level)
	next_planet_level = randi_range(1, 3)
	update_next_planet_preview()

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
			current_planet.add_to_group("planets")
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
	get_tree().paused = true # Oyunu dondur
	
	# ScoreLabel'ı merkeze al ve İngilizce yap
	score_label.text = "GAME OVER!\nFINAL SCORE: " + str(score)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_KEEP_SIZE)
	# Biraz daha aşağıda durması için (üstten 200 piksel boşluk)
	score_label.position.y = 300 
	
	# PauseMenu'yü göster ama içindeki "Resume" butonunu gizle (Çünkü oyun bitti)
	pause_menu.visible = true
	var resume_btn = pause_menu.find_child("ResumeButton")
	if resume_btn:
		resume_btn.visible = false
# Ortak bitiş fonksiyonu (Hem kaybetme hem kazanma için)
func game_over(win = false):
	is_game_over = true
	if win:
		print("YOU WIN!")
		score_label.text = "YOU WIN!\nFinal Score: " + str(score)
	else:
		print("GAME OVER!")
		score_label.text = "GAME OVER!\nFinal Score: " + str(score)
	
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
	var new_planet = planet_scene.instantiate()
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
	
func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
	
func update_next_planet_preview():
	# Gezegen görsellerini planet.gd'deki gibi tanımlıyoruz
	var textures = [
		preload("res://merkur.png"),  # Level 1
		preload("res://mars.png"),    # Level 2
		preload("res://venus.png"),   # Level 3
		preload("res://world.png"),   # Level 4
		preload("res://neptun.png"),  # Level 5
		preload("res://jupiter.png"), # Level 6
		preload("res://saturn.png"),  # Level 7
		preload("res://sun.png")      # Level 8 (FİNAL)
	]
	# next_planet_level 1-3 arası olduğu için index ayarlıyoruz (level - 1)
	var texture_index = clamp(next_planet_level - 1, 0, textures.size() - 1)
	next_planet_preview.texture = textures[texture_index]
	
	# Önizlemenin çok büyük olmaması için boyutunu sabitliyoruz
	next_planet_preview.scale = Vector2(0.2, 0.2)
	
func spawn_meteor():
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		var meteor = meteor_scene.instantiate()
		add_child(meteor)
		
		# Meteorun çıkacağı rastgele konumu belirle (Kutunun genişliği ve boyuna göre)
		# X: 100-500 arası, Y: 300-600 arası (Çizginin altında kalması için)
		var random_x = randf_range(100, 500)
		var random_y = randf_range(300, 600)
		meteor.global_position = Vector2(random_x, random_y)
		
		# Meteorun kendi ekseninde rastgele bir açıyla durmasını sağla
		meteor.rotation = randf_range(0, TAU)
		
		# Meteor 10 saniye sonra ekrandan silinsin ki oyun alanı tamamen tıkanmasın
		await get_tree().create_timer(10.0).timeout
		if is_instance_valid(meteor):
			meteor.queue_free()
			
func spawn_hard_penalty():
	# Baloncuk patladığında aniden 3 meteor çıksın
	for i in range(1):
		spawn_meteor()	
	
func spawn_random_bubble():
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		var b = bubble_scene.instantiate()
		add_child(b)
		# Bitiş çizgisine yakın, üst bölgede rastgele bir yer (Y: 100-200 arası güvenlidir)
		var random_x = randf_range(100, 500)
		var random_y = randf_range(200, 300) 
		b.global_position = Vector2(random_x, random_y)
