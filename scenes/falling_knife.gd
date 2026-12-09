extends Node2D

var triggered := false

func _on_hit_box_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")


func _on_trigger_body_entered(body):
	if triggered or not body.is_in_group("Player"):
		return
	triggered = true
	$AnimationPlayer.play("Falling_Knife")
		
