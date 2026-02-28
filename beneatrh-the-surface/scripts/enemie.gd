extends Area2D

@export var move_distance: float = 80.0
@export var speed: float = 100.0
var start_pos: Vector2
var end_pos: Vector2
var direction := 1
var dead := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var kill= $kill

func _ready() -> void:
	start_pos = global_position
	end_pos = start_pos + Vector2(move_distance, 0)
	add_to_group("enemy")
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	sprite.play("walk")

func _process(delta: float) -> void:
	if dead:
		return
	var target = end_pos if direction == 1 else start_pos
	global_position = global_position.move_toward(target, speed * delta)
	if global_position.distance_to(target) < 2:
		direction *= -1
		sprite.flip_h = direction == -1

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and not dead:
		body.take_damage(global_position)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("fireball") and not dead:
		dead = true
		area.queue_free()
		sprite.play("die")
		remove_child(kill)
		get_tree().current_scene.add_child(kill)
		kill.play()
		kill.finished.connect(kill.queue_free)
		await sprite.animation_finished
		queue_free()
