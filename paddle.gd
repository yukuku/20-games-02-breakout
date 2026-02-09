extends CharacterBody2D

@export var speed: float = 500.0
@onready var original_y = position.y

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed
	move_and_slide()

	position.x = clamp(position.x, 60, 740)
	position.y = original_y
