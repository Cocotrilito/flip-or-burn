extends Node2D

var triggered := false
@export var warning_time = 0.4
@onready var warning_shadow: Sprite2D = $WarningShadow


func _on_hit_box_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")


func _on_trigger_body_entered(body):
	if triggered or not body.is_in_group("Player"):
		return
	triggered = true
	warning_shadow.show()
	await get_tree().create_timer(warning_time).timeout
	warning_shadow.hide()
	$AnimationPlayer.play("Falling_Knife")
		
		
func start_attack(player: Node2D):
	_on_trigger_body_entered(player)
