extends CharacterBody2D

var triggered := false
var attacking := false

func _physics_process(delta):
	velocity.y += 2000.0 * delta
	move_and_slide()
	
	if is_on_floor():
		velocity.x = 0.0
		if attacking:
			$Sprite2D.frame = 1
			attacking = false


func _on_trigger_body_entered(body):
	if triggered or not body.is_in_group("Player"):
		return
	triggered = true
	var direction := 1.0 if body.global_position.x >= global_position.x else -1.0
	
	$Sprite2D.scale.y *= 0.75
	await get_tree().create_timer(0.4).timeout
	$Sprite2D.scale.y /= 0.75
	
	attacking = true
	velocity = Vector2(350.0 * direction, -650.0)




func _on_hit_box_body_entered(body):
	if body.is_in_group("Player") and attacking:
		get_tree().call_deferred("reload_current_scene")
		
