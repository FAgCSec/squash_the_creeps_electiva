extends Label

signal powerup_earned

var score = 0
var kills_for_powerup = 5
var current_kills = 0
var rage_time_remaining = 0.0
var showing_rage = false
var cooldown_time_remaining = 0.0
var is_on_cooldown = false
var player_lives = 3
var double_jump_time_remaining = 0.0
var showing_double_jump = false


func _ready():
	text = "%s | Score: %s" % [_get_hearts_display(), score]


func _get_hearts_display() -> String:
	var hearts = ""
	var max_lives = 3
	
	# Full hearts for current lives
	for i in range(player_lives):
		hearts += "♥"
	
	# Empty hearts for lost lives
	var lost_lives = max_lives - player_lives
	for i in range(lost_lives):
		hearts += "♡"
	
	return hearts


func _process(delta):
	if showing_rage and rage_time_remaining > 0:
		rage_time_remaining -= delta
		if showing_double_jump:
			text = "%s | Score: %s | RAGE: %.1fs | JUMP: %.1fs" % [_get_hearts_display(), score, rage_time_remaining, double_jump_time_remaining]
		else:
			text = "%s | Score: %s | RAGE MODE: %.1fs" % [_get_hearts_display(), score, rage_time_remaining]
		if rage_time_remaining <= 0:
			showing_rage = false
			is_on_cooldown = true
			cooldown_time_remaining = 20.0
			if showing_double_jump:
				text = "%s | Score: %s | Cooldown: %.1fs | JUMP: %.1fs" % [_get_hearts_display(), score, cooldown_time_remaining, double_jump_time_remaining]
			else:
				text = "%s | Score: %s | Cooldown: %.1fs" % [_get_hearts_display(), score, cooldown_time_remaining]
	elif is_on_cooldown and cooldown_time_remaining > 0:
		cooldown_time_remaining -= delta
		if showing_double_jump:
			text = "%s | Score: %s | Cooldown: %.1fs | JUMP: %.1fs" % [_get_hearts_display(), score, cooldown_time_remaining, double_jump_time_remaining]
		else:
			text = "%s | Score: %s | Cooldown: %.1fs" % [_get_hearts_display(), score, cooldown_time_remaining]
		if cooldown_time_remaining <= 0:
			is_on_cooldown = false
			if showing_double_jump:
				text = "%s | Score: %s | DOUBLE JUMP: %.1fs" % [_get_hearts_display(), score, double_jump_time_remaining]
			else:
				text = "%s | Score: %s" % [_get_hearts_display(), score]
	elif showing_double_jump and double_jump_time_remaining > 0:
		double_jump_time_remaining -= delta
		text = "%s | Score: %s | DOUBLE JUMP: %.1fs" % [_get_hearts_display(), score, double_jump_time_remaining]
		if double_jump_time_remaining <= 0:
			showing_double_jump = false
			text = "%s | Score: %s" % [_get_hearts_display(), score]


func _on_Mob_squashed(is_special: bool = false):
	if is_special:
		score += 3  # Special mob gives triple points
	else:
		score += 1
	current_kills += 1
	
	# Update text based on current state
	if showing_rage:
		text = "%s | Score: %s | RAGE MODE: %.1fs" % [_get_hearts_display(), score, rage_time_remaining]
	elif is_on_cooldown:
		text = "%s | Score: %s | Cooldown: %.1fs" % [_get_hearts_display(), score, cooldown_time_remaining]
	else:
		text = "%s | Score: %s" % [_get_hearts_display(), score]
	
	# Check if player earned power-up (only if not on cooldown)
	if current_kills >= kills_for_powerup and not is_on_cooldown and not showing_rage:
		current_kills = 0
		powerup_earned.emit()


func _on_player_health_changed(new_health):
	player_lives = new_health
	# Update display immediately
	if showing_rage:
		text = "%s | Score: %s | RAGE MODE: %.1fs" % [_get_hearts_display(), score, rage_time_remaining]
	elif is_on_cooldown:
		text = "%s | Score: %s | Cooldown: %.1fs" % [_get_hearts_display(), score, cooldown_time_remaining]
	else:
		text = "%s | Score: %s" % [_get_hearts_display(), score]


func show_rage_timer(duration: float):
	showing_rage = true
	rage_time_remaining = duration


func show_double_jump_timer(duration: float):
	showing_double_jump = true
	double_jump_time_remaining = duration
