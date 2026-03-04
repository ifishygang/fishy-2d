extends PanelContainer
class_name InventorySlot

## A single slot in the inventory UI.

# Reference to inventory singleton
var _inventory: Node = null

var slot_index: int = 0
var inventory_ui: InventoryUI = null

var item: InventoryItem = null

@onready var icon_texture: TextureRect = $MarginContainer/HBoxContainer/IconTexture
@onready var count_label: Label = $MarginContainer/HBoxContainer/CountLabel

func _ready() -> void:
	# Get inventory singleton instance
	# Get inventory instance from scene tree
	_inventory = get_tree().root.get_node("Game/Inventory")
	if _inventory == null or not _inventory is InventoryManager:
		# Fallback: search for InventoryManager
		var game_node = get_tree().root.get_node("Game")
		if game_node != null:
			for child in game_node.get_children():
				if child is InventoryManager:
					_inventory = child
					break
	
	# Set minimum size for the slot
	custom_minimum_size = Vector2(28, 28)
	
	# Style the slot
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.2, 0.8)
	style.border_color = Color(0.3, 0.3, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", style)
	
	# Connect input events
	gui_input.connect(_on_gui_input)

func update_display(p_item: InventoryItem) -> void:
	item = p_item
	
	if item == null:
		icon_texture.texture = null
		icon_texture.visible = false
		count_label.visible = false
		return
	
	# Show icon
	if item.icon != null:
		icon_texture.texture = item.icon
	else:
		# Use a default placeholder based on item type
		icon_texture.texture = null
	
	icon_texture.visible = true
	
	# Show count if stacked
	if item.stack_size > 1:
		count_label.text = str(item.stack_size)
		count_label.visible = true
	else:
		count_label.visible = false

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if inventory_ui != null:
				inventory_ui.on_slot_clicked(slot_index)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if inventory_ui != null:
				inventory_ui.on_slot_secondary_clicked(slot_index)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if item == null:
		return null
	
	# Create drag preview
	var preview = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.5, 0.5, 0.5, 0.7)
	preview.add_theme_stylebox_override("panel", style)
	
	var texture = TextureRect.new()
	texture.texture = item.icon if item.icon else null
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.custom_minimum_size = Vector2(32, 32)
	preview.add_child(texture)
	
	set_drag_preview(preview)
	
	return {"slot_index": slot_index, "item": item}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	if not data.has("slot_index") or not data.has("item"):
		return false
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data.has("slot_index") and data.has("item"):
		var from_slot = data["slot_index"]
		if _inventory != null:
			_inventory.move_item(from_slot, slot_index)
