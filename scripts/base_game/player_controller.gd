extends CharacterBody2D

# Movement settings
@export var speed = 500.0
@export var acceleration = 2000.0
@export var deceleration = 1500.0

# Dash settings
@export var dash_distance = 200.0
@export var dash_duration = 0.1
@export var dash_cooldown = 0.6
@export var dash_windup_duration = 0.15
@export var dash_slowmo_scale = 0.2

# Sprite references
@export var head_sprite: AnimatedSprite2D
@export var torso_sprite: AnimatedSprite2D

# Dash state
var is_dashing = false
var is_dash_windup = false
var can_dash = true
var dash_timer = 0.0
var windup_timer = 0.0
var cooldown_timer = 0.0
var dash_direction = Vector2.ZERO

func _physics_process(delta):
	# Update dash cooldown
	if cooldown_timer > 0:
		cooldown_timer -= delta
		if cooldown_timer <= 0:
			can_dash = true
	
	# Handle dash windup
	if is_dash_windup:
		windup_timer -= delta
		if windup_timer <= 0:
			start_dash()
		return
	
	# Handle active dash
	if is_dashing:
		dash_timer -= delta
		
		if dash_timer <= 0:
			end_dash()
		elif get_slide_collision_count() > 0:
			velocity = Vector2.ZERO
			is_dashing = false
		
		move_and_slide()
		return
	
	# Try to start dash
	if Input.is_action_just_pressed("player_dash") and can_dash:
		initiate_dash()
		return
	
	# Normal movement
	handle_movement(delta)
	move_and_slide()

func handle_movement(delta):
	var input_dir = Vector2(
		Input.get_axis("player_left", "player_right"),
		Input.get_axis("player_up", "player_down")
	).normalized()
	
	if input_dir.length() > 0:
		velocity = velocity.move_toward(input_dir * speed, acceleration * delta)
		
		if input_dir.x != 0:
			flip_sprites(input_dir.x < 0)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)

func flip_sprites(flip: bool):
	if head_sprite:
		head_sprite.flip_h = flip
	if torso_sprite:
		torso_sprite.flip_h = flip

func initiate_dash():
	var input_dir = Vector2(
		Input.get_axis("player_left", "player_right"),
		Input.get_axis("player_up", "player_down")
	).normalized()
	
	# Determine dash direction
	if input_dir.length() > 0:
		dash_direction = input_dir
		if input_dir.x != 0:
			flip_sprites(input_dir.x < 0)
	else:
		# Default to facing direction
		dash_direction = Vector2.LEFT if (head_sprite and head_sprite.flip_h) else Vector2.RIGHT
	
	# Start windup
	is_dash_windup = true
	can_dash = false
	windup_timer = dash_windup_duration
	cooldown_timer = dash_cooldown
	Engine.time_scale = dash_slowmo_scale

func start_dash():
	is_dash_windup = false
	is_dashing = true
	dash_timer = dash_duration
	velocity = dash_direction * (dash_distance / dash_duration)
	Engine.time_scale = 1.0

func end_dash():
	is_dashing = false
	velocity = dash_direction * speed * 0.3
