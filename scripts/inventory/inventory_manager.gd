extends Node

class_name InventoryManager
## Global inventory system singleton.
## Access from anywhere using: Inventory.add_item(item)
## Or: Inventory.get_item_count("fish_name")

signal inventory_changed()        ## Emitted when inventory changes
signal item_added(item: InventoryItem, amount: int)
signal item_removed(item: InventoryItem, amount: int)

## Maximum number of different item slots in inventory
const MAX_SLOTS: int = 10

## The inventory storage - array of InventoryItem or null
var slots: Array[InventoryItem] = []

func _ready() -> void:
	# Initialize empty slots
	slots.resize(MAX_SLOTS)
	slots.fill(null)
	print("Inventory initialized with ", MAX_SLOTS, " slots")

## Add an item to the inventory
## Returns true if successful, false if inventory is full
func add_item(item: InventoryItem, amount: int = 1) -> bool:
	if item == null or amount <= 0:
		return false
	
	# First, try to stack with existing items
	for i in range(slots.size()):
		if slots[i] != null and slots[i].item_id == item.item_id:
			var overflow = slots[i].add_to_stack(amount)
			if overflow == 0:
				# All items stacked
				item_added.emit(slots[i], amount)
				inventory_changed.emit()
				print("Added ", amount, " to existing stack of ", item.item_name)
				return true
			else:
				# Partially stacked, continue with remaining
				amount = overflow
	
	# Try to find empty slot for remaining items
	for i in range(slots.size()):
		if slots[i] == null:
			# Create a new item instance for the slot
			var new_item = item.create_copy()
			new_item.stack_size = min(amount, new_item.max_stack)
			slots[i] = new_item
			amount -= new_item.stack_size
			
			item_added.emit(new_item, new_item.stack_size)
			inventory_changed.emit()
			print("Added new item: ", new_item.item_name, " x", new_item.stack_size)
			
			if amount > 0:
				print("Warning: Could not add ", amount, " items - inventory might be full")
			return true
	
	# No space left
	print("Inventory full! Could not add ", item.item_name)
	return false

## Remove an item from inventory
## Returns true if successful, false if item not found
func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	
	# Find the item in inventory
	for i in range(slots.size()):
		if slots[i] != null and slots[i].item_id == item_id:
			var removed_amount = min(amount, slots[i].stack_size)
			slots[i].stack_size -= removed_amount
			
			item_removed.emit(slots[i], removed_amount)
			
			# Remove slot if empty
			if slots[i].stack_size <= 0:
				slots[i] = null
			
			inventory_changed.emit()
			print("Removed ", removed_amount, " of ", item_id)
			return true
	
	return false

## Get the count of a specific item
func get_item_count(item_id: String) -> int:
	var count := 0
	for slot in slots:
		if slot != null and slot.item_id == item_id:
			count += slot.stack_size
	return count

## Get all items in inventory (excluding null slots)
func get_all_items() -> Array[InventoryItem]:
	var items: Array[InventoryItem] = []
	for slot in slots:
		if slot != null:
			items.append(slot)
	return items

## Get a specific slot's item
func get_slot_item(slot_index: int) -> InventoryItem:
	if slot_index >= 0 and slot_index < slots.size():
		return slots[slot_index]
	return null

## Get total number of occupied slots
func get_used_slots_count() -> int:
	var count := 0
	for slot in slots:
		if slot != null:
			count += 1
	return count

## Check if inventory is full
func is_full() -> bool:
	return get_used_slots_count() >= MAX_SLOTS

## Clear all items from inventory
func clear_inventory() -> void:
	slots.fill(null)
	inventory_changed.emit()
	print("Inventory cleared")

## Move item between slots
func move_item(from_slot: int, to_slot: int) -> bool:
	if from_slot < 0 or from_slot >= slots.size() or to_slot < 0 or to_slot >= slots.size():
		return false
	
	var from_item = slots[from_slot]
	var to_item = slots[to_slot]
	
	# Swap items
	slots[from_slot] = to_item
	slots[to_slot] = from_item
	
	inventory_changed.emit()
	return true

## Split a stack in two
func split_stack(slot_index: int, amount: int) -> bool:
	if slot_index < 0 or slot_index >= slots.size():
		return false
	
	var source_item = slots[slot_index]
	if source_item == null or source_item.stack_size <= amount:
		return false
	
	# Find empty slot for split
	var empty_slot = -1
	for i in range(slots.size()):
		if slots[i] == null:
			empty_slot = i
			break
	
	if empty_slot == -1:
		return false  # No empty slot
	
	# Create split items
	source_item.stack_size -= amount
	var new_item = source_item.create_copy()
	new_item.stack_size = amount
	slots[empty_slot] = new_item
	
	inventory_changed.emit()
	return true

## Print inventory contents (for debugging)
func print_inventory() -> void:
	print("INVENTORY")
	print("Used slots: ", get_used_slots_count(), "/", MAX_SLOTS)
	for i in range(slots.size()):
		if slots[i] != null:
			print("[", i, "] ", slots[i].item_name, " x", slots[i].stack_size, " (", slots[i].item_id, ")")
	print("===============")
