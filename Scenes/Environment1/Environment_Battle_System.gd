extends Node2D

# Player reference - will be found automatically
@onready var player = $Player
var battle_timer = null

# Battle system settings
var battle_chance = 0.01  # 1% chance per second (adjust as needed)
var min_battle_interval = 10.0  # Minimum seconds between battles
var max_battle_interval = 60.0  # Maximum seconds between battles

# Battle state
var is_in_battle = false

# Battle scene path
var battle_scene_path = "res://Scenes/BattleScene/battle_scene.tscn"

func _ready():	
	# Create the battle timer automatically
	create_battle_timer()
	
	# Start the battle timer
	start_battle_timer()
	
	# Connect to player movement to track position
	if player:
		player.connect("tree_exiting", Callable(self, "_on_player_exiting"))
	
	# Check if we're returning from battle and restore position
	# Wait a frame to ensure player is fully ready
	await get_tree().process_frame
	if PlayerPositionManager.is_returning_from_battle():
		restore_player_position()

func restore_player_position():
	# Wait a frame for the player to be ready
	await get_tree().process_frame
	
	print("Checking if we should restore player position...")
	print("PlayerPositionManager.is_returning_from_battle(): ", PlayerPositionManager.is_returning_from_battle())
	print("PlayerPositionManager.player_position: ", PlayerPositionManager.player_position)
	
	if player and PlayerPositionManager.is_returning_from_battle():
		var saved_data = PlayerPositionManager.get_player_data()
		print("Restoring player to position: ", saved_data.position)
		print("Restoring direction: ", saved_data.direction)
		
		player.global_position = saved_data.position
		
		# Restore animation based on facing direction
		if player.has_node("AnimatedSprite2D"):
			var animated_sprite = player.get_node("AnimatedSprite2D")
			var idle_animation = get_directional_idle_animation(saved_data.direction)
			animated_sprite.play(idle_animation)
			print("Animation restored to: ", idle_animation, " based on direction: ", saved_data.direction)
		
		print("Player position restored to: ", saved_data.position)
		# Clear the saved data
		PlayerPositionManager.player_position = Vector2.ZERO
		PlayerPositionManager.player_facing_direction = Vector2.ZERO
	else:
		print("Not restoring position - player: ", player, " returning from battle: ", PlayerPositionManager.is_returning_from_battle())

func create_battle_timer():
	# Create a timer node for battle triggering
	battle_timer = Timer.new()
	battle_timer.name = "BattleTimer"
	battle_timer.one_shot = true
	battle_timer.autostart = false
	battle_timer.timeout.connect(_on_battle_timer_timeout)
	add_child(battle_timer)
	print("Battle timer created automatically")

func start_battle_timer():
	# Set a random time for the next battle
	var random_time = randf_range(min_battle_interval, max_battle_interval)
	battle_timer.wait_time = random_time
	battle_timer.start()

func _on_battle_timer_timeout():
	if is_in_battle:
		return
	
	# Check if battle should trigger (random chance)
	if randf() < battle_chance:
		trigger_battle()
	else:
		# Restart timer for next check
		start_battle_timer()

func trigger_battle():
	if is_in_battle:
		return
	
	is_in_battle = true
	
	# Store current player position and direction in global manager
	if player:
		var current_direction = Vector2.ZERO
		if player.has_node("AnimatedSprite2D"):
			var animated_sprite = player.get_node("AnimatedSprite2D")
			# Get direction from the last movement or current animation
			current_direction = get_player_facing_direction(animated_sprite)
		
		print("Saving player position: ", player.global_position, " direction: ", current_direction)
		PlayerPositionManager.save_player_data(player.global_position, current_direction)
		print("Battle triggered! Position saved: ", player.global_position)
	
	# Change to battle scene
	get_tree().change_scene_to_file(battle_scene_path)

func return_from_battle():
	is_in_battle = false
	
	# Restart battle timer
	start_battle_timer()

func _on_player_exiting():
	# Player is leaving the scene
	pass

# Call this function from battle_scene when battle ends
func _on_battle_ended():
	return_from_battle()

# Optional: Manual battle trigger for testing
func _input(event):
	if event.is_action_pressed("ui_accept") and Input.is_key_pressed(KEY_SHIFT):
		# Shift + Space to manually trigger battle (for testing)
		trigger_battle()

# Helper function to get player's facing direction
func get_player_facing_direction(animated_sprite: AnimatedSprite2D) -> Vector2:
	# Check if player has a movement script to get last direction
	if player.has_method("get_last_direction"):
		return player.get_last_direction()
	
	# Fallback: try to determine direction from current animation
	var current_anim = animated_sprite.animation
	if current_anim == "Walk-U" or current_anim == "Idle-U":
		return Vector2(0, -1)  # Up
	elif current_anim == "Walk-D" or current_anim == "Idle-D":
		return Vector2(0, 1)   # Down
	elif current_anim == "Walk-LR" or current_anim == "Idle":
		# Check if sprite is flipped for left/right
		if animated_sprite.flip_h:
			return Vector2(-1, 0)  # Left
		else:
			return Vector2(1, 0)   # Right
	else:
		return Vector2(1, 0)  # Default to right

# Helper function to get appropriate idle animation based on direction
func get_directional_idle_animation(direction: Vector2) -> String:
	var abs_x = abs(direction.x)
	var abs_y = abs(direction.y)
	
	if abs_x > abs_y:
		# Horizontal movement
		return "Idle"
	elif abs_y > abs_x:
		# Vertical movement
		if direction.y > 0:
			return "Idle-D"  # Down
		else:
			return "Idle-U"  # Up
	else:
		# Diagonal or no movement, default to right
		return "Idle"
