extends Node2D

var particle_scene = preload("res://fusion_particles.tscn")
var merge_audio = preload("res://merge_sound.wav")
var planet_scene = preload("res://planet.tscn")
var meteor_scene = preload("res://meteor.tscn")
var bubble_scene = preload("res://penalty_bubble.tscn")
var line_tween: Tween

@onready var spawner_position = $SpawnerPosition 
@onready var game_over_line = $GameOverLine 
@onready var score_label = $UI/GlobalUI/ScoreLabel 
@onready var combo_label = $UI/GlobalUI/comboLabel # COMBO ETİKETİ
@onready var timer = Timer.new() 
@onready var pause_menu = $UI/GlobalUI/PauseMenu
@onready var next_planet_preview = $UI/GlobalUI/NextPlanetContainer/NextPlanetSprite

var current_planet: RigidBody2D = null 
var next_planet_level = 1 
var is_game_over = false
var score = 0 
var combo_multiplier = 1 # COMBO ÇARPANI
var game_over_timer_active = false 

# Gezegen Yarıçapları
var planet_radii = [40, 60, 85, 110, 140, 175, 215, 260]

# Temel Puanlar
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
	
	# Combo yazısını başlangıçta gizle
	if combo_label:
		combo_label.modulate.a = 0
	
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		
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
	
	# --- NEW WEIGHTED SPAWN LOGIC ---
	var spawn_roll = randf() # Generates a number between 0.0 and 1.0
	
	if spawn_roll < 0.45:
		next_planet_level = 1 # Mercury (45% chance)
	elif spawn_roll < 0.90:
		next_planet_level = 2 # Mars (45% chance)
	else:
		next_planet_level = 3 # Venus (Only 10% chance)
	# --------------------------------
	
	update_next_planet_preview()

	current_planet.planet_merged.connect(_on_planet_merged)
	current_planet.set_physics_process(false)
	current_planet.freeze = true 
	current_planet.linear_velocity = Vector2.ZERO
	current_planet.angular_velocity = 0.0

func _input(event):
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
			# Yeni atış yapıldığında kombo sıfırlanır
			combo_multiplier = 1 
			
			current_planet.set_physics_process(true)
			current_planet.freeze = false
			current_planet.add_to_group("planets")
			current_planet = null 
			
			await get_tree().create_timer(0.5).timeout
			create_new_planet()

func update_score_display():
	score_label.text = "Score: " + str(score)

# Combo yapıldığında ekranda yazı çıkaran fonksiyon
func show_combo_feedback():
	if combo_label and combo_multiplier > 2:
		combo_label.text = "COMBO X" + str(combo_multiplier - 1)
		combo_label.modulate.a = 1.0
		combo_label.scale = Vector2(1.2, 1.2)
		
		var tween = create_tween()
		tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.2)
		tween.parallel().tween_property(combo_label, "modulate:a", 0.0, 0.5).set_delay(0.3)

func _on_planet_merged(new_planet_level, merge_position):
	var particles = particle_scene.instantiate()
	add_child(particles)
	particles.global_position = merge_position
	
	var color_index = clamp(new_planet_level - 1, 0, planet_colors.size() - 1)
	particles.modulate = planet_colors[color_index]

	var sfx = AudioStreamPlayer2D.new()
	add_child(sfx)
	sfx.stream = merge_audio
	sfx.global_position = merge_position
	sfx.play()
	sfx.finished.connect(func(): sfx.queue_free())
	
	# --- COMBO PUAN HESAPLAMA ---
	if new_planet_level - 2 >= 0 and new_planet_level - 2 < planet_scores.size():
		var base_score = planet_scores[new_planet_level - 2]
		score += base_score * combo_multiplier # Çarpanla çarp
		combo_multiplier += 1 # Çarpanı artır
		show_combo_feedback() # Görsel efekti göster
		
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

func _on_game_over_line_body_entered(body):
	if body.is_in_group("planets"):
		# ÖNEMLİ: Eğer gezegen hızlıca düşüyorsa (hızı 50'den büyükse) tetikleme
		if body.linear_velocity.y > 50:
			return

		if not game_over_timer_active:
			timer.start(1.5) 
			game_over_timer_active = true
			start_flashing_line() # Yanıp sönmeyi başlat

func _on_game_over_line_body_exited(body):
	if body.is_in_group("planets"):
		# Çizginin içinde hala başka gezegen var mı kontrol et
		var bodies = game_over_line.get_overlapping_bodies()
		var still_has_planet = false
		
		for b in bodies:
			# İçeride duran (yavaş) bir gezegen var mı?
			if b.is_in_group("planets") and b.linear_velocity.y < 50:
				still_has_planet = true
				break
		
		# Eğer hiç tehlikeli gezegen kalmadıysa durdur
		if not still_has_planet:
			timer.stop()
			game_over_timer_active = false
			stop_flashing_line() # Yanıp sönmeyi durdur

func _on_game_over_timeout():
	game_over(false) # Kaybetme durumuyla ana fonksiyonu çağırır

func game_over(win = false):
	is_game_over = true
	get_tree().paused = true # Stop the game to allow menu interaction
	
	# Save the high score
	save_high_score(score)
	var high_score = get_high_score()
	
	# Configure Score Label UI (Centering and Position)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_KEEP_SIZE)
	score_label.position.y = 300 
	
	# Update text in English
	if win:
		score_label.text = "YOU WIN!\nScore: " + str(score) + "\nHigh Score: " + str(high_score)
	else:
		score_label.text = "GAME OVER!\nScore: " + str(score) + "\nHigh Score: " + str(high_score)
	
	# Show the Pause/Game Over menu
	pause_menu.visible = true
	
	# Hide the Resume button since the game has ended
	var resume_btn = pause_menu.find_child("ResumeButton")
	if resume_btn:
		resume_btn.visible = false

func _on_pause_button_pressed():
	open_pause_menu()

func _on_resume_button_pressed():
	close_pause_menu()

func _on_restart_button_pressed():
	get_tree().paused = false 
	get_tree().reload_current_scene()

func open_pause_menu():
	get_tree().paused = true 
	pause_menu.visible = true

func close_pause_menu():
	get_tree().paused = false 
	pause_menu.visible = false
	
func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
	
func update_next_planet_preview():
	var textures = [
		preload("res://merkur.png"), preload("res://mars.png"),
		preload("res://venus.png"), preload("res://world.png"),
		preload("res://neptun.png"), preload("res://jupiter.png"),
		preload("res://saturn.png"), preload("res://sun.png")
	]
	var texture_index = clamp(next_planet_level - 1, 0, textures.size() - 1)
	next_planet_preview.texture = textures[texture_index]
	next_planet_preview.scale = Vector2(0.2, 0.2)
	
func spawn_meteor():
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		var meteor = meteor_scene.instantiate()
		add_child(meteor)
		var random_x = randf_range(100, 500)
		var random_y = randf_range(200, 300)
		meteor.global_position = Vector2(random_x, random_y)
		meteor.rotation = randf_range(0, TAU)
		await get_tree().create_timer(10.0).timeout
		if is_instance_valid(meteor):
			meteor.queue_free()
			
func spawn_hard_penalty():
	for i in range(1):
		spawn_meteor()
	
func spawn_random_bubble():
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		var b = bubble_scene.instantiate()
		add_child(b)
		var random_x = randf_range(100, 500)
		var random_y = randf_range(200, 300) 
		b.global_position = Vector2(random_x, random_y)
		
func start_flashing_line():
	# Eğer zaten yanıp sönüyorsa tekrar başlatma
	if line_tween and line_tween.is_running():
		return
		
	line_tween = create_tween().set_loops() # Sonsuz döngü
	# Çizgiyi 0.3 saniyede parlak yap, sonra 0.3 saniyede geri söndür
	line_tween.tween_property($GameOverLine/Line2D, "modulate:a", 1.0, 0.3)
	line_tween.tween_property($GameOverLine/Line2D, "modulate:a", 0.1, 0.3)

func stop_flashing_line():
	if line_tween:
		line_tween.kill() # Animasyonu durdur
	# Çizgiyi tekrar eski sönük haline getir
	$GameOverLine/Line2D.modulate.a = 0.1
	
func save_high_score(new_score: int):
	var high_score = get_high_score()
	if new_score > high_score:
		var file = FileAccess.open("user://highscore.save", FileAccess.WRITE)
		file.store_32(new_score)

func get_high_score() -> int:
	if FileAccess.file_exists("user://highscore.save"):
		var file = FileAccess.open("user://highscore.save", FileAccess.READ)
		return file.get_32()
	return 0
