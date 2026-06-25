extends CharacterBody3D

@onready var cam_tp: Camera3D = $"Cam tp"
@onready var tps: Marker3D = $TPS
@onready var fps: Marker3D = $FPS
@onready var blink: AnimatedSprite2D = $Control/Blink
@onready var fps_blink_timer: Timer = $Control/First_person_blink_animation_timer
@onready var tps_blink_timer: Timer = $Control/Third_person_blink_animation_timer

@onready var gun_sprite: Sprite2D = $Control/Gun
#iu$

var walk_cycle := .0
var speed = 5.0
const JUMP_VELOCITY = 4.5
var cam_ori_pos : Vector3
var a : float = 0.0
var fps_mode = false
@onready var walk_animation: AnimatedSprite3D = $AnimatedSprite3D

func _init() -> void:

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * 0.005)
		#rotate_x(-event.relative.y * 0.005)
		

func _physics_process(delta: float) -> void:
	print(a)
	if fps_mode == false and Input.is_action_just_pressed("fps_change") and a < 0.1:
		fps_mode = true
		fps_blink_timer.start()
		
	if fps_mode == true and Input.is_action_just_pressed("tps_change") and a > 0.9:
		tps_blink_timer.start()
		blink.play()
	
		
	if fps_mode == true and a < 1.0:
		a+= .01
		if blink.frame == 6:
			gun_sprite.visible = true
	if fps_mode == false and a > 0:
		a-= .01
		if blink.frame == 6:
			gun_sprite.visible = false
		

	
	cam_tp.position = lerp(tps.position,fps.position,smoothstep(0.0,1.0,a))
	#print(cam_tp.position)
	
	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		walk_cycle += speed*.045
		walk_animation.set_frame_and_progress(walk_cycle,0)
		if walk_cycle > 16:
			walk_cycle = 0
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		walk_animation.set_frame_and_progress(0,0)
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()


func _on_first_person_blink_animation_timer_timeout() -> void:
	blink.play()

	
func _on_third_person_blink_animation_timer_timeout() -> void:
	fps_mode = false
	
