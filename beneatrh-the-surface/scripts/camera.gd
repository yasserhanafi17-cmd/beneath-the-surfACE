extends Camera2D

var fixed_x: float
var highest_y: float
var shake_amount := 0.0
var shake_duration := 0.0

func _ready() -> void:
	fixed_x = global_position.x
	highest_y = global_position.y

func _process(delta: float) -> void:
	if not get_parent():
		return
	var player_y: float = get_parent().global_position.y
	if player_y < highest_y:
		highest_y = player_y
	global_position.x = fixed_x
	global_position.y = highest_y
	_process_shake(delta)

func _process_shake(delta: float) -> void:
	if shake_duration > 0:
		shake_duration -= delta
		offset = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
	else:
		offset = Vector2.ZERO

func shake(amount: float = 8.0, duration: float = 0.3) -> void:
	shake_amount = amount
	shake_duration = duration
