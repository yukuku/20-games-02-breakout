extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var label_score: Label = $UI/HBoxContainer/LabelScore
@onready var label_lives: Label = $UI/HBoxContainer/LabelLives
@onready var label_mati: Label = $UI/LabelMati

var bata_scene = preload("res://bata.tscn")
var score: int = 0
var lives: int = 3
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
	for r in range(8):
		for c in range(10):
			var bata := bata_scene.instantiate()
			var x := 45 + c * (40 + 40)
			var y := 50 + r * (12 + 6)
			bata.position = Vector2(x, y)
			bata.get_node("ColorRect").color = colors[r]
			add_child(bata)

func bata_ancur() -> void:
	score += 1
	ball.cepetin(0.02)
	update_ui()
	
	if get_tree().get_nodes_in_group("bata").size() == 0:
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
		
