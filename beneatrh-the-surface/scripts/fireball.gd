extends Area2D

const LIFETIME := 3.0
@export var speed: float = 1000.0
var direction: int = 1
@onready var fire = $fire
@onready var sprite: Sprite2D = $Sprite2D
func setup(dir: int) -> void:
	direction = dir
	scale.x = dir

func _ready() -> void:
	add_to_group("fireball")
	fire.play()
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(LIFETIME).timeout
	queue_free()

func _process(delta: float) -> void:
	position.x += speed * delta * direction

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		area.queue_free()
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		return
	queue_free()
