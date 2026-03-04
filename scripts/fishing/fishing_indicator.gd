extends Sprite2D

class_name FishingIndicator

## Shows an exclamation mark above the player when fish is biting

func _ready() -> void:
	visible = false

func show_indicator() -> void:
	visible = true

func hide_indicator() -> void:
	visible = false
