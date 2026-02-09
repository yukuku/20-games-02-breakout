extends CharacterBody2D

signal ai_toggled(enabled: bool)

@export var speed: float = 500.0
@onready var original_y = position.y

var ai_enabled := false
var ball: CharacterBody2D
var last_launch_hit_brick := true  # Start true so first launch just catches

const WALL_LEFT := 20.0
const WALL_RIGHT := 780.0
const PADDLE_Y := 536.0
const CEILING_Y := 10.0

func _ready() -> void:
	ball = get_parent().get_node("Ball")

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_ai"):
		ai_enabled = !ai_enabled
		ai_toggled.emit(ai_enabled)

	if ai_enabled:
		_ai_move(delta)
	else:
		_player_move(delta)

	position.x = clamp(position.x, 60, 740)
	position.y = original_y

func _player_move(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed
	move_and_slide()

func _ai_move(delta: float) -> void:
	var intercept_x := _predict_ball_x()
	var time_to_impact := _get_time_to_impact()

	if last_launch_hit_brick:
		# Last launch hit a brick - just catch cleanly
		_move_to_catch(intercept_x)
	else:
		# Last launch missed all bricks - do offensive targeting
		_move_offensive(intercept_x, time_to_impact)

func on_ball_hit_paddle() -> void:
	# Called when ball bounces off paddle - reset tracking for new launch
	last_launch_hit_brick = false

func on_brick_destroyed() -> void:
	# Called when a brick is destroyed - mark this launch as successful
	last_launch_hit_brick = true

func _move_to_catch(intercept_x: float) -> void:
	# Simply move to intercept position
	var diff: float = intercept_x - position.x

	if absf(diff) < 5:
		velocity.x = 0
	else:
		velocity.x = sign(diff) * speed

	move_and_slide()

func _move_offensive(intercept_x: float, time_to_impact: float) -> void:
	var target_brick := _find_best_target_brick(intercept_x)

	# Determine desired swing direction based on target brick
	var desired_swing := 0.0
	if target_brick != null:
		desired_swing = sign(target_brick.position.x - intercept_x)

	# Strategy: Position ourselves, then swing toward target at impact
	var target_x := intercept_x

	if time_to_impact > 0 and time_to_impact < 2.0:
		# Ball is coming down - prepare to swing
		var dist_to_intercept: float = absf(position.x - intercept_x)

		if time_to_impact < 0.15:
			# Impact imminent! Swing hard toward target
			if target_brick != null:
				velocity.x = desired_swing * speed
			else:
				velocity.x = 0
			move_and_slide()
			return
		elif time_to_impact < 0.4:
			# Close to impact - start swinging in target direction
			# But first make sure we're in position
			if dist_to_intercept > 30:
				# Still need to get in position
				velocity.x = sign(intercept_x - position.x) * speed
			else:
				# In position - start the swing
				# Move opposite first to build up swing momentum
				if dist_to_intercept < 15:
					velocity.x = -desired_swing * speed * 0.5
				else:
					velocity.x = sign(intercept_x - position.x) * speed
			move_and_slide()
			return
		else:
			# More time - position ourselves offset from intercept
			# so we can swing through the ball
			var offset := -desired_swing * 25.0
			target_x = intercept_x + offset

	# Default movement toward target position
	var diff: float = target_x - position.x

	if absf(diff) < 5:
		velocity.x = 0
	else:
		velocity.x = sign(diff) * speed

	move_and_slide()

func _get_time_to_impact() -> float:
	if ball == null:
		return 999.0

	# Only calculate if ball is moving down
	if ball.dir.y <= 0:
		return 999.0

	var dist_y: float = PADDLE_Y - ball.position.y
	var ball_speed_y: float = ball.dir.y * ball.speed * ball.mul

	if ball_speed_y <= 0:
		return 999.0

	return dist_y / ball_speed_y

func _find_best_target_brick(intercept_x: float) -> Node2D:
	var bricks := get_tree().get_nodes_in_group("bata")
	if bricks.is_empty():
		return null

	var best_brick: Node2D = null
	var best_score := -999999.0

	for brick in bricks:
		# Score based on: lower is better (higher Y), closer to intercept is better
		var y_score: float = brick.position.y * 2.0  # Prioritize lower bricks (higher Y)
		var x_dist: float = absf(brick.position.x - intercept_x)
		var x_score: float = -x_dist * 0.5  # Prefer bricks we can actually reach

		# Bonus for bricks that are somewhat off-center (easier to aim at)
		var angle_score: float = 0.0
		if x_dist > 50 and x_dist < 300:
			angle_score = 20.0

		var total_score: float = y_score + x_score + angle_score

		if total_score > best_score:
			best_score = total_score
			best_brick = brick

	return best_brick

func _predict_ball_x() -> float:
	if ball == null:
		return position.x

	var ball_pos := ball.position
	var ball_dir: Vector2 = ball.dir

	return _predict_with_bounces(ball_pos, ball_dir)

func _predict_with_bounces(start_pos: Vector2, direction: Vector2) -> float:
	var pos := start_pos
	var dir := direction.normalized()
	var max_iterations := 50
	var iteration := 0

	while iteration < max_iterations:
		iteration += 1

		# If moving up, simulate until it starts coming down
		if dir.y < 0:
			# Calculate distance to ceiling (y = 10)
			var dist_to_ceiling := (CEILING_Y - pos.y) / dir.y
			var hit_x := pos.x + dir.x * dist_to_ceiling

			# Check wall bounces on the way up
			if hit_x < WALL_LEFT:
				var dist_to_wall := (WALL_LEFT - pos.x) / dir.x
				pos = Vector2(WALL_LEFT, pos.y + dir.y * dist_to_wall)
				dir.x = -dir.x
				continue
			elif hit_x > WALL_RIGHT:
				var dist_to_wall := (WALL_RIGHT - pos.x) / dir.x
				pos = Vector2(WALL_RIGHT, pos.y + dir.y * dist_to_wall)
				dir.x = -dir.x
				continue

			# Bounce off ceiling
			pos = Vector2(hit_x, CEILING_Y)
			dir.y = -dir.y
			continue

		# Moving down - calculate intercept at paddle level
		var dist_to_paddle := (PADDLE_Y - pos.y) / dir.y
		var intercept_x := pos.x + dir.x * dist_to_paddle

		# Check wall bounces on the way down
		if intercept_x < WALL_LEFT:
			var dist_to_wall := (WALL_LEFT - pos.x) / dir.x
			if dist_to_wall > 0 and pos.y + dir.y * dist_to_wall < PADDLE_Y:
				pos = Vector2(WALL_LEFT, pos.y + dir.y * dist_to_wall)
				dir.x = -dir.x
				continue
		elif intercept_x > WALL_RIGHT:
			var dist_to_wall := (WALL_RIGHT - pos.x) / dir.x
			if dist_to_wall > 0 and pos.y + dir.y * dist_to_wall < PADDLE_Y:
				pos = Vector2(WALL_RIGHT, pos.y + dir.y * dist_to_wall)
				dir.x = -dir.x
				continue

		# No more bounces needed, return intercept point
		return clamp(intercept_x, WALL_LEFT, WALL_RIGHT)

	# Fallback
	return pos.x
