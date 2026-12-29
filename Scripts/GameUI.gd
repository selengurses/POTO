extends Control

@onready var score_texture = %Score/ScoreTexture
@onready var score_label = %Score/ScoreLabel
@onready var key_label = get_node_or_null("KeyCounter/ScoreLabel")

func _process(_delta):
	# Set the score label text to the score variable in game maanger script
	score_label.text = "x %d" % GameManager.score
	var player = get_tree().get_first_node_in_group("Player")
	if player:
		if key_label:
			key_label.text = "1/1" if player.has_key else "0/1"
