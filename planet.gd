extends RigidBody2D

signal planet_merged(new_level, pos)

var level = 1
var radius = 40

# 8 SEVİYELİ GEZEGEN LİSTESİ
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

var adjustment_factors = [
	2.1, # Merkur
	2.1, # Mars
	2.1, # Venus
	2.0, # Dunya
	2.0, # Neptun
	2.05, # Jupiter.
	1.8, # Saturn
	1.9  # Sun
]
# OPTİMİZE EDİLMİŞ VE BÜYÜTÜLMÜŞ YARIÇAPLAR
# Eski: [30, 45, 60, 80, 105, 135, 170, 210]
# Yeni: Başlangıç 40, Sonuncusu 260 (Ekranı neredeyse kaplar!)
var radii = [
	40,  # Merkür
	60,  # Mars
	85,  # Venüs
	110, # Dünya
	140, # Neptün
	175, # Jüpiter
	200, # Satürn
	220  # Güneş (Devasa)
]

func _ready():
	contact_monitor = true
	max_contacts_reported = 6 # Daha fazla temas noktası algılasın
	
	# FİZİK OPTİMİZASYONU 1: CCD Modu
	# Hızlı düşen veya sıkışan topların duvardan geçmesini önler
	continuous_cd = CCD_MODE_CAST_RAY 
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	add_to_group("planets")
	
	# FİZİK OPTİMİZASYONU 2: Materyal Ayarları
	# Sürtünme (Friction) düşük olmalı ki toplar sıkışmasın, kaysın.
	if physics_material_override:
		physics_material_override.friction = 0.1 # Daha kaygan
		physics_material_override.bounce = 0.3   # Hafif zıplama
	else:
		var mat = PhysicsMaterial.new()
		mat.friction = 0.1
		mat.bounce = 0.3
		physics_material_override = mat

func set_planet_level(new_level):
	level = new_level
	var idx = clamp(level - 1, 0, textures.size() - 1)
	
	var target_radius = radii[idx]
	# Eğer zorluk HARD ise yarıçapı %25 küçült (0.75 ile çarp)
	if DifficultyManager.current_difficulty == DifficultyManager.Level.HARD:
		target_radius *= 0.75
	radius = target_radius
	
	# Şekli Daire Yap
	var shape_node = get_node_or_null("Gezegencarpisma")
	if shape_node == null:
		shape_node = get_node_or_null("CollisionShape2D")
	
	if shape_node:
		var circle = CircleShape2D.new()
		circle.radius = target_radius
		shape_node.shape = circle
	
	# Görseli Ayarla
	var sprite_node = get_node_or_null("Gezegen1")
	if sprite_node == null:
		sprite_node = get_node_or_null("Sprite2D")
		
	if sprite_node:
		var texture = textures[idx]
		sprite_node.texture = texture
		
		# Mevcut hedef çapımız
		var target_diameter = target_radius * 2.0
		var texture_width = texture.get_width()
		
		# HATA BURADAYDI: Görselin dokusunun etrafında boşluklar olduğu için 
		# çapı tam doldurmuyor. Bu çarpanı (adjustment_factor) artırarak 
		# görseli mavi dairenin sınırlarına tam oturtana kadar deneyebilirsin.
		var factor = adjustment_factors[idx]
		var scale_factor = (target_diameter / texture_width) * factor
		sprite_node.scale = Vector2(scale_factor, scale_factor)
		if level == 7: 
			sprite_node.offset = Vector2(7,-5) # Kayıklık varsa (x, y) değerlerini değiştir
		elif level == 8: 
			sprite_node.offset = Vector2(-2,-9)
		elif level == 4: 
			sprite_node.offset = Vector2(2,-1)	
		elif level == 5: 
			sprite_node.offset = Vector2(2,-1)
		else:
			sprite_node.offset = Vector2(0, 0)
	# Kütle Ayarı: Çok ağır objeler fizik motorunu yorar.
	# Kütleyi yarıçapa göre değil, kontrollü bir şekilde artırıyoruz.
	mass = 1.0 + (level * 0.8) 
	# linear_damp = 1.0 # Çok hızlı düşmelerini engellemek istersen açabilirsin

func _on_body_entered(body):
	if body.is_in_group("planets"):
		if body.level == level and level < 8:
			if self.get_instance_id() > body.get_instance_id():
				var merge_pos = (global_position + body.global_position) / 2
				emit_signal("planet_merged", level + 1, merge_pos)
				body.queue_free()
				queue_free()

func get_radius():
	return radius
