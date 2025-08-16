extends Node2D

# Battle scene settings
var battle_duration = 5.0  # How long the battle lasts (adjust as needed)
var battle_timer = 0.0
var battle_ended = false

# Environment scene path to return to
var environment_scene_path = "res://Scenes/Environment1/environment_1.tscn"

func _ready():
	# Start battle music, show battle UI, etc.
	print("Battle started!")
	
	# Optional: Add a timer node for automatic battle end
	var timer = Timer.new()
	timer.wait_time = battle_duration
	timer.one_shot = true
	timer.timeout.connect(_on_battle_timer_timeout)
	add_child(timer)
	timer.start()

func _process(delta):
	if battle_ended:
		return
	
	battle_timer += delta
	
	# Optional: Add battle logic here
	# Check for player input, enemy AI, etc.

func _on_battle_timer_timeout():
	end_battle()

func end_battle():
	if battle_ended:
		return
	
	battle_ended = true
	print("Battle ended!")
	
	# Notify global manager that battle ended
	PlayerPositionManager.end_battle()
	
	# Return to environment scene
	get_tree().change_scene_to_file(environment_scene_path)

# Call this function when player wins/loses manually
func _on_battle_ended_manual():
	end_battle()

# Optional: Add input handling for testing
func _input(event):
	if event.is_action_pressed("ui_accept"):
		# Space bar to end battle early (for testing)
		end_battle()
	elif event.is_action_pressed("ui_cancel"):
		# Escape to end battle early (for testing)
		end_battle()
