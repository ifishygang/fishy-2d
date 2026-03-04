extends Node

## Shopkeeper that shows a label when player is nearby and trades fish for coins

@export var detection_radius: float = 80.0
@export var shopkeeper_position: Vector2 = Vector2(552, -103)

@onready var label4: Control = null
var player: Node = null
var is_player_near: bool = false
var can_trade: bool = true  # Cooldown between trades

func _ready() -> void:
	# Get label4 reference
	label4 = get_tree().get_first_node_in_group("ui_labels")
	if label4 != null:
		label4.visible = false
	
	# Find player
	player = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	if player == null or label4 == null:
		return
	
	# Calculate distance to player
	var player_pos = Vector2.ZERO
	if player is Node2D:
		player_pos = (player as Node2D).global_position
	var distance = player_pos.distance_to(shopkeeper_position)
	
	# Show/hide label based on distance
	is_player_near = distance <= detection_radius
	
	if is_player_near:
		label4.visible = true
	else:
		label4.visible = false

func _input(event: InputEvent) -> void:
	# Check for F key press when near shopkeeper
	if is_player_near and can_trade:
		if event is InputEventKey and event.key_label == KEY_F and event.pressed:
			_attempt_trade()

func _attempt_trade() -> void:
	# Get the inventory
	var inventory = get_tree().root.get_node("Game/Inventory")
	if inventory == null:
		print("Inventory not found!")
		return
	
	# Get all fish items from inventory
	var items = inventory.get_all_items()
	var fish_found: bool = false
	
	# Find first fish item (type = "fish")
	for item in items:
		if item.item_type == "fish" and item.stack_size > 0:
			fish_found = true
			_sell_fish(item, inventory)
			break
	
	if not fish_found:
		print("No fish to sell!")

func _sell_fish(item: InventoryItem, inventory: InventoryManager) -> void:
	# Calculate coins based on fish value
	var coins_earned = item.value
	
	# Remove one fish from inventory
	inventory.remove_item(item.item_id, 1)
	
	# Add coins to game manager
	var game_manager = get_tree().root.get_node("Game/GameManager")
	if game_manager != null:
		game_manager.add_point()
		print("Sold ", item.item_name, " for ", coins_earned, " coins!")
	
	# Small cooldown to prevent spam
	can_trade = false
	await get_tree().create_timer(0.3).timeout
	can_trade = true
