extends CharacterBody2D

# Movement tuning
const SPEED := 400.0
const ACCEL := 2500.0
const FRICTION := 2000.0
const JUMP_FORCE := -1200.0
const GRAVITY_MULT := 2.0
# Jump forgiveness
const COYOTE_TIME := 0.12
const JUMP_BUFFER_TIME := 0.12
# Double jump
const MAX_JUMPS := 2
# Camera fall death
const FALL_MARGIN := 50.0
# Health & damage
const MAX_HEALTH := 3
const KNOCKBACK_FORCE := Vector2(300.0, -400.0)
const INVINCIBILITY_TIME := 1.0
# Fireball
const FIREBALL_COOLDOWN := 1.5
var fireball_scene := preload("res://scenes/fireball.tscn")
var fireball_timer := 0.0
var facing_dir := 1

var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var jumps_left := MAX_JUMPS
var health := MAX_HEALTH
var invincible := false
var is_dead := false

@onready var jump = $jump
@onready var damage = $damage
@onready var death = $death

# ----------------------------
# Core Loop
# ----------------------------
func _physics_process(delta: float) -> void:
	if is_dead:
		velocity += get_gravity() * delta * GRAVITY_MULT
		move_and_slide()
		return
	_apply_gravity(delta)
	_handle_jump_logic(delta)
	_handle_horizontal(delta)
	_handle_shoot(delta)
	move_and_slide()
	_reset_jumps_if_grounded()
	_check_camera_death()

# ----------------------------
# Movement
# ----------------------------
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta * GRAVITY_MULT
		coyote_timer -= delta
	else:
		coyote_timer = COYOTE_TIME

func _handle_horizontal(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction != 0:
		facing_dir = int(sign(direction))
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

func _handle_jump_logic(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer -= delta
	if jump_buffer_timer > 0:
		if coyote_timer > 0:
			_perform_jump()
		elif jumps_left > 0:
			_perform_jump()
	if Input.is_action_just_released("ui_accept") and velocity.y < 0:
		velocity.y *= 0.5

func _perform_jump() -> void:
	jump.play()
	velocity.y = JUMP_FORCE
	jump_buffer_timer = 0
	coyote_timer = 0
	jumps_left -= 1

func _reset_jumps_if_grounded() -> void:
	if is_on_floor():
		jumps_left = MAX_JUMPS

# ----------------------------
# Shooting
# ----------------------------
func _handle_shoot(delta: float) -> void:
	fireball_timer -= delta
	if Input.is_action_just_pressed("ui_focus_next") and fireball_timer <= 0:
		_shoot()
		fireball_timer = FIREBALL_COOLDOWN

func _shoot() -> void:
	var fb := fireball_scene.instantiate()
	get_tree().current_scene.add_child(fb)
	fb.global_position = global_position
	fb.setup(facing_dir)

# ----------------------------
# Health & Damage
# ----------------------------
func take_damage(source_position: Vector2 = Vector2.ZERO) -> void:
	if invincible or is_dead:
		return
	health -= 1
	damage.play()
	var dir: int = sign(global_position.x - source_position.x)
	if dir == 0:
		dir = 1
	velocity = Vector2(dir * KNOCKBACK_FORCE.x, KNOCKBACK_FORCE.y)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake()
	invincible = true
	await get_tree().create_timer(INVINCIBILITY_TIME).timeout
	invincible = false
	if health <= 0:
		_die()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	# Disable collision so nothing interacts with the corpse
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	# Mario-style death jump
	velocity = Vector2(0, -800.0)
	death.play()
	# Wait for player to fall off screen then reload
	await get_tree().create_timer(2.5).timeout
	get_tree().reload_current_scene()

# ----------------------------
# Camera Death Check
# ----------------------------
func _check_camera_death() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var screen_height := get_viewport_rect().size.y * cam.zoom.y
	var camera_bottom := cam.global_position.y + screen_height / 2.0
	if global_position.y > camera_bottom + FALL_MARGIN:
		_die()
