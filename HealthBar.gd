extends HBoxContainer

@export var heart_texture: Texture2D
@export var empty_heart_texture: Texture2D

var hearts = []
var health_label: Label


func _ready():
	# Create health label
	health_label = Label.new()
	health_label.add_theme_font_size_override("font_size", 24)
	health_label.text = "Lives: 3"
	add_child(health_label)
	
	# Create 3 heart icons
	for i in range(3):
		var heart = TextureRect.new()
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.custom_minimum_size = Vector2(40, 40)
		add_child(heart)
		hearts.append(heart)
	
	update_hearts(3)


func update_hearts(health: int):
	# Update text label
	health_label.text = "Lives: %d" % health
	
	for i in range(hearts.size()):
		if i < health:
			# Show full heart
			hearts[i].modulate = Color(1, 1, 1, 1)
			hearts[i].texture = _get_heart_texture()
		else:
			# Show empty/faded heart
			hearts[i].modulate = Color(1, 1, 1, 0.3)
			hearts[i].texture = _get_heart_texture()


func _get_heart_texture() -> Texture2D:
	# If custom textures are set, use them, otherwise create a simple colored rect
	if heart_texture:
		return heart_texture
	
	# Create a simple heart placeholder using a white square
	# In the editor, you can replace this with actual heart sprites
	return null


func _on_player_health_changed(new_health):
	update_hearts(new_health)
