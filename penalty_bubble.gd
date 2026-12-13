extends Area2D

func _ready():
	# Create a looping tween for optional idle animation
	# Using global_position:x allows horizontal movement relative to world position
	var tween = create_tween().set_loops()
	
	# Start the automatic deletion timer
	auto_delete()

func auto_delete():
	# Wait for a fixed duration before removing the object
	await get_tree().create_timer(10.0).timeout
	if is_instance_valid(self):
		# Fade out effect before deletion
		var fade = create_tween()
		fade.tween_property(self, "modulate:a", 0.0, 0.5)
		fade.finished.connect(queue_free)

func _on_body_entered(body):
	# Check if the colliding body belongs to the planet group
	if body.is_in_group("planets"):
		# Only react to fast downward-moving planets
		# Stationary planets usually have near-zero vertical velocity
		if body.linear_velocity.y > 50:
			# Trigger a penalty effect in the parent scene if available
			if get_parent().has_method("spawn_hard_penalty"):
				get_parent().spawn_hard_penalty()

			# Remove this Area2D after collision
			queue_free()
