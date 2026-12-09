extends StaticBody2D

@export var break_time := 1.2
var standing_time := 0.0

func _physics_process(delta):
	for body in $FootSensor.get_overlapping_bodies():
		if body is CharacterBody2D and body.is_in_group("Player") and body.is_on_floor():
			standing_time += delta
			$Sprite2D.modulate = Color.WHITE.lerp(Color(0.45, 0.75, 1.0), standing_time / break_time)
			if standing_time >= break_time:
				queue_free()
			return
	standing_time = 0.0
	$Sprite2D.modulate = Color.WHITE
		
