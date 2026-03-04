class_name FishType
extends Resource

## Represents a type of fish that can be caught while fishing.

@export var fish_name: String = "Fish"
@export var description: String = "A common fish."
@export var min_xp: int = 1
@export var max_xp: int = 10
@export var rarity_weight: int = 10  ## Higher = more common. Weight for random selection.
@export var sprite_texture: Texture2D = null  ## Optional: sprite for the fish

func get_random_xp() -> int:
	return randi_range(min_xp, max_xp)
