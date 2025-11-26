extends CharacterBody3D

# Emitted when the player jumped on the mob.
signal squashed

## Minimum speed of the mob in meters per second.
@export var min_speed = 10
## Maximum speed of the mob in meters per second.
@export var max_speed = 18

# Special mob variables
var is_special_mob = false
var pattern_time = 0.0
var pattern_duration = 0.0
var current_pattern = 0
var lifetime = 0.0
var max_lifetime = 15.0


func _physics_process(delta):
	if is_special_mob:
		lifetime += delta
		
		# Desaparecer después del tiempo máximo
		if lifetime >= max_lifetime:
			print(">>> Special mob despawning after ", max_lifetime, " seconds")
			queue_free()
			return
		
		pattern_time += delta
		
		# Cambiar de patrón cada 2 segundos
		if pattern_time >= pattern_duration:
			pattern_time = 0.0
			pattern_duration = randf_range(1.5, 3.0)
			current_pattern = randi() % 6
			_apply_random_pattern()
		
		# Mantener al mob dentro de los límites del área de juego
		_clamp_to_play_area()
	
	move_and_slide()


func _clamp_to_play_area():
	# Límites del área basados en las posiciones de los cilindros
	var min_x = -12.0
	var max_x = 13.0
	var min_z = -14.0
	var max_z = 15.0
	
	# Si se sale de los límites, rebotar/girar
	if position.x < min_x:
		position.x = min_x
		rotate_y(deg_to_rad(90))  # Girar a la derecha
		velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 12
	elif position.x > max_x:
		position.x = max_x
		rotate_y(deg_to_rad(-90))  # Girar a la izquierda
		velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 12
	
	if position.z < min_z:
		position.z = min_z
		rotate_y(deg_to_rad(180))  # Dar la vuelta
		velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 12
	elif position.z > max_z:
		position.z = max_z
		rotate_y(deg_to_rad(180))  # Dar la vuelta
		velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 12


func initialize(start_position, player_position):
	# Ignore the player's height, so that the mob's orientation is not slightly
	# shifted if the mob spawns while the player is jumping.
	var target = Vector3(player_position.x, start_position.y, player_position.z)
	look_at_from_position(start_position, target, Vector3.UP)

	# Rotate this mob randomly within range of -45 and +45 degrees,
	# so that it doesn't move directly towards the player.
	rotate_y(randf_range(-PI / 4, PI / 4))

	var random_speed = randf_range(min_speed, max_speed)
	# We calculate a forward velocity first, which represents the speed.
	velocity = Vector3.FORWARD * random_speed
	# We then rotate the vector based on the mob's Y rotation to move in the direction it's looking.
	velocity = velocity.rotated(Vector3.UP, rotation.y)

	$AnimationPlayer.speed_scale = random_speed / min_speed


func initialize_as_special(start_position):
	print(">>> initialize_as_special called at: ", start_position)
	is_special_mob = true
	position = start_position
	position.y = 1.0
	
	print(">>> Applying special material...")
	# Color dorado brillante - buscar recursivamente el MeshInstance3D
	_apply_special_material($Pivot)
	
	print(">>> Applying random pattern...")
	# Iniciar con un patrón aleatorio
	_apply_random_pattern()
	
	if has_node("AnimationPlayer"):
		$AnimationPlayer.speed_scale = 1.5
	
	print(">>> Special mob initialized successfully!")


func _apply_special_material(node: Node):
	# Aplicar material dorado brillante a todos los MeshInstance3D encontrados
	if node is MeshInstance3D:
		print(">>> Found MeshInstance3D: ", node.name)
		var material = StandardMaterial3D.new()
		material.albedo_color = Color(1, 0.8, 0, 1)  # Dorado
		material.emission_enabled = true
		material.emission = Color(1, 0.9, 0.2, 1)  # Amarillo brillante
		material.emission_energy = 3.0
		material.metallic = 0.8
		material.roughness = 0.2
		node.set_surface_override_material(0, material)
		print(">>> Material applied!")
	
	# Buscar recursivamente en los hijos
	for child in node.get_children():
		_apply_special_material(child)


func _apply_random_pattern():
	var base_speed = 12
	
	match current_pattern:
		0:  # Movimiento recto hacia adelante
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		1:  # Giro a la izquierda
			rotate_y(deg_to_rad(90))
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		2:  # Giro a la derecha
			rotate_y(deg_to_rad(-90))
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		3:  # Movimiento en zigzag
			var zig_direction = 1 if randf() > 0.5 else -1
			rotate_y(deg_to_rad(45 * zig_direction))
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		4:  # Parada y giro de 180 grados
			velocity = Vector3.ZERO
			await get_tree().create_timer(0.3).timeout
			if is_instance_valid(self):
				rotate_y(deg_to_rad(180))
				velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed * 1.5
		5:  # Movimiento rápido con giro aleatorio
			rotate_y(deg_to_rad(randf_range(-120, 120)))
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed * 1.3


func squash():
	squashed.emit()
	queue_free()


func _on_visible_on_screen_notifier_screen_exited():
	if not is_special_mob:
		queue_free()
	else:
		print(">>> Special mob exited screen but staying alive")
