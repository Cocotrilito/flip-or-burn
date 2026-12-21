extends Node2D

@onready var hand: Node2D =  $Hand
@onready var grab_area: Area2D = $Hand/GrabArea




var chase_started := false
var hand_moving := false

func _ready():
	hand.hide()
	grab_area.monitoring = false
func _on_area_2d_body_entered(body):
	
	
	if chase_started or not body.is_in_group("Player"):
		return
	
	chase_started = true
	hand.modulate.a = 0.0
	hand.show()
	
	var entrance := create_tween()
	entrance.tween_property(hand, "modulate:a", 1.0, 0.3)
	entrance.tween_interval(0.3)
	await entrance.finished
	
	grab_area.set_deferred("monitoring", true)
	hand_moving = true
	
	
func _physics_process(delta):
	if hand_moving:
		hand.position.x += 250.0 * delta


func _on_grab_area_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")
		
