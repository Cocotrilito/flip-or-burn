extends Camera2D

@export var look_up := 120.0 
@export var vertical_speed := 300.0

@onready var player := get_parent() as CharacterBody2D
var target_y: float

func _ready() -> void:
	top_level = true
	target_y = player.global_position.y - look_up 
	global_position = Vector2(player.global_position.x, target_y)
	drag_vertical_enabled = false
	
	
func _physics_process(delta):
	if player.is_on_floor():
		target_y = player.global_position.y - look_up
	global_position.x = player.global_position.x
	global_position.y = move_toward(global_position.y, target_y, vertical_speed * delta)
	
