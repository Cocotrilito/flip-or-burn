extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var hits := 0
var stomped_this_round := false

func _ready():
	while hits > 3:
		stomped_this_round = false
		animation_player.play("hand_slam")
		await animation_player.animation_finished
		
	$Hand.hide()
	print("test 1 aqui aquiaqui")

func 
