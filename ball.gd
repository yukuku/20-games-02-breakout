extends CharacterBody2D

signal hilang

@export var speed: float = 300.0
var mul: float = 1.0
var dir := Vector2(1, -1).normalized()

func _ready() -> void:
	reset()
	
func reset() -> void:
	position = Vector2(400, 500)
	dir = Vector2(randf_range(-0.4, 0.4), -1).normalized()
	mul = 1.0

func _physics_process(delta: float) -> void:
	velocity = dir * speed * mul
	var collision := move_and_collide(velocity * delta)
	
	if collision:
		var collider := collision.get_collider()
		
		if collider.is_in_group("bata"):
			collider.queue_free()
			get_parent().bata_ancur()
			
		dir = dir.bounce(collision.get_normal())
		
		if collider.is_in_group("paddle") and collider is CharacterBody2D:
			dir.x += randf_range(-0.07, 0.07)
			dir = dir.normalized()
			
			# efek gerakan paddle
			var paddle_goyang = collider.velocity.normalized()
			dir.x += paddle_goyang.x * 0.6
			dir = dir.normalized()

			# notify paddle for AI tracking
			collider.on_ball_hit_paddle()
			
		if abs(dir.y) < 0.1: # jgn terlalu horizontal
			if dir.y < 0.0:
				dir.y -= 0.1
			else:
				dir.y += 0.1
			dir = dir.normalized()
				
			
	if position.y > 620:
		hilang.emit()
		reset()

func cepetin(a: float) -> void:
	mul += a
	
