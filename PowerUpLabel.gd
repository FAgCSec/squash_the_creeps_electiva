extends Label

var active_powerup = ""
var time_remaining = 0.0


func _ready():
	text = ""
	hide()


func _process(delta):
	if time_remaining > 0:
		time_remaining -= delta
		text = "%s: %.1fs" % [active_powerup, time_remaining]
		
		if time_remaining <= 0:
			hide()
			text = ""
			active_powerup = ""


func show_powerup(powerup_name: String, duration: float):
	active_powerup = powerup_name
	time_remaining = duration
	show()
