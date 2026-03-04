class_name InventoryItem
extends Resource

## Represents an item that can be stored in the player's inventory.

@export var item_id: String = ""           ## Unique identifier for the item
@export var item_name: String = "Item"     ## Display name
@export var description: String = ""       ## Item description
@export var item_type: String = "misc"    ## Type: "fish", "material", "consumable", "key_item", "misc"
@export var stack_size: int = 1            ## Current stack size (for stackable items)
@export var max_stack: int = 99            ## Maximum stack size
@export var icon: Texture2D = null          ## Icon to display in UI
@export var value: int = 0                 ## Monetary value (if sellable)
@export var rarity: int = 1                ## Rarity level: 1=common, 2=uncommon, 3=rare, 4=epic, 5=legendary

func _init(p_item_id: String = "", p_item_name: String = "Item", p_item_type: String = "misc") -> void:
	item_id = p_item_id
	item_name = p_item_name
	item_type = p_item_type

## Create a copy of this item (useful when splitting stacks)
func create_copy() -> InventoryItem:
	var new_item = InventoryItem.new()
	new_item.item_id = item_id
	new_item.item_name = item_name
	new_item.description = description
	new_item.item_type = item_type
	new_item.stack_size = stack_size
	new_item.max_stack = max_stack
	new_item.icon = icon
	new_item.value = value
	new_item.rarity = rarity
	return new_item

## Get the display color based on rarity
func get_rarity_color() -> Color:
	match rarity:
		1: return Color.WHITE        # Common
		2: return Color.GREEN        # Uncommon
		3: return Color.CYAN         # Rare
		4: return Color.MAGENTA      # Epic
		5: return Color.ORANGE       # Legendary
		_: return Color.WHITE

## Check if this item can stack with another
func can_stack_with(other: InventoryItem) -> bool:
	return item_id == other.item_id and stack_size < max_stack

## Add to stack, returns how many couldn't fit
func add_to_stack(amount: int) -> int:
	var space := max_stack - stack_size
	if amount <= space:
		stack_size += amount
		return 0  # All added
	else:
		stack_size = max_stack
		return amount - space  # Return overflow
