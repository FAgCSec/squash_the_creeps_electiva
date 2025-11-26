extends CharacterBody3D

signal hit
signal health_changed(new_health)
signal rage_mode_changed(is_active)

## How fast the player moves in meters per second.
@export var speed = 14
## Vertical impulse applied to the character upon jumping in meters per second.
@export var jump_impulse = 20
## Vertical impulse applied to the character upon bouncing over a mob in meters per second.
@export var bounce_impulse = 16
## The downward acceleration when in the air, in meters per second.
@export var fall_acceleration = 75
## Maximum health of the player
@export var max_health = 3

var current_health = max_health
var is_invulnerable = false
var invulnerability_timer = 0.0
var original_materials = {}
var is_rage_mode = false
var rage_timer = 0.0
var has_double_jump = false
var double_jump_timer = 0.0
var has_jumped = false


func _ready():
	current_health = max_health
	health_changed.emit(current_health)
	# Store original materials
	_store_original_materials($"Pivot/Character")


func _store_original_materials(node: Node):
	for child in node.get_children():
		if child is MeshInstance3D:
			original_materials[child] = child.get_surface_override_material(0)
		_store_original_materials(child)


func _set_character_color(color: Color):
	if not has_node("Pivot/Character"):
		return
	_apply_color_to_meshes($"Pivot/Character", color)


func _apply_color_to_meshes(node: Node, color: Color):
	for child in node.get_children():
		if child is MeshInstance3D:
			var material = StandardMaterial3D.new()
			material.albedo_color = color
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			child.set_surface_override_material(0, material)
		_apply_color_to_meshes(child, color)


func _reset_character_color():
	if not has_node("Pivot/Character"):
		return
	_reset_meshes_color($"Pivot/Character")


func _reset_meshes_color(node: Node):
	for child in node.get_children():
		if child is MeshInstance3D and child in original_materials:
			child.set_surface_override_material(0, original_materials[child])
		_reset_meshes_color(child)


func _physics_process(delta):
	# Handle rage mode timer
	if is_rage_mode:
		rage_timer -= delta
		if rage_timer <= 0:
			is_rage_mode = false
			is_invulnerable = false
			
			# Emit signal for UI effects
			rage_mode_changed.emit(false)
			
			_reset_character_color()
			
			# Deactivate rage mode particles and light
			var particles = get_node_or_null("RageModeParticles")
			if particles:
				particles.emitting = false
				particles.visible = false
			
			var light = get_node_or_null("RageModeLight")
			if light:
				light.visible = false
	
	# Handle invulnerability timer
	if is_invulnerable and not is_rage_mode:
		invulnerability_timer -= delta
		if invulnerability_timer <= 0:
			is_invulnerable = false
			# Reset visual effect if any
			_reset_character_color()
	
	# Handle double jump timer
	if has_double_jump:
		double_jump_timer -= delta
		if double_jump_timer <= 0:
			has_double_jump = false
			_reset_character_color()
			
			# Deactivate double jump particles and light
			var particles = get_node_or_null("DoubleJumpParticles")
			if particles:
				particles.emitting = false
				particles.visible = false
			
			var light = get_node_or_null("DoubleJumpLight")
			if light:
				light.visible = false
	
	var direction = Vector3.ZERO
	if Input.is_action_pressed(&"move_right"):
		direction.x += 1
	if Input.is_action_pressed(&"move_left"):
		direction.x -= 1
	if Input.is_action_pressed(&"move_back"):
		direction.z += 1
	if Input.is_action_pressed(&"move_forward"):
		direction.z -= 1

	if direction != Vector3.ZERO:
		# In the lines below, we turn the character when moving and make the animation play faster.
		direction = direction.normalized()
		# Setting the basis property will affect the rotation of the node.
		basis = Basis.looking_at(direction)
		$AnimationPlayer.speed_scale = 4
	else:
		$AnimationPlayer.speed_scale = 1

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	# Jumping and Double Jump
	if is_on_floor():
		has_jumped = false
	
	if Input.is_action_just_pressed(&"jump"):
		if is_on_floor():
			# Normal jump
			velocity.y += jump_impulse
			has_jumped = true
			# Play jump sound
			if has_node("/root/SoundManager"):
				get_node("/root/SoundManager").play_jump()
		elif has_double_jump and has_jumped and not is_on_floor():
			# Double jump (only if power-up is active)
			velocity.y = jump_impulse
			has_jumped = false  # Prevent triple jump
			# Play jump sound
			if has_node("/root/SoundManager"):
				get_node("/root/SoundManager").play_jump()

	# We apply gravity every frame so the character always collides with the ground when moving.
	# This is necessary for the is_on_floor() function to work as a body can always detect
	# the floor, walls, etc. when a collision happens the same frame.
	velocity.y -= fall_acceleration * delta
	move_and_slide()

	# Here, we check if we landed on top of a mob and if so, we kill it and bounce.
	# With move_and_slide(), Godot makes the body move sometimes multiple times in a row to
	# smooth out the character's motion. So we have to loop over all collisions that may have
	# happened.
	# If there are no "slides" this frame, the loop below won't run.
	for index in range(get_slide_collision_count()):
		var collision = get_slide_collision(index)
		if collision.get_collider().is_in_group(&"mob"):
			var mob = collision.get_collider()
			
			# In rage mode, kill any mob on contact
			if is_rage_mode:
				mob.squash()
				# Play squash sound
				if has_node("/root/SoundManager"):
					get_node("/root/SoundManager").play_squash()
				# Don't bounce, just keep going
				continue
			
			# Normal mode: only kill if jumping on top
			if Vector3.UP.dot(collision.get_normal()) > 0.1:
				mob.squash()
				velocity.y = bounce_impulse
				# Play squash sound
				if has_node("/root/SoundManager"):
					get_node("/root/SoundManager").play_squash()
				# Prevent this block from running more than once,
				# which would award the player more than 1 point for squashing a single mob.
				break

	# This makes the character follow a nice arc when jumping
	rotation.x = PI / 6 * velocity.y / jump_impulse


func take_damage():
	if is_invulnerable or is_rage_mode:
		return
	
	current_health -= 1
	health_changed.emit(current_health)
	
	# Play damage sound
	if has_node("/root/SoundManager"):
		get_node("/root/SoundManager").play_damage()
	
	# Camera shake effect
	var camera_pivot = get_node_or_null("/root/Main/CameraPivot")
	if camera_pivot and camera_pivot.has_method("shake"):
		camera_pivot.shake(0.05, 0.3)  # intensity, duration
	
	if current_health <= 0:
		die()
	else:
		# Brief invulnerability after taking damage
		is_invulnerable = true
		invulnerability_timer = 1.0
		# Visual feedback - flashing effect
		_set_character_color(Color(1, 0.5, 0.5, 1))


func die():
	hit.emit()
	queue_free()


func activate_invulnerability(duration: float):
	is_invulnerable = true
	invulnerability_timer = duration
	# Visual effect - golden/yellow tint
	_set_character_color(Color(1, 1, 0.5, 1))
	# Play power-up sound
	if has_node("/root/SoundManager"):
		get_node("/root/SoundManager").play_powerup()
	# Update UI if available
	var powerup_label = get_tree().get_first_node_in_group("powerup_label")
	if powerup_label and powerup_label.has_method("show_powerup"):
		powerup_label.show_powerup("Invulnerability", duration)


func activate_rage_mode(duration: float):
	is_rage_mode = true
	is_invulnerable = true
	rage_timer = duration
	
	# Emit signal for UI effects
	rage_mode_changed.emit(true)
	
	# Visual effect - intense red/orange tint for rage
	_set_character_color(Color(1, 0.2, 0, 1))
	
	# Activate rage mode particles and light
	var particles = get_node_or_null("RageModeParticles")
	if particles:
		particles.visible = true
		particles.emitting = true
	
	var light = get_node_or_null("RageModeLight")
	if light:
		light.visible = true
	
	# Play power-up sound
	if has_node("/root/SoundManager"):
		get_node("/root/SoundManager").play_powerup()
	# Update UI if available
	var powerup_label = get_tree().get_first_node_in_group("powerup_label")
	if powerup_label and powerup_label.has_method("show_powerup"):
		powerup_label.show_powerup("RAGE MODE!", duration)


func activate_double_jump(duration: float):
	has_double_jump = true
	double_jump_timer = duration
	# Visual effect - cyan/blue tint for double jump
	_set_character_color(Color(0, 1, 1, 1))
	
	# Activate double jump particles and light
	var particles = get_node_or_null("DoubleJumpParticles")
	if particles:
		particles.visible = true
		particles.emitting = true
	
	var light = get_node_or_null("DoubleJumpLight")
	if light:
		light.visible = true
	
	# Play power-up sound
	if has_node("/root/SoundManager"):
		get_node("/root/SoundManager").play_powerup()
	
	# Show timer in ScoreLabel
	var score_label = get_node_or_null("/root/Main/UserInterface/ScoreLabel")
	if score_label and score_label.has_method("show_double_jump_timer"):
		score_label.show_double_jump_timer(duration)
	
	# Update UI if available
	var powerup_label = get_tree().get_first_node_in_group("powerup_label")
	if powerup_label and powerup_label.has_method("show_powerup"):
		powerup_label.show_powerup("DOUBLE JUMP!", duration)


func _on_MobDetector_body_entered(body):
	# In rage mode, kill the mob instead of taking damage
	if is_rage_mode and body.is_in_group(&"mob"):
		body.squash()
		# Play squash sound
		if has_node("/root/SoundManager"):
			get_node("/root/SoundManager").play_squash()
		return
	
	# Normal behavior: take damage
	take_damage()
