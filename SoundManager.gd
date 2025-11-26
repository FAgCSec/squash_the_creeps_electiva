extends Node

# AudioStreamPlayer nodes for different sound effects
var jump_sound: AudioStreamPlayer
var damage_sound: AudioStreamPlayer
var squash_sound: AudioStreamPlayer
var powerup_sound: AudioStreamPlayer


func _ready():
	# Create audio players with different volumes
	jump_sound = _create_audio_player("JumpSound", -8.0)
	damage_sound = _create_audio_player("DamageSound", -5.0)
	squash_sound = _create_audio_player("SquashSound", -8.0)
	powerup_sound = _create_audio_player("PowerUpSound", -5.0)
	
	# Generate simple procedural sounds
	_generate_procedural_sounds()


func _create_audio_player(node_name: String, volume_db: float) -> AudioStreamPlayer:
	var player = AudioStreamPlayer.new()
	player.name = node_name
	player.bus = "Master"
	player.volume_db = volume_db
	add_child(player)
	return player


func _generate_procedural_sounds():
	# Create simple procedural sounds using AudioStreamWAV
	# Jump sound: "woosh" - ascending pitch
	jump_sound.stream = _create_sweep_sound(400, 600, 0.15)
	
	# Damage sound: "crash" - harsh descending tone
	damage_sound.stream = _create_sweep_sound(300, 100, 0.25)
	
	# Squash sound: quick low thump
	squash_sound.stream = _create_sweep_sound(150, 80, 0.12)
	
	# Power-up sound: "ding" - high cheerful tone with fade out
	powerup_sound.stream = _create_sweep_sound(800, 1000, 0.3)


func _create_sweep_sound(start_freq: float, end_freq: float, duration: float) -> AudioStreamWAV:
	var sample_rate = 22050
	var num_samples = int(duration * sample_rate)
	var data = PackedByteArray()
	data.resize(num_samples * 2)  # 16-bit audio = 2 bytes per sample
	
	for i in range(num_samples):
		# Frequency sweep from start_freq to end_freq
		var t = float(i) / num_samples
		var freq = lerp(start_freq, end_freq, t)
		
		# Envelope: fade in quickly, fade out smoothly
		var envelope = 1.0
		if t < 0.1:
			envelope = t / 0.1  # Quick fade in
		elif t > 0.7:
			envelope = 1.0 - ((t - 0.7) / 0.3)  # Smooth fade out
		
		# Generate sine wave
		var phase = 2.0 * PI * freq * float(i) / sample_rate
		var value = sin(phase) * envelope * 0.5  # 0.5 to prevent clipping
		
		# Convert to 16-bit signed integer
		var sample = int(value * 32767)
		sample = clampi(sample, -32768, 32767)
		
		# Write as little-endian 16-bit
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	
	# Create AudioStreamWAV
	var stream = AudioStreamWAV.new()
	stream.data = data
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	
	return stream


func play_jump():
	if jump_sound:
		jump_sound.play()
		print("🔊 Jump sound (woosh)")


func play_damage():
	if damage_sound:
		damage_sound.play()
		print("🔊 Damage sound (crash)")


func play_squash():
	if squash_sound:
		squash_sound.play()
		print("🔊 Squash sound (thump)")


func play_powerup():
	if powerup_sound:
		powerup_sound.play()
		print("🔊 Power-up sound (ding)")
