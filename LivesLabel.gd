extends Label

func _ready():
	text = "Lives: 3"


func _on_player_health_changed(new_health):
	text = "Lives: %d" % new_health
