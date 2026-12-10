extends StaticBody2D

@export var sink_time := 2.0
var standing_time := 0.0

func _physics_process(delta):
	for body in $FootSensor.get_overlapping_bodies():
		if body.is_in_group("Player") and body.is_on_floor():
			standing_time += delta
			$Sprite2D.modulate = Color.WHITE.lerp(Color(0.456, 0.319, 0.077, 1.0), standing_time / sink_time)
			if standing_time >= sink_time:
				sink()
			return
	standing_time = 0.0
	$Sprite2D.modulate = Color.WHITE
			
func sink():
	set_physics_process(false)
	$Sprite2D.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	
	await get_tree().create_timer(2.0).timeout
	
	standing_time = 0.0
	$Sprite.modulate = Color.WHITE
	$Sprite2D.show()
	$CollisionShape2D.set_deferred("disabled", false)
	set_physics_process(true)
	
	
	
	
	
	
