extends CharacterBody2D

var jump_charge = 0.0
var facing_direction = 1.0

func _physics_process(delta):
	var direction = Input.get_axis("move_left", "move_right")

	velocity.y += 2000.0 * delta
	
	if is_on_floor():
		if not Input.is_action_pressed("jump"):
			velocity.x = direction * 50.0
			if direction != 0:
				facing_direction = direction
		if Input.is_action_pressed("jump"):
			jump_charge = min(jump_charge + delta, 0.5)
			velocity.x = 0.0
		if Input.is_action_just_released("jump"):
			print(jump_charge)
			velocity.y = lerp(-495, -1200,jump_charge / 0.5)
			velocity.x = facing_direction * lerp(200, 500, jump_charge / 0.5)
			jump_charge = 0.0
	move_and_slide()
	queue_redraw()

func _draw():
	if is_on_floor() and Input.is_action_pressed("jump"):
		var jump_x = facing_direction * lerp(200.0, 500.0, jump_charge / 0.5)
		var jump_y = lerp(-495.0, -1200.0, jump_charge / 0.5)
		
		for i in range(1, 13):
			var time = i * 0.05
			
			var point_x = jump_x * time
			var point_y = jump_y * time + 0.5 * 2000.0 * time * time
			draw_circle(Vector2(point_x, point_y), 4.0, Color.GREEN)
	
