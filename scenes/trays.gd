extends Node2D

@onready var hand: Node2D =  $Hand

var chase_started := false
var hand_moving := false

func _ready():
	hand.hide()

func _on_area_2d_body_entered(body):
	if chase_started or not body.is_in_group("Player"):
		return
	
	chase_started = true
	hand.show()
	await get_tree().create_timer(0.5).timeout
	hand_moving = true
	
func _physics_process(delta):
	if hand_moving:
		hand.position.x += 110.0 * delta
