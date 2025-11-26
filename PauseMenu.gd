extends Control

signal resume_pressed
signal restart_pressed

var is_in_options = false


func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Hide options menu initially
	if has_node("OptionsMenu"):
		$OptionsMenu.hide()
	if has_node("VBoxContainer"):
		$VBoxContainer.show()
	
	# Set initial volume to 5%
	var initial_volume = 5.0
	var db = linear_to_db(initial_volume / 100.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), db)
	
	# Update slider if it exists
	if has_node("OptionsMenu/Panel/VBoxContainer/VolumeSlider"):
		$OptionsMenu/Panel/VBoxContainer/VolumeSlider.value = initial_volume
	if has_node("OptionsMenu/Panel/VBoxContainer/VolumeValue"):
		$OptionsMenu/Panel/VBoxContainer/VolumeValue.text = str(int(initial_volume)) + "%"


func _unhandled_input(event):
	if event.is_action_pressed(&"ui_cancel"):  # ESC key
		if visible:
			_on_resume_pressed()
		else:
			show_pause_menu()


func show_pause_menu():
	show()
	get_tree().paused = true


func hide_pause_menu():
	hide()
	get_tree().paused = false


func _on_resume_pressed():
	hide_pause_menu()
	resume_pressed.emit()


func _on_restart_pressed():
	hide_pause_menu()
	get_tree().paused = false
	get_tree().reload_current_scene()
	restart_pressed.emit()


func _on_options_pressed():
	# Show options menu, hide main pause menu
	is_in_options = true
	if has_node("VBoxContainer"):
		$VBoxContainer.hide()
	if has_node("OptionsMenu"):
		$OptionsMenu.show()


func _on_back_pressed():
	# Return to main pause menu from options
	is_in_options = false
	if has_node("OptionsMenu"):
		$OptionsMenu.hide()
	if has_node("VBoxContainer"):
		$VBoxContainer.show()


func _on_master_volume_changed(value: float):
	# value is from 0 to 100
	# Convert to dB: -80 dB (silent) to 0 dB (full volume)
	var db = linear_to_db(value / 100.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), db)
	
	# Update volume label
	if has_node("OptionsMenu/Panel/VBoxContainer/VolumeValue"):
		$OptionsMenu/Panel/VBoxContainer/VolumeValue.text = str(int(value)) + "%"
