class_name FishingData
extends Node

## Central manager for all fishing-related data.
## Add new FishTypes and FishingRods here to expand the game.

# Built-in fish types - add new fish here!
# To add a new fish, create a new FishType resource or add programmatically:
# var new_fish := FishType.new()
# new_fish.fish_name = "Rare Fish"
# new_fish.min_xp = 10
# new_fish.max_xp = 50
# new_fish.rarity_weight = 1  # Rare!
# FISH_TYPES.append(new_fish)

## All available fish types in the game
var fish_types: Array[FishType] = []

## All available fishing rods in the game
var fishing_rods: Array[FishingRod] = []

## Current rod the player is using
var current_rod_index: int = 0

func _ready() -> void:
	_setup_default_fish()
	_setup_default_rods()
	print_fish_catalog()
	print_rod_catalog()

func _setup_default_fish() -> void:
	# Create default fish types
	var common := FishType.new()
	common.fish_name = "Common"
	common.description = "A tiny fish."
	common.min_xp = 1
	common.max_xp = 3
	common.rarity_weight = 80  # Very common
	fish_types.append(common)
	
	var rare := FishType.new()
	rare.fish_name = "Rare"
	rare.description = "A tasty freshwater fish."
	rare.min_xp = 5
	rare.max_xp = 15
	rare.rarity_weight = 15  # Common
	fish_types.append(rare)
	
	var epic := FishType.new()
	epic.fish_name = "Epic"
	epic.description = "A prized catches!"
	epic.min_xp = 20
	epic.max_xp = 35
	epic.rarity_weight = 4  # Uncommon
	fish_types.append(epic)
	
	var legendary := FishType.new()
	legendary.fish_name = "Legendary"
	legendary.description = "A legendary legendary fish!"
	legendary.min_xp = 50
	legendary.max_xp = 100
	legendary.rarity_weight = 1  # Rare!
	fish_types.append(legendary)
	


func _setup_default_rods() -> void:
	# Create default fishing rods
	
	# Basic Rod
	var basic_rod := FishingRod.new()
	basic_rod.rod_name = "Wooden Rod"
	basic_rod.description = "A simple wooden fishing rod."
	basic_rod.hold_time_required = 5.0  # 5 seconds to wait before catching
	basic_rod.cooldown_time = 3.0
	basic_rod.xp_multiplier = 1.0
	basic_rod.allowed_fish = fish_types  # Can catch all fish
	fishing_rods.append(basic_rod)
	
	# Enhanced Rod
	var enhanced_rod := FishingRod.new()
	enhanced_rod.rod_name = "Fiberglass Rod"
	enhanced_rod.description = "A better rod with faster catch time."
	enhanced_rod.hold_time_required = 1.5  # Faster!
	enhanced_rod.cooldown_time = 2.5  # Shorter cooldown
	enhanced_rod.xp_multiplier = 1.2  # 20% more XP
	enhanced_rod.allowed_fish = fish_types
	fishing_rods.append(enhanced_rod)
	
	# Master Rod - only catches rare fish!
	var master_rod := FishingRod.new()
	master_rod.rod_name = "Master's Rod"
	master_rod.description = "A legendary rod that only catches the rarest fish!"
	master_rod.hold_time_required = 3.0  # Longer hold time
	master_rod.cooldown_time = 5.0  # Longer cooldown
	master_rod.xp_multiplier = 2.0  # Double XP!
	# Only allow rare fish (epic and above)
	master_rod.allowed_fish = [fish_types[2], fish_types[3]]  # epic, legendary_koi, legendary
	fishing_rods.append(master_rod)

## Get the currently equipped rod
func get_current_rod() -> FishingRod:
	if fishing_rods.is_empty():
		return null
	return fishing_rods[current_rod_index]

## Switch to a different rod by index
func switch_rod(index: int) -> bool:
	if index >= 0 and index < fishing_rods.size():
		current_rod_index = index
		return true
	return false

## Add a new fish type programmatically
func add_fish_type(fish: FishType) -> void:
	fish_types.append(fish)
	# Update rods that allow all fish
	for rod in fishing_rods:
		if rod.allowed_fish.size() == fish_types.size() - 1:
			rod.allowed_fish.append(fish)

## Add a new fishing rod programmatically
func add_fishing_rod(rod: FishingRod) -> void:
	fishing_rods.append(rod)

## Print all available fish (useful for debugging)
func print_fish_catalog() -> void:
	print("=== FISH CATALOG ===")
	for i in range(fish_types.size()):
		var fish = fish_types[i]
		print("%d. %s - %s (XP: %d-%d, Rarity: %d)" % [i, fish.fish_name, fish.description, fish.min_xp, fish.max_xp, fish.rarity_weight])

## Print all available rods (useful for debugging)
func print_rod_catalog() -> void:
	print("=== ROD CATALOG ===")
	for i in range(fishing_rods.size()):
		var rod = fishing_rods[i]
		print("%d. %s - %s (Hold: %.1fs, Cooldown: %.1fs, Multiplier: %.1fx)" % [i, rod.rod_name, rod.description, rod.hold_time_required, rod.cooldown_time, rod.xp_multiplier])
