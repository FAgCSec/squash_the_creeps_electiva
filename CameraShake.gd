extends Marker3D

# Camera shake parameters
var shake_intensity = 0.0
var shake_decay = 5.0  # How fast shake decays
var original_rotation: Vector3


func _ready():
	original_rotation = rotation


func _process(delta):
	if shake_intensity > 0:
		# Apply random shake to rotation
		rotation.x = original_rotation.x + randf_range(-shake_intensity, shake_intensity)
		rotation.z = original_rotation.z + randf_range(-shake_intensity, shake_intensity)
		
		# Decay shake intensity
		shake_intensity = lerp(shake_intensity, 0.0, shake_decay * delta)
		
		# Reset when shake is minimal
		if shake_intensity < 0.01:
			shake_intensity = 0.0
			rotation = original_rotation
	else:
		# Ensure rotation is reset
		rotation = original_rotation


func shake(intensity: float = 0.3, duration: float = 0.5):
	shake_intensity = intensity
	shake_decay = 1.0 / duration
