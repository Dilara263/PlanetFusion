extends RigidBody2D

# Signal emitted when two planets merge
signal planet_merged(new_level, pos)

# Planet state variables
var level = 1
var radius = 40

# Texture list for each planet level
var textures = [
	preload("res://merkur.png"),  # Level 1
	preload("res://mars.png"),    # Level 2
	preload("res://venus.png"),   # Level 3
	preload("res://world.png"),   # Level 4
	preload("res://neptun.png"),  # Level 5
	preload("res://jupiter.png"), # Level 6
	preload("res://saturn.png"),  # Level 7
	preload("res://sun.png")      # Level 8 (final)
]

# Scale correction factors for each texture
var adjustment_factors = [
	2.1,
	2.1,
	2.1,
	2.0,
	2.0,
	2.05,
	1.8,
	1.9
]

# Collision radii per planet level
var radii = [
	40,
	60,
	85,
	110,
	140,
	175,
	200,
	220
]

func _ready():
	# Enable collision monitoring
	contact_monitor = true
	max_contacts_reported = 6

	# Enable continuous collision detection for fast-moving bodies
	continuous_cd = CCD_MODE_CAST_RAY

	# Ensure collision signal is connected
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	# Add planet to the global planet group
	add_to_group("planets")

	# Configure physics material for smoother movement
	if physics_material_override:
		physics_material_override.friction = 0.1
		physics_material_override.bounce = 0.3
	else:
		var mat = PhysicsMaterial.new()
		mat.friction = 0.1
		mat.bounce = 0.3
		physics_material_override = mat

func set_planet_level(new_level):
	# Set planet level and clamp index
	level = new_level
	var idx = clamp(level - 1, 0, textures.size() - 1)

	# Set collision radius
	var target_radius = radii[idx]
	target_radius *= 0.75
	radius = target_radius

	# Configure collision shape
	var shape_node = get_node_or_null("Gezegencarpisma")
	if shape_node == null:
		shape_node = get_node_or_null("CollisionShape2D")

	if shape_node:
		var circle = CircleShape2D.new()
		circle.radius = target_radius
		shape_node.shape = circle

	# Configure visual sprite
	var sprite_node = get_node_or_null("Gezegen1")
	if sprite_node == null:
		sprite_node = get_node_or_null("Sprite2D")

	if sprite_node:
		var texture = textures[idx]
		sprite_node.texture = texture

		# Calculate sprite scale to match collision size
		var target_diameter = target_radius * 2.0
		var texture_width = texture.get_width()
		var factor = adjustment_factors[idx]
		var scale_factor = (target_diameter / texture_width) * factor
		sprite_node.scale = Vector2(scale_factor, scale_factor)

		# Apply manual sprite offsets for visual alignment
		if level == 7:
			sprite_node.offset = Vector2(7, -5)
		elif level == 8:
			sprite_node.offset = Vector2(-2, -9)
		elif level == 4:
			sprite_node.offset = Vector2(2, -1)
		elif level == 5:
			sprite_node.offset = Vector2(2, -1)
		else:
			sprite_node.offset = Vector2(0, 0)

	# Adjust mass based on planet level
	mass = 1.0 + (level * 0.8)

func _on_body_entered(body):
	# Merge logic for planets of the same level
	if body.is_in_group("planets"):
		if body.level == level and level < 8:
			if self.get_instance_id() > body.get_instance_id():
				var merge_pos = (global_position + body.global_position) / 2
				emit_signal("planet_merged", level + 1, merge_pos)
				body.queue_free()
				queue_free()

func get_radius():
	# Return current collision radius
	return radius
