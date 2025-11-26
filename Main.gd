extends Node

@export var mob_scene: PackedScene
@export var powerup_scene: PackedScene
@export var double_jump_powerup_scene: PackedScene

var powerup_spawn_timer = 0.0
var powerup_spawn_interval = 30.0  # Spawn power-up every 30 seconds
var kills_for_special_mob = 5
var current_kills = 0
var special_mob_spawned = false


func _ready():
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# Use PCF13 shadow filtering to improve quality (Medium maps to PCF5 instead).
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)

		# Darken the light's energy to compensate for sRGB blending (without affecting sky rendering).
		$DirectionalLight3D.sky_mode = DirectionalLight3D.SKY_MODE_SKY_ONLY
		var new_light: DirectionalLight3D = $DirectionalLight3D.duplicate()
		new_light.light_energy = 0.35
		new_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add_child(new_light)

	$UserInterface/Retry.hide()
	
	# Connect player signals for health system
	_connect_player_signals()
	
	# Connect score label to power-up system
	if has_node("UserInterface/ScoreLabel"):
		$UserInterface/ScoreLabel.powerup_earned.connect(_on_powerup_earned)


func _process(delta):
	# Timer for double jump power-up spawn
	powerup_spawn_timer += delta
	if powerup_spawn_timer >= powerup_spawn_interval:
		powerup_spawn_timer = 0.0
		spawn_double_jump_powerup()


func _unhandled_input(event):
	if event.is_action_pressed(&"ui_accept") and $UserInterface/Retry.visible:
		get_tree().reload_current_scene()


func _on_mob_timer_timeout():
	# Create a new instance of the Mob scene.
	var mob = mob_scene.instantiate()

	# Choose a random location on the SpawnPath.
	var mob_spawn_location = get_node(^"SpawnPath/SpawnLocation")
	mob_spawn_location.progress_ratio = randf()

	# Communicate the spawn location and the player's location to the mob.
	var player_position = $Player.position
	mob.initialize(mob_spawn_location.position, player_position)

	# Spawn the mob by adding it to the Main scene.
	add_child(mob)
	# We connect the mob to the score label to update the score upon squashing a mob.
	mob.squashed.connect(func(): _on_mob_killed(false))


func _on_player_hit():
	$MobTimer.stop()
	$UserInterface/Retry.show()


# Connect player health to HUD
func _connect_player_signals():
	if has_node("Player") and has_node("UserInterface/HealthBar"):
		$Player.health_changed.connect($UserInterface/HealthBar._on_player_health_changed)
	
	# Connect lives label if it exists
	if has_node("Player") and has_node("UserInterface/LivesLabel"):
		$Player.health_changed.connect($UserInterface/LivesLabel._on_player_health_changed)
	
	# Connect health to ScoreLabel to show lives
	if has_node("Player") and has_node("UserInterface/ScoreLabel"):
		$Player.health_changed.connect($UserInterface/ScoreLabel._on_player_health_changed)
	
	# Connect rage mode to vignette effect
	if has_node("Player"):
		$Player.rage_mode_changed.connect(_on_rage_mode_changed)


func _on_powerup_earned():
	# Activate power-up directly on player (no pickup needed)
	if has_node("Player"):
		$Player.activate_rage_mode(5.0)
	
	# Show timer in ScoreLabel
	if has_node("UserInterface/ScoreLabel"):
		$UserInterface/ScoreLabel.show_rage_timer(5.0)


func _on_rage_mode_changed(is_active: bool):
	# Show/hide red vignette effect on screen edges
	if has_node("UserInterface/RageModeVignette"):
		$UserInterface/RageModeVignette.visible = is_active


func _on_mob_killed(is_special: bool):
	print("=== MOB KILLED - is_special: ", is_special, " ===")
	
	# Update score
	$UserInterface/ScoreLabel._on_Mob_squashed(is_special)
	
	# Count kills for special mob (only count normal mobs)
	if not is_special:
		current_kills += 1
		print(">>> Current kills: ", current_kills, "/", kills_for_special_mob)
		print(">>> Special mob spawned flag: ", special_mob_spawned)
		
		if current_kills >= kills_for_special_mob and not special_mob_spawned:
			print("!!! SPAWNING SPECIAL MOB !!!")
			spawn_special_mob()
			current_kills = 0
			special_mob_spawned = true
			# Reset flag after some time to allow another special mob later
			get_tree().create_timer(20.0).timeout.connect(func(): 
				print(">>> Special mob flag reset")
				special_mob_spawned = false
			)


func spawn_special_mob():
	print("!!! ===== SPAWN SPECIAL MOB START ===== !!!")
	# Create special mob instance (usa el script Mob.gd normal que ahora tiene las funciones especiales)
	var special_mob = mob_scene.instantiate()
	print(">>> Special mob instantiated: ", special_mob)
	
	# Choose random spawn location
	var mob_spawn_location = get_node(^"SpawnPath/SpawnLocation")
	mob_spawn_location.progress_ratio = randf()
	print(">>> Spawn location: ", mob_spawn_location.position)
	
	# Add to scene first
	add_child(special_mob)
	print(">>> Special mob added to scene")
	
	# Initialize as special (ahora que está en la escena)
	print(">>> Calling initialize_as_special...")
	special_mob.initialize_as_special(mob_spawn_location.position)
	
	# Connect to score with special flag
	special_mob.squashed.connect(func(): _on_mob_killed(true))
	
	print("!!! Special Mob SPAWNED at: ", special_mob.position, " !!!")
	print("!!! ===== SPAWN SPECIAL MOB END ===== !!!")


func spawn_double_jump_powerup():
	print("Spawning Double Jump PowerUp!")
	# Create Area3D for power-up
	var powerup = Area3D.new()
	powerup.collision_layer = 0
	powerup.collision_mask = 1
	powerup.name = "DoubleJumpPowerUp"
	
	# Add collision shape
	var collision = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 1.0
	collision.shape = shape
	powerup.add_child(collision)
	
	# Add visible mesh (bright cyan sphere)
	var mesh_instance = MeshInstance3D.new()
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = 0.8
	sphere_mesh.height = 1.6
	mesh_instance.mesh = sphere_mesh
	
	# Create bright cyan material
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0, 1, 1, 1)  # Cyan
	material.emission_enabled = true
	material.emission = Color(0, 1, 1, 1)
	material.emission_energy = 3.0  # Very bright
	mesh_instance.set_surface_override_material(0, material)
	powerup.add_child(mesh_instance)
	
	# Add label on top
	var label = Label3D.new()
	label.text = "⬆️"
	label.font_size = 128
	label.modulate = Color(1, 1, 1, 1)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 1.0
	label.outline_size = 8
	label.outline_modulate = Color(0, 0, 0, 1)
	powerup.add_child(label)
	
	# Position at random location
	var spawn_location = get_node(^"SpawnPath/SpawnLocation")
	spawn_location.progress_ratio = randf()
	powerup.position = spawn_location.position
	powerup.position.y = 2.0  # Higher up
	
	# Connect signal
	powerup.body_entered.connect(func(body):
		if body.name == "Player" or body.is_in_group(&"player"):
			if body.has_method("activate_double_jump"):
				body.activate_double_jump(15.0)
			print("Double Jump activated!")
			powerup.queue_free()
	)
	
	# Add floating animation
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(powerup, "position:y", powerup.position.y + 0.5, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(powerup, "position:y", powerup.position.y - 0.5, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	
	# Add rotation animation
	var rotation_tween = create_tween()
	rotation_tween.set_loops()
	rotation_tween.tween_property(powerup, "rotation:y", TAU, 3.0)
	
	add_child(powerup)
	print("Double Jump PowerUp spawned at: ", powerup.position)
	
	# Auto-destroy after 10 seconds
	await get_tree().create_timer(10.0).timeout
	if is_instance_valid(powerup):
		print("Double Jump PowerUp expired and removed")
		powerup.queue_free()
