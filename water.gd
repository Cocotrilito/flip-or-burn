extends StaticBody2D

@export var sink_time := 2.0
var standing_time := 0.0

@onready var plate: Sprite2D = $Sprite2D


func _physics_process(delta):
	for body in $FootSensor.get_overlapping_bodies():
		if body.is_in_group("Player") and body.is_on_floor():
			standing_time += delta
			
			if standing_time >= sink_time:
				sink()
			elif standing_time >= sink_time * 0.7:
				plate.frame = 2
			elif standing_time >= sink_time * 0.35:
				plate.frame = 1
			return
			
	standing_time = 0.0
	plate.frame = 0
	
			
func sink():
	set_physics_process(false)
	
	$CollisionShape2D.set_deferred("disabled", true)
	
	var start_y := plate.position.y
	var sink_tween := create_tween().set_parallel(true)
	
	sink_tween.tween_property(plate, "position:y", start_y + 18.0, 0.25)
	sink_tween.tween_property(plate, "modulate:a", 0.0, 0.25)
	await sink_tween.finished
	plate.hide()
	
	await get_tree().create_timer(0.2).timeout
	
	standing_time = 0.0
	plate.frame = 0
	plate.position.y = start_y
	plate.modulate.a = 1.0
	plate.show()
	$CollisionShape2D.set_deferred("disabled", false)
	set_physics_process(true)
