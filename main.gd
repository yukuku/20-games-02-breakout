extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var paddle: CharacterBody2D = $Paddle
@onready var label_score: Label = $UI/HBoxContainer/LabelScore
@onready var label_lives: Label = $UI/HBoxContainer/LabelLives
@onready var label_ai: Label = $UI/HBoxContainer/LabelAI
@onready var label_mati: Label = $UI/LabelMati

var bata_scene = preload("res://bata.tscn")
var score: int = 0
var lives: int = 3
const BATA_ROWS = 8
const BATA_COLUMNS = 10

var colors := [
	Color.BLANCHED_ALMOND, Color.AQUAMARINE,
	Color.FUCHSIA, Color.LIGHT_PINK,
	Color.PALE_TURQUOISE, Color.BLUE,
	Color.CORNFLOWER_BLUE, Color.INDIGO,
]

func _ready() -> void:
	label_mati.hide()
	hujan_bata()
	update_ui()

func hujan_bata():
	for r in range(BATA_ROWS):
		for c in range(BATA_COLUMNS):
			var bata := bata_scene.instantiate()
			var x := 45 + c * (40 + 40)
			var y := 50 + r * (12 + 6)
			bata.position = Vector2(x, y)
			bata.get_node("ColorRect").color = colors[r]
			add_child(bata)

func bata_ancur() -> void:
	score += 1
	ball.cepetin(0.02)
	paddle.on_brick_destroyed()
	update_ui()
	
	if score == BATA_COLUMNS * BATA_ROWS:
		label_mati.text = "Hore!!!"
		label_mati.show()
		ball.set_physics_process(false)

func _on_ball_hilang() -> void:
	lives -= 1
	update_ui()
	if lives <= 0:
		label_mati.text = "kalah..."
		label_mati.show()
		ball.set_physics_process(false)
		
func update_ui() -> void:
	label_score.text = "Score: %d" % score
	label_lives.text = "Lives: %d" % lives

func _on_paddle_ai_toggled(enabled: bool) -> void:
	if enabled:
		label_ai.text = "[Space] Licik: ON"
		label_ai.modulate = Color.CYAN
	else:
		label_ai.text = "[Space] Licik: OFF"
		label_ai.modulate = Color.WHITE
