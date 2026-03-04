extends CharacterBody2D
class_name Player

# Reference to inventory singleton
var _inventory: Node = null

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const MAX_JUMPS = 2
const DOUBLE_JUMP_DELAY = 0.2

# Fishing spot X-coordinate range (world coordinates)
const FISHING_X_MIN: float = 980.0
const FISHING_X_MAX: float = 1030.0

# Fishing system references
var fishing_data: FishingData = null
var fish_cooldown_timer := 0.0
var is_fishing := false  # true when bobber is cast and waiting to catch
var current_bobber: Node2D = null
var fish_timer := 0.0  # How long the bobber has been out
var can_catch := false  # true when fish is ready to be caught (after hold_time)

# NEW: Reaction window (difficulty)
var catch_window := 0.0          # how long since the bite started
var catch_time_limit := 0.0      # how long the player has to react (random 1-4s)

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var jumps_left := MAX_JUMPS
var jump_timer := 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var game_manager: Node = get_node("/root/Game/GameManager")
@onready var fish_reel_sound: AudioStreamPlayer = $FishSoundPlayer
@onready var fish_collect_sound: AudioStreamPlayer = $fish_collect
@onready var fishing_indicator: Sprite2D = $FishingIndicator

# Timer for clearing fishing messages
var fishing_message_timer := 0.0
var fishing_message_label: Label = null

func _ready() -> void:
	randomize()

	# Initialize inventory reference from scene tree
	_inventory = get_tree().root.get_node("Game/Inventory")
	if _inventory == null or not _inventory is InventoryManager:
		# Fallback: search for InventoryManager
		var game = get_tree().root.get_node("Game")
		if game != null:
			for child in game.get_children():
				if child is InventoryManager:
					_inventory = child
					break

	# Initialize fishing data
	fishing_data = FishingData.new()
	add_child(fishing_data)
	print("Fishing system initialized! Rod: ", fishing_data.get_current_rod().rod_name)

	# Get fishing message label reference
	fishing_message_label = get_tree().root.get_node("Game/UILayer/FishingMessageLabel")

	# Ensure indicator starts hidden
	hide_fishing_indicator()

func _physics_process(delta):
	# Update message timer
	if fishing_message_timer > 0:
		fishing_message_timer -= delta
		if fishing_message_timer <= 0 and fishing_message_label != null:
			fishing_message_label.text = ""

	# Countdown timer
	if jump_timer > 0:
		jump_timer -= delta

	# Reset jumps when touching floor
	if is_on_floor():
		jumps_left = MAX_JUMPS
	else:
		velocity.y += gravity * delta

	# Handle jump
	if Input.is_action_just_pressed("jump") and jumps_left > 0 and jump_timer <= 0:
		AudioController.play_jump()
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1
		jump_timer = DOUBLE_JUMP_DELAY

	# Get movement direction
	var direction = Input.get_axis("move_left", "move_right")

	# Flip sprite
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

	# Animations
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	else:
		animated_sprite.play("jump")

	# Movement
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# Fishing mechanic - press F to fish
	handle_fishing(delta)

func handle_fishing(delta: float) -> void:
	if fishing_data == null:
		return

	var current_rod = fishing_data.get_current_rod()
	if current_rod == null:
		return

	# Update cooldown timer
	if fish_cooldown_timer > 0:
		fish_cooldown_timer -= delta

	# Update fish timer while bobber is out
	if is_fishing and current_bobber != null:
		fish_timer += delta

		# Check if fish is ready to be caught (bite starts)
		if fish_timer >= current_rod.hold_time_required and not can_catch:
			can_catch = true

			# NEW: random reaction window (harder fishing)
			catch_time_limit = randf_range(1.0, 4.0)
			catch_window = 0.0

			show_fishing_message("Fish is biting! Right-click quickly!")
			show_fishing_indicator()
			print("Fish is biting! Reaction window: %.2fs" % catch_time_limit)

		# NEW: if fish is biting, timer counts down; if too slow, fish escapes
		if can_catch:
			catch_window += delta
			if catch_window >= catch_time_limit:
				# Fish escaped
				remove_bobber()
				is_fishing = false
				fish_timer = 0.0
				can_catch = false
				catch_window = 0.0
				catch_time_limit = 0.0
				hide_fishing_indicator()
				show_fishing_message("The fish escaped!")
				print("Fish escaped!")

	# Check if player is standing still on floor and facing right
	var is_stationary: bool = velocity.x == 0 and velocity.y == 0
	var is_facing_right: bool = not animated_sprite.flip_h  # flip_h = false means facing right
	var can_fish: bool = is_stationary and is_on_floor() and is_on_fishing_tile() and is_facing_right

	# LEFT CLICK: Cast bobber (only starts fishing, doesn't catch)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not is_fishing and can_fish and fish_cooldown_timer <= 0:
		AudioController.play_fish_casting()
		is_fishing = true
		fish_timer = 0.0
		can_catch = false
		catch_window = 0.0
		catch_time_limit = 0.0
		spawn_bobber()
		show_fishing_message("Hold left-click! Wait for fish...")
		print("Bobber cast! Hold left-click to keep fishing...")

	# While fishing: MUST keep holding left click or fishing cancels
	if is_fishing:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			# Player released left click - cancel fishing
			remove_bobber()
			is_fishing = false
			fish_timer = 0.0
			can_catch = false
			catch_window = 0.0
			catch_time_limit = 0.0
			show_fishing_message("")
			hide_fishing_indicator()
			print("Fishing cancelled - released left click")
		elif not can_fish:
			# Player moved or jumped - cancel fishing
			remove_bobber()
			is_fishing = false
			fish_timer = 0.0
			can_catch = false
			catch_window = 0.0
			catch_time_limit = 0.0
			hide_fishing_indicator()
			show_fishing_message("")
			print("Fishing cancelled - moved/jumped")

	# RIGHT CLICK: Catch fish (only works while holding left click and fish is biting)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and is_fishing and current_bobber != null:
		if can_catch and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			# Fish caught!
			reward_fishing(current_rod)
			remove_bobber()
			is_fishing = false
			fish_timer = 0.0
			can_catch = false
			catch_window = 0.0
			catch_time_limit = 0.0
			fish_cooldown_timer = current_rod.cooldown_time
			show_fishing_message("Fish caught!")
			hide_fishing_indicator()
			print("Fish caught! Cooldown: %.1f seconds" % current_rod.cooldown_time)
		elif is_fishing and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			# Too early - show how long to wait
			var time_left = current_rod.hold_time_required - fish_timer
			show_fishing_message("Wait for fish... (%.1fs)" % time_left)
			print("Fish is not biting yet! Hold for %.1f more seconds..." % time_left)

func is_on_fishing_tile() -> bool:
	# Check if player's X position is within fishing zone
	return position.x >= FISHING_X_MIN and position.x <= FISHING_X_MAX

func reward_fishing(rod: FishingRod) -> void:
	AudioController.play_fish_collect()
	var fish = rod.get_random_fish()

	if fish == null:
		print("No fish available!")
		return

	# Calculate XP reward with rod multiplier
	var base_xp = fish.get_random_xp()
	var xp_reward = int(base_xp * rod.xp_multiplier)

	game_manager.add_xp(xp_reward)
	print("Caught a ", fish.fish_name, "! Got ", xp_reward, " XP! (", fish.description, ")")

	# Add fish to inventory
	_add_fish_to_inventory(fish)

func _add_fish_to_inventory(fish: FishType) -> void:
	# Create inventory item from fish
	var item = InventoryItem.new()
	item.item_id = fish.fish_name.to_lower().replace(" ", "_")
	item.item_name = fish.fish_name
	item.item_type = "fish"
	item.description = fish.description
	item.value = fish.max_xp * 2  # Value based on XP
	item.stack_size = 1
	item.max_stack = 99
	item.rarity = _get_fish_rarity(fish.rarity_weight)

	if _inventory != null:
		_inventory.add_item(item, 1)
		print("Fish added to inventory. Total items: ", _inventory.get_all_items().size())
		# Force update game manager UI
		if game_manager != null and game_manager.has_method("update_ui"):
			game_manager.update_ui()
	else:
		print("ERROR: _inventory is null!")

func _get_fish_rarity(rarity_weight: int) -> int:
	# Convert rarity weight to rarity level
	# Lower weight = higher rarity
	if rarity_weight <= 1:
		return 5  # Legendary
	elif rarity_weight <= 3:
		return 4  # Epic
	elif rarity_weight <= 10:
		return 3  # Rare
	elif rarity_weight <= 30:
		return 2  # Uncommon
	else:
		return 1  # Common

func spawn_bobber() -> void:
	# Remove existing bobber if any
	if current_bobber != null:
		current_bobber.queue_free()

	# Create new bobber
	var bobber_scene = preload("res://scenes/bobber2.tscn")
	current_bobber = bobber_scene.instantiate()

	# Position bobber at fixed location (66, 6) - center of the tile
	current_bobber.position = Vector2(66, 6)

	# Set z_index to ensure visibility (above tiles)
	current_bobber.z_index = 100  # Higher z-index to ensure visibility

	# Add to scene (add to Game node) - make sure it renders above everything
	get_tree().root.get_node("Game").add_child(current_bobber)

	# Force the node to be visible
	current_bobber.visible = true

	print("Bobber spawned at: ", current_bobber.position, " visible: ", current_bobber.visible)

func remove_bobber() -> void:
	if current_bobber != null:
		current_bobber.queue_free()
		current_bobber = null

func show_fishing_message(message: String) -> void:
	if fishing_message_label != null:
		fishing_message_label.text = message
		fishing_message_timer = 3.0  # Show message for 3 seconds

func show_fishing_indicator() -> void:
	if fishing_indicator != null:
		fishing_indicator.visible = true
		# Position above player (local position because it's a child)
		fishing_indicator.position = Vector2(0, -30)

func hide_fishing_indicator() -> void:
	if fishing_indicator != null:
		fishing_indicator.visible = false
