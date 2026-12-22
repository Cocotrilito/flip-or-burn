extends CharacterBody2D


var bottom_side = 0
var jump_charge = 0.0
var facing_direction = 1.0
var trajectory_points = []

var jumped_first_time = false
var space_tween: Tween
@onready var space: Sprite2D = get_node_or_null("../SPACE") as Sprite2D


# calor
var heat_side_1 = 0.0
var heat_side_0 = 0.0
var on_hot_surface = false

# ice
var wind_x:= 0.0

#boss fall
var soy_slow_fall_left := 0.0


@export var max_jump_x: float = 500.0
@export var max_jump_y: float = -1200.0

@onready var calor_arriba: Sprite2D = $Sprite2D/CalorArriba
@onready var calor_abajo: Sprite2D = $Sprite2D/CalorAbajo

@onready var trajectory_ray: RayCast2D = $TrajectoryRay

@onready var sprite: Sprite2D = $Sprite2D
@onready var sprite_rest_scale_y: float = sprite.scale.y
var flip_tween: Tween

@onready var player_collider: CollisionShape2D = $CollisionShape2D
@onready var collider_rest_y: float = player_collider.position.y
@onready var collider_rest_rotation: float = player_collider.rotation


func _ready() -> void:
	
	if space == null:
		return
		
	space.hide()
	await get_tree().create_timer(0.4).timeout
	if jumped_first_time:
		return
	space.modulate.a = 0.0
	space.show()
	space_tween = create_tween()
	space_tween.tween_property(space, "modulate:a", 1.0, 0.2)
	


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
		
		_update_heat_art()
		
		
		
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
			velocity.y = lerpf(-495, max_jump_y,jump_charge / 0.5)
			velocity.x = facing_direction * lerpf(200, max_jump_x, jump_charge / 0.5)
			jump_charge = 0.0
			bottom_side = 1 - bottom_side
			print("cara de abajo", bottom_side)

			_animate_flip(bottom_side ==1)
			if not jumped_first_time:
				jumped_first_time = true
				if space != null and space.visible:
					if space_tween != null:
						space_tween.kill()
					space_tween = create_tween()
					space_tween.tween_property(space, "modulate:a", 0.0, 0.15)
					space_tween.tween_callback(space.hide)
			
	if is_on_floor():
		velocity.x += signf(wind_x) * 500.0 * delta
	else:
		velocity.x += wind_x * delta
	
	var left_looking: bool = facing_direction < 0.0
	sprite.flip_h = left_looking
	calor_abajo.flip_h = left_looking
	calor_arriba.flip_h = left_looking
	
	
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
		var jump_x = facing_direction * lerpf(200.0, max_jump_x, jump_charge / 0.5)
		var jump_y = lerpf(-495.0, max_jump_y, jump_charge / 0.5)
		
		var previous_point = Vector2.ZERO
		for i in range(1, 25):
			
			var time = i * 0.05
			
			var point_x = jump_x * time
			var point_y = jump_y * time + 0.5 * 2000.0 * time * time
			
			var current_point:Vector2 = Vector2(point_x, point_y)
			var world_point:Vector2 = global_position + current_point
			
			
			trajectory_ray.global_position =  global_position + previous_point
			trajectory_ray.target_position = trajectory_ray.to_local(world_point)
			trajectory_ray.force_raycast_update()
			
			if trajectory_ray.is_colliding():
				break
			trajectory_points.append(to_local(world_point))
			previous_point = current_point


	queue_redraw()

func _draw():
	for index in range(trajectory_points.size()):
		var progress = float(index + 1) / 24.0
		var dot_size := lerpf(1.5, 1, progress)
		var opacity = 1.0 - maxf(0.0, (progress - 0.5) / 0.50)
		var point: Vector2 = trajectory_points[index]
		
		
		draw_circle(point, dot_size, Color(0.911, 0.544, 0.162, 1.0))
func bounce_from_soy():
	velocity.x = -240.0
	velocity.y = -1400.0
	soy_slow_fall_left = 0.35
	
func _update_heat_art():
	var arriba := clampi(int(heat_side_1 / 2.0), 0,3)
	var abajo := clampi(int(heat_side_0 / 2.0), 0,3)
	
	calor_arriba.frame_coords = Vector2i(arriba, 0)
	calor_abajo.frame_coords = Vector2i(abajo, 1)
	calor_arriba.visible = arriba > 0
	calor_abajo.visible = abajo > 0
	
func _animate_flip(flipped: bool):
	if flip_tween != null:
		flip_tween.kill()
	
	flip_tween = create_tween()
	flip_tween.tween_property(sprite, "scale:y", sprite_rest_scale_y * 0.15, 0.07)
	flip_tween.tween_callback(_set_sprite_flip.bind(flipped))
	flip_tween.tween_property(sprite, "scale:y", sprite_rest_scale_y, 0.10)
	
func _set_sprite_flip(flipped: bool):
	sprite.flip_v = flipped
	calor_abajo.flip_v = flipped
	calor_arriba.flip_v = flipped 
	
	var vertical_sign: float = -1.0 if flipped else 1.0
	player_collider.position.y = collider_rest_y * vertical_sign
	player_collider.rotation = collider_rest_rotation * vertical_sign


	
