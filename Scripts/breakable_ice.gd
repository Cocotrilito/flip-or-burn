extends StaticBody2D

@export var break_time := 1.0
var standing_time := 0.0

func _physics_process(delta):
	for body in $FootSensor.get_overlapping_bodies():
		if body is CharacterBody2D and body.is_in_group("Player") and body.is_on_floor():
			standing_time += delta
			
			if standing_time >= break_time:
				breakIce()
			elif standing_time >= break_time * 0.70:
				$Sprite2D.frame = 2
			elif standing_time >= break_time * 0.35:
				$Sprite2D.frame = 1
			return
	standing_time = 0.0
	$Sprite2D.modulate = Color.WHITE
	$Sprite2D.frame = 0
		
		
		
func breakIce():
	set_physics_process(false)
	$Sprite2D.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	
	await get_tree().create_timer(5.0).timeout
	
	standing_time = 0.0
	$Sprite2D.modulate = Color.WHITE
	$Sprite2D.frame = 0
	$Sprite2D.show()
	$CollisionShape2D.set_deferred("disabled", false)
	set_physics_process(true)
