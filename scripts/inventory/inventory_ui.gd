extends Control
class_name InventoryUI

## UI controller for the player's inventory.
## Displays inventory as text only (no icons)

var inventory_visible := false
var selected_slot: int = -1

# Node references (set in _ready via call_deferred)
var panel: Panel = null
var items_label: Control = null

# Reference to inventory
var inv: InventoryManager

# ===== INVENTORY APPEARANCE CUSTOMIZATION =====
# Font size for the inventory text
@export var font_size: int = 14

# Text color (white by default)
@export var text_color: Color = Color.WHITE

# Title color (cyan by default)
@export var title_color: Color = Color.CYAN

# Background color for the panel
@export var background_color: Color = Color(0.1, 0.1, 0.15, 0.9)

# Border color for the panel
@export var border_color: Color = Color(0.3, 0.3, 0.4, 1.0)

# Border width in pixels
@export var border_width: int = 2

# Corner radius
@export var corner_radius: int = 4

# Padding inside the panel (in pixels)
@export var padding: int = 8

# ===== RARITY COLORS =====
# Customize colors for different rarity levels
@export var rarity_common: Color = Color.WHITE	   # Common
@export var rarity_uncommon: Color = Color.GREEN	 # Uncommon  
@export var rarity_rare: Color = Color.CYAN		  # Rare
@export var rarity_epic: Color = Color.MAGENTA	   # Epic
@export var rarity_legendary: Color = Color.ORANGE   # Legendary

func _ready() -> void:
	# Get inventory instance from scene tree
	inv = _find_inventory_in_tree()
	
	# Connect to inventory signals if available
	if inv != null and inv.has_signal("inventory_changed"):
		inv.inventory_changed.connect(_on_inventory_changed)
	
	# Wait for the next frame to apply styling (nodes may not be ready yet)
	call_deferred("_on_ready_deferred")

func _on_ready_deferred() -> void:
	# Try to get nodes again after scene is fully loaded
	panel = $Panel if has_node("Panel") else null
	items_label = $Panel/ItemsLabel if has_node("Panel/ItemsLabel") else null
	
	# Apply custom styling
	_apply_custom_styling()
	
	# Hide by default
	hide()

func _find_inventory_in_tree() -> InventoryManager:
	# Search scene tree for InventoryManager
	var root = get_tree().root
	if root == null:
		return null
	
	# Try direct path first - the Inventory node IS the InventoryManager
	var inventory = root.get_node("Game/Inventory")
	if inventory is InventoryManager:
		return inventory
	
	# Also try to find InventoryManager in the scene tree
	var game = root.get_node("Game")
	if game != null:
		for child in game.get_children():
			if child is InventoryManager:
				return child
	
	print("Could not find InventoryManager!")
	return null

func _on_inventory_changed() -> void:
	update_display()

func _apply_custom_styling() -> void:
	if panel == null:
		return
	
	# Create custom style for the panel
	var style = StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(corner_radius)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	
	panel.add_theme_stylebox_override("panel", style)
	
	# Apply text settings to the label
	if items_label != null:
		items_label.add_theme_font_size_override("font_size", font_size)
		items_label.add_theme_color_override("font_color", text_color)

func _get_rarity_color(rarity: int) -> Color:
	match rarity:
		1: return rarity_common
		2: return rarity_uncommon
		3: return rarity_rare
		4: return rarity_epic
		5: return rarity_legendary
		_: return rarity_common

func _color_to_hex(color: Color) -> String:
	return "#%02x%02x%02x" % [int(color.r * 255), int(color.g * 255), int(color.b * 255)]

func update_display() -> void:
	if inv == null:
		inv = _find_inventory_in_tree()
	
	if inv == null:
		print("Inventory not found!")
		return
	
	# Try to get items_label if not set
	if items_label == null:
		if has_node("Panel/ItemsLabel"):
			items_label = $Panel/ItemsLabel
	
	if items_label == null:
		print("ItemsLabel not found!")
		return
	
	# Build text representation of inventory
	var text = ""
	
	# Add title
	text += "[color=#%s]=== INVENTORY ===[/color]\n" % _color_to_hex(title_color)
	
	var items = inv.get_all_items()
	
	if items.is_empty():
		text += "(empty)"
	else:
		for item in items:
			# Get color for this item's rarity
			var item_color = _get_rarity_color(item.rarity)
			text += "[color=#%s]%s[/color] x%d\n" % [
				_color_to_hex(item_color),
				item.item_name,
				item.stack_size
			]
	
	# Set the text
	items_label.text = text
	print("Inventory display updated: ", text)

func show_inventory() -> void:
	inventory_visible = true
	visible = true
	# Force refresh the inventory reference and display
	inv = _find_inventory_in_tree()
	update_display()
	print("Inventory opened, items: ", inv.get_all_items().size() if inv else 0)

func hide_inventory() -> void:
	inventory_visible = false
	visible = false
	selected_slot = -1
	print("Inventory closed")

func toggle_inventory() -> void:
	if inventory_visible:
		hide_inventory()
	else:
		show_inventory()

# ===== PUBLIC METHODS TO CHANGE APPEARANCE AT RUNTIME =====

## Set the font size for all inventory text
func set_font_size(new_size: int) -> void:
	font_size = new_size
	_apply_custom_styling()
	update_display()

## Set the main text color
func set_text_color(new_color: Color) -> void:
	text_color = new_color
	_apply_custom_styling()
	update_display()

## Set the title color
func set_title_color(new_color: Color) -> void:
	title_color = new_color
	update_display()

## Set the background color
func set_background_color(new_color: Color) -> void:
	background_color = new_color
	_apply_custom_styling()

## Set the border color
func set_border_color(new_color: Color) -> void:
	border_color = new_color
	_apply_custom_styling()

## Set a specific rarity color (1-5)
func set_rarity_color(rarity: int, color: Color) -> void:
	match rarity:
		1: rarity_common = color
		2: rarity_uncommon = color
		3: rarity_rare = color
		4: rarity_epic = color
		5: rarity_legendary = color
	update_display()

## Apply a complete theme (preset styles)
func apply_preset_theme(theme_name: String) -> void:
	match theme_name:
		"dark":
			background_color = Color(0.1, 0.1, 0.15, 0.9)
			border_color = Color(0.3, 0.3, 0.4, 1.0)
			text_color = Color.WHITE
			title_color = Color.CYAN
		"light":
			background_color = Color(0.9, 0.9, 0.85, 0.95)
			border_color = Color(0.5, 0.5, 0.5, 1.0)
			text_color = Color.BLACK
			title_color = Color.BLUE
		"gold":
			background_color = Color(0.15, 0.12, 0.05, 0.95)
			border_color = Color(0.8, 0.6, 0.2, 1.0)
			text_color = Color(1.0, 0.9, 0.7)
			title_color = Color(1.0, 0.8, 0.3)
		"forest":
			background_color = Color(0.1, 0.15, 0.1, 0.9)
			border_color = Color(0.2, 0.5, 0.2, 1.0)
			text_color = Color(0.7, 0.9, 0.7)
			title_color = Color(0.3, 0.8, 0.3)
		"ocean":
			background_color = Color(0.05, 0.1, 0.2, 0.9)
			border_color = Color(0.2, 0.4, 0.7, 1.0)
			text_color = Color(0.6, 0.8, 1.0)
			title_color = Color(0.3, 0.6, 1.0)
	
	_apply_custom_styling()
	update_display()
