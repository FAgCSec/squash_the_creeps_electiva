extends Area3D

signal collected

@export var powerup_type = "double_jump"
@export var duration = 10.0
@export var rotation_speed = 2.0

var time = 0.0
var label: Label3D


func _ready():
	# Set up collision layers
	collision_layer = 0
	collision_mask = 1  # Detect player (layer 1)
	
	# Create floating emoji/icon
	label = Label3D.new()
	label.text = "⬆️"  # Up arrow emoji for jump
	label.font_size = 64
	label.modulate = Color(0, 1, 1, 1)  # Cyan color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	
	# Connect body entered signal
	body_entered.connect(_on_body_entered)


func _process(delta):
	# Rotate the power-up
	rotate_y(rotation_speed * delta)
	
	# Float up and down
	time += delta
	var float_offset = sin(time * 3.0) * 0.3
	if label:
		label.position.y = float_offset


func _on_body_entered(body):
	if body.is_in_group(&"player") or body.name == "Player":
		# Apply power-up effect
		if body.has_method("activate_double_jump"):
			body.activate_double_jump(duration)
		
		collected.emit()
		queue_free()


func initialize(spawn_position: Vector3):
	position = spawn_position
	position.y = 1.5  # Float above ground
