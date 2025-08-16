extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D

# Movement settings
var speed = 100.0
var acceleration = 400.0
var friction = 0.85

# Input handling
var input_vector = Vector2.ZERO
var last_direction = Vector2.RIGHT

func _ready():
	# Make sure the character starts with idle animation
	if animated_sprite:
		animated_sprite.play("Idle")

func _physics_process(delta):
	# Get input direction
	handle_input()
	
	# Apply movement
	apply_movement(delta)
	
	# Update animations
	update_animations()
	
	# Move the character
	move_and_slide()

func handle_input():
	# Get input for all four directions
	input_vector = Vector2.ZERO
	
	if Input.is_action_pressed("ui_right"):
		input_vector.x += 1
	if Input.is_action_pressed("ui_left"):
		input_vector.x -= 1
	if Input.is_action_pressed("ui_down"):
		input_vector.y += 1
	if Input.is_action_pressed("ui_up"):
		input_vector.y -= 1
	
	# Normalize diagonal movement to prevent faster diagonal speed
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
		last_direction = input_vector

func apply_movement(delta):
	if input_vector != Vector2.ZERO:
		# Accelerate towards input direction
		velocity = velocity.move_toward(input_vector * speed, acceleration * delta)
	else:
		# Apply friction when no input
		velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
		velocity *= friction

func update_animations():
	if not animated_sprite:
		return
	
	# Determine which animation to play
	if input_vector != Vector2.ZERO:
		# Moving - choose animation based on direction
		var current_animation = get_direction_animation(input_vector)
		if animated_sprite.animation != current_animation:
			animated_sprite.play(current_animation)
		
		# Flip sprite based on horizontal direction
		if input_vector.x != 0:
			animated_sprite.flip_h = input_vector.x < 0
	else:
		# Not moving - play directional idle based on last movement
		var idle_animation = get_directional_idle_animation()
		if animated_sprite.animation != idle_animation:
			animated_sprite.play(idle_animation)

func get_direction_animation(direction: Vector2) -> String:
	# Determine the primary direction for animation
	var abs_x = abs(direction.x)
	var abs_y = abs(direction.y)
	
	# If moving more horizontally than vertically
	if abs_x > abs_y:
		return "Walk-LR"
	# If moving more vertically than horizontally
	elif abs_y > abs_x:
		if direction.y > 0:
			return "Walk-D"  # Walking down
		else:
			return "Walk-U"  # Walking up
	# Diagonal movement - prioritize the stronger direction
	else:
		if abs_x > abs_y:
			return "Walk-LR"
		elif direction.y > 0:
			return "Walk-D"
		else:
			return "Walk-U"

func get_directional_idle_animation() -> String:
	# Return the appropriate idle animation based on last movement direction
	var abs_x = abs(last_direction.x)
	var abs_y = abs(last_direction.y)
	
	# If last movement was more horizontal than vertical
	if abs_x > abs_y:
		return "Idle"  # Use regular idle for left/right
	# If last movement was more vertical than horizontal
	elif abs_y > abs_x:
		if last_direction.y > 0:
			return "Idle-D"  # Idle facing down
		else:
			return "Idle-U"  # Idle facing up
	# For diagonal movement, prioritize the stronger direction
	else:
		if abs_x > abs_y:
			return "Idle"
		elif last_direction.y > 0:
			return "Idle-D"
		else:
			return "Idle-U"

# Optional: Add these functions for external control
func move_towards(direction: Vector2):
	input_vector = direction.normalized()

func stop_moving():
	input_vector = Vector2.ZERO

func set_speed(new_speed: float):
	speed = new_speed

func get_current_direction() -> Vector2:
	return last_direction
