class_name FishingRod
extends Resource

## Represents a fishing rod with different properties.

@export var rod_name: String = "Basic Rod"
@export var description: String = "A simple fishing rod."
@export var hold_time_required: float = 2.0  ## Seconds to hold F to catch fish
@export var cooldown_time: float = 3.0  ## Seconds before fishing again
@export var xp_multiplier: float = 1.0  ## Multiplies XP gained
@export var allowed_fish: Array[FishType] = []  ## Which fish can be caught with this rod

## Get a random fish based on rarity weights
func get_random_fish() -> FishType:
	if allowed_fish.is_empty():
		return null
	
	var total_weight := 0
	for fish in allowed_fish:
		total_weight += fish.rarity_weight
	
	var random_value := randi() % total_weight
	var current_weight := 0
	
	for fish in allowed_fish:
		current_weight += fish.rarity_weight
		if current_weight > random_value:
			return fish
	
	return allowed_fish[0]  # Fallback to first fish
