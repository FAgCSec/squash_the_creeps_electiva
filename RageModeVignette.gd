extends Control

var glow_time = 0.0

func _process(delta):
	glow_time += delta * 3.0
	var glow_intensity = (sin(glow_time) * 0.3 + 1.2)
	
	# Aplicar el brillo pulsante a todos los bordes con mayor intensidad
	if has_node("TopEdge"):
		$TopEdge.modulate = Color(glow_intensity, glow_intensity * 0.5, glow_intensity * 0.5, 1.0)
	if has_node("BottomEdge"):
		$BottomEdge.modulate = Color(glow_intensity, glow_intensity * 0.5, glow_intensity * 0.5, 1.0)
	if has_node("LeftEdge"):
		$LeftEdge.modulate = Color(glow_intensity, glow_intensity * 0.5, glow_intensity * 0.5, 1.0)
	if has_node("RightEdge"):
		$RightEdge.modulate = Color(glow_intensity, glow_intensity * 0.5, glow_intensity * 0.5, 1.0)
	
	# Aplicar brillo a la luz ambiental
	if has_node("GlowLight"):
		var light = $GlowLight
		light.light_energy = glow_intensity * 0.3
