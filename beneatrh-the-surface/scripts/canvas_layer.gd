extends CanvasLayer 

var heart_full := preload("res://assets/heart_full.png")
var heart_empty := preload("res://assets/heart_empty.png")
const HEART_SIZE := Vector2(48, 48)

func _ready() -> void:
	for heart in get_node("Hearts").get_children():
		heart.custom_minimum_size = HEART_SIZE
		heart.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_style_cooldown_bar()

func _style_cooldown_bar() -> void:
	var bar := get_node_or_null("CooldownBar")
	if bar == null:
		print("CooldownBar node not found!")
		return
	# Top-right anchor
	bar.anchor_left = 1.0
	bar.anchor_top = 0.0
	bar.anchor_right = 1.0
	bar.anchor_bottom = 0.0
	bar.offset_left = -210.0
	bar.offset_top = 10.0
	bar.offset_right = -10.0
	bar.offset_bottom = 30.0
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = 1.0
	bar.show_percentage = false
	# Background
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.15, 0.15, 0.15, 0.9)
	bg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)
	# Fill
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.982, 0.913, 0.943, 1.0)
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", fill)

func _process(_delta: float) -> void:
	var hearts := get_node_or_null("Hearts")
	var cooldown_bar := get_node_or_null("CooldownBar")
	if hearts == null:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var i := 0
	for heart in hearts.get_children():
		heart.texture = heart_full if i < player.health else heart_empty
		i += 1
	if cooldown_bar != null:
		var cooldown_ratio: float = clampf(player.fireball_timer / player.FIREBALL_COOLDOWN, 0.0, 1.0)
		cooldown_bar.value = 1.0 - cooldown_ratio
