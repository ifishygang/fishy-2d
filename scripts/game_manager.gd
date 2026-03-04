extends Node

var score := 0

var coins := 0

var level := 1
var xp := 0
var previous_level := 1

@export var base_xp_to_level := 100	# XP von Level 1 -> 2
@export var xp_growth := 1.25		 # XP werden pro Level teurer

# XP Bar customization
@export var xp_bar_height: float = 10.0  # Height of the XP bar in pixels
@export var xp_bar_y_position: float = 240  # Y position from top of screen

@onready var score_label: Label = $"../UILayer/ScoreLabel"
@onready var xp_label: Label = $"../UILayer/XPLabel"
@onready var level_label: Label = $"../UILayer/LevelLabel"
@onready var inventory_label: Label = $"../UILayer/InventoryLabel"
@onready var player_xp_bar: ProgressBar = $"../UILayer/XPBar"

var player: Node2D = null

# Reference to inventory manager
var _inventory: Node = null
var _tilemap: TileMap = null

func _ready() -> void:
	# Get inventory from scene tree
	_inventory = get_tree().root.get_node("Game/Inventory")
	
	# Get tilemap reference
	_tilemap = get_tree().root.get_node("Game/TileMap")
	
	# Get player reference for XP bar positioning
	player = get_tree().root.get_node("Game/Player")
	
	update_ui()

func _process(_delta: float) -> void:
	# Update XP bar value and position
	if is_instance_valid(player_xp_bar) and is_instance_valid(player):
		player_xp_bar.max_value = xp_to_next_level()
		player_xp_bar.value = xp
		
		# Position XP bar directly above player
		# Convert player world position to screen position
		var camera: Camera2D = player.get_node("Camera2D")
		var player_screen_x: float = (player.global_position.x - camera.global_position.x) * camera.zoom.x + get_viewport().get_visible_rect().size.x / 2.0
		
		# Position bar centered above player
		var bar_width: float = player_xp_bar.custom_minimum_size.x
		player_xp_bar.position.x = player_screen_x - bar_width / 2.0
		player_xp_bar.position.y = xp_bar_y_position
		
		# Update bar height if customized
		player_xp_bar.custom_minimum_size.y = xp_bar_height
		
		# Keep it visible on top
		player_xp_bar.z_index = 1000
		player_xp_bar.show()
		player_xp_bar.modulate.a = 1.0

func add_point() -> void:
	score += 1
	update_ui()

func xp_to_next_level() -> int:
	return int(round(base_xp_to_level * pow(xp_growth, level - 1)))

func add_xp(amount: int) -> void:
	xp += amount

	# Wenn genug XP vorhanden sind: Level hoch
	while xp >= xp_to_next_level():
		xp -= xp_to_next_level()
		previous_level = level
		level += 1
		
		# Check if player just left level 2
		if previous_level == 2 and level == 3:
			_on_level_up_from_2()

	update_ui()

func update_ui() -> void:
	if is_instance_valid(score_label):
		score_label.text = "Coins: %d" % score

	if is_instance_valid(xp_label):
		xp_label.text = "XP: %d / %d" % [xp, xp_to_next_level()]

	if is_instance_valid(level_label):
		level_label.text = "Level: %d" % level
	
	# Update inventory display
	_update_inventory_display()

func _update_inventory_display() -> void:
	if not is_instance_valid(inventory_label):
		return
	
	if _inventory == null or not _inventory.has_method("get_all_items"):
		inventory_label.text = ""
		return
	
	var items = _inventory.get_all_items()
	if items.is_empty():
		inventory_label.text = "Inventory: (empty)"
		return
	
	var text = "Inventory: "
	for i in range(items.size()):
		var item = items[i]
		text += item.item_name + " x" + str(item.stack_size)
		if i < items.size() - 1:
			text += ", "
	
	inventory_label.text = text

## Called when player reaches level 3 from level 2
func _on_level_up_from_2() -> void:
	print("Player reached level 3! Deleting tiles from front layer...")
	
	if _tilemap == null:
		print("ERROR: TileMap not found!")
		return
	
	# Get the front layer (layer 2, which is index 2)
	var front_layer: TileMapLayer = _tilemap.get_child(0)
	if front_layer == null or not front_layer is TileMapLayer:
		print("ERROR: Front layer not found!")
		return
	
	# Delete tiles at positions (11, 3), (11, 4), (11, 5) from the front layer
	var tile_positions: Array[Vector2i] = [
		Vector2i(11, 3),
		Vector2i(11, 4),
		Vector2i(11, 5)
	]
	
	for tile_pos in tile_positions:
		front_layer.erase_cell(tile_pos)
		print("Deleted tile at position: ", tile_pos)
