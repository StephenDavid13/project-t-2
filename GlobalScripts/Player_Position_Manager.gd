extends Node

# Global variables to persist across scenes
var player_position = Vector2.ZERO
var player_facing_direction = Vector2.ZERO
var is_in_battle = false

# Function to save player data before battle
func save_player_data(pos: Vector2, direction: Vector2):
	player_position = pos
	player_facing_direction = direction
	is_in_battle = true
	print("Player position saved: ", pos, " Direction: ", direction)

# Function to get saved player data
func get_player_data() -> Dictionary:
	return {
		"position": player_position,
		"direction": player_facing_direction
	}

# Function to mark battle as ended
func end_battle():
	is_in_battle = false
	print("Battle ended, position ready for restoration")

# Function to check if we're returning from battle
func is_returning_from_battle() -> bool:
	return !is_in_battle and player_position != Vector2.ZERO
