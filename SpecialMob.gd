extends CharacterBody3D

signal squashed

@export var speed = 12
var pattern_time = 0.0
var pattern_duration = 0.0
var current_pattern = 0
var lifetime = 0.0
var max_lifetime = 15.0  # Dura 15 segundos antes de irse
var is_special_mob = false

func _physics_process(delta):
	if is_special_mob:
		lifetime += delta
		
		# Desaparecer después del tiempo máximo
		if lifetime >= max_lifetime:
			queue_free()
			return
		
		pattern_time += delta
		
		# Cambiar de patrón cada 2 segundos
		if pattern_time >= pattern_duration:
			pattern_time = 0.0
			pattern_duration = randf_range(1.5, 3.0)
			current_pattern = randi() % 6  # 6 patrones diferentes
			_apply_random_pattern()
		
		move_and_slide()
	else:
		# Comportamiento normal del mob
		move_and_slide()


func _apply_random_pattern():
	var base_speed = speed
	
	match current_pattern:
		0:  # Movimiento recto hacia adelante
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		1:  # Giro a la izquierda
			rotate_y(deg_to_rad(90))
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		2:  # Giro a la derecha
			rotate_y(deg_to_rad(-90))
			velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * base_speed
		3:  # Movimiento en zigzag (alternar izq/der cada poco)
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


func initialize(start_position, player_position):
	look_at_from_position(start_position, player_position, Vector3.UP)
	rotate_y(randf_range(-PI / 4, PI / 4))
	
	var random_speed = randf_range(10, 18)
	velocity = Vector3.FORWARD * random_speed
	velocity = velocity.rotated(Vector3.UP, rotation.y)
	
	$AnimationPlayer.speed_scale = random_speed / 10


func initialize_as_special(start_position):
	is_special_mob = true
	position = start_position
	position.y = 1.0  # Altura normal del suelo
	
	# Color dorado/amarillo brillante - buscar recursivamente el MeshInstance3D
	_apply_special_material($Pivot)
	
	# Iniciar con un patrón aleatorio
	_apply_random_pattern()
	
	if has_node("AnimationPlayer"):
		$AnimationPlayer.speed_scale = 1.5


func _apply_special_material(node: Node):
	# Aplicar material dorado brillante a todos los MeshInstance3D encontrados
	if node is MeshInstance3D:
		var material = StandardMaterial3D.new()
		material.albedo_color = Color(1, 0.8, 0, 1)  # Dorado
		material.emission_enabled = true
		material.emission = Color(1, 0.9, 0.2, 1)  # Amarillo brillante
		material.emission_energy = 3.0
		material.metallic = 0.8
		material.roughness = 0.2
		node.set_surface_override_material(0, material)
	
	# Buscar recursivamente en los hijos
	for child in node.get_children():
		_apply_special_material(child)


func squash():
	squashed.emit()
	queue_free()


func _on_visible_on_screen_notifier_screen_exited():
	queue_free()
