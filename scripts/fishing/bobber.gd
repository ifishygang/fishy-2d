extends Node2D

class_name Bobber

## Floating animation for the fishing bobber
## Bobber stays within one tile (16x16) with subtle floating movement

var float_speed := 2.0  # Speed of floating
var float_amplitude := 2.0  # How far up/down it floats (keep within tile)
var base_y: float = 0.0

func _ready() -> void:
	base_y = position.y

func _process(_delta: float) -> void:
	# Float up and down using sine wave, staying within tile boundaries
	# Amplitude of 2.0 keeps it within 16px tile while looking natural
	position.y = base_y + sin(Time.get_ticks_msec() / 1000.0 * float_speed * TAU) * float_amplitude
