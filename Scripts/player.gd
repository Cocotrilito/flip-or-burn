extends CharacterBody2D


var bottom_side = 0
var jump_charge = 0.0
var facing_direction = 1.0
var trajectory_points = []

# calor
var heat_side_1 = 0.0
var heat_side_0 = 0.0
var on_hot_surface = false

# ice
var wind_x:= 0.0

#boss fall
var soy_slow_fall_left := 0.0




@onready var trajectory_ray: RayCast2D = $TrajectoryRay
@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta):
	
	var gravity := 2000.0
	var direction = Input.get_axis("move_left", "move_right")

	if soy_slow_fall_left > 0.0 and velocity.y >= 0.0:
		gravity = 450.0
		soy_slow_fall_left = maxf(0.0, soy_slow_fall_left - delta)
	velocity.y += gravity * delta
	
	if is_on_floor():
		
		if on_hot_surface:
			if bottom_side == 0:
				heat_side_0 += delta
				heat_side_1 = max(heat_side_1 - delta * 0.25, 0.0)
			elif bottom_side == 1:
				heat_side_1 += delta
				heat_side_0 = max(heat_side_0 - delta * 0.25, 0.0)
		else:
				heat_side_1 = max(heat_side_1 - delta * 0.05, 0.0)
				heat_side_0 = max(heat_side_0 - delta * 0.05, 0.0)

		if heat_side_0 >= 8.0 or heat_side_1 >= 8.0:
			get_tree().reload_current_scene()
			return
		
		var current_heat 
		
		if bottom_side == 0:
			current_heat = heat_side_0 
		else:
			current_heat = heat_side_1
		
		if current_heat < 2.0:
			sprite.modulate = Color.WHITE
		elif current_heat < 4.0:
			sprite.modulate = Color.YELLOW
		elif current_heat < 6.0:
			sprite.modulate = Color.ORANGE
		else:
			sprite.modulate = Color.RED
		
		
		
		if not Input.is_action_pressed("jump") and not Input.is_action_just_released("jump"):
			velocity.x = direction * 50.0
			if direction != 0:
				facing_direction = direction
		if Input.is_action_pressed("jump"):
			if direction != 0:
				facing_direction = direction
			jump_charge = min(jump_charge + delta, 0.5)
			velocity.x = 0.
			
		if Input.is_action_just_released("jump"):
			print(jump_charge)
			velocity.y = lerp(-495, -1200,jump_charge / 0.5)
			velocity.x = facing_direction * lerp(200, 500, jump_charge / 0.5)
			jump_charge = 0.0
			bottom_side = 1 - bottom_side
			print("cara de abajo", bottom_side)
			sprite.flip_v = bottom_side == 1
			
	if is_on_floor():
		velocity.x += signf(wind_x) * 500.0 * delta
	else:
		velocity.x += wind_x * delta
	
	move_and_slide()
	
	if is_on_floor():
		soy_slow_fall_left = 0.0
		
	
	trajectory_points.clear()
	
	on_hot_surface = false
	
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var surface = collision.get_collider()
		
		if surface.is_in_group("hot_surface"):
			on_hot_surface = true
			
	
	if is_on_floor() and Input.is_action_pressed("jump") and jump_charge >= 0.05:
		var jump_x = facing_direction * lerp(200.0, 500.0, jump_charge / 0.5)
		var jump_y = lerp(-495.0, -1200.0, jump_charge / 0.5)
		
		var previous_point = Vector2.ZERO
		for i in range(1, 25):
			
			var time = i * 0.05
			
			var point_x = jump_x * time
			var point_y = jump_y * time + 0.5 * 2000.0 * time * time
			
			var current_point = Vector2(point_x, point_y)
			
			trajectory_ray.position = previous_point
			trajectory_ray.target_position = current_point - previous_point
			trajectory_ray.force_raycast_update()
			
			if trajectory_ray.is_colliding():
				break
			trajectory_points.append(current_point)
			previous_point = current_point


	queue_redraw()

func _draw():
	for index in range(trajectory_points.size()):
		var progress = float(index + 1) / 24.0
		var dot_size = lerp(4.0, 1.5, progress)
		var opacity_dots = 1.0 - max(0.0, (progress - 0.5) / 0.50)
		var dot_color = Color(1.0, 0.8, 0.3, opacity_dots)
		
		draw_circle(trajectory_points[index], dot_size, dot_color)

func bounce_from_soy():
	velocity.x = -240.0
	velocity.y = -1400.0
	soy_slow_fall_left = 0.35
	
	
	
