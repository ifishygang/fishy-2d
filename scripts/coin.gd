extends Area2D

class_name Coin

@onready var game_manager = %GameManager
@onready var animation_player = $AnimationPlayer

# XP reward for collecting this coin
@export var xp_reward: int = 5

# Respawn settings
@export var respawn_enabled: bool = true
@export var respawn_time: float = 5.0  # Time in seconds before coin respawns

# Original position for respawning
var original_position: Vector2
var respawn_timer: float = 0.0
var is_active: bool = true

func _ready() -> void:
	# Store the original position for respawning
	original_position = position

func _process(delta: float) -> void:
	# Handle respawn countdown
	if not is_active and respawn_enabled:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			respawn_coin()

func _on_body_entered(_body):
	# Only collect if the coin is active
	if not is_active:
		return
	
	# Add score (coins are NOT stored in inventory, just increase score)
	game_manager.add_point()
	game_manager.add_xp(xp_reward)
	
	# Deactivate the coin and start respawn countdown
	deactivate_coin()
	
	# Play success sound (Coins 3)
	if has_node("SuccessSound"):
		$SuccessSound.play()
	# Also play pickup sound if it exists
	if has_node("PickupSound"):
		$PickupSound.play()
	
	# Only delete if respawning is disabled
	if not respawn_enabled:
		# Delete the coin permanently
		await get_tree().create_timer(0.5).timeout
		queue_free()
	# If respawning is enabled, just stay deactivated until respawn_coin() is called

func deactivate_coin() -> void:
	"""Deactivate the coin after collection"""
	is_active = false
	respawn_timer = respawn_time
	
	# Hide the coin visually
	visible = false
	# Disable collision
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)

func respawn_coin() -> void:
	"""Respawn the coin at its original position"""
	is_active = true
	position = original_position
	
	# Make visible again
	visible = true
	# Re-enable collision
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)
	
	# Reset animation
	if animation_player:
		animation_player.play("RESET")
	
	print("Coin respawned at: ", original_position)
