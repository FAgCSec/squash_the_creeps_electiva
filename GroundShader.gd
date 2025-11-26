extends Node3D

# Shader material for ground with grid pattern
func _ready():
	var ground = get_parent().get_node("Ground")
	if ground:
		var mat = ground.get_surface_override_material(0)
		if mat == null:
			mat = StandardMaterial3D.new()
			ground.set_surface_override_material(0, mat)
