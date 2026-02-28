extends CharacterBody2D

const SPEED = 1500
var effect = load("res://Scenes/ghost_effect.tscn")
var particles = load("res://Scenes/ghost_particles.tscn")

@onready var ghostSprite = $AnimatedSprite2D





#-----------------------------------------------------------------
func _ready():
	Global.ghost = self
	ghostSprite.play("Float")
	ghostSprite.visible = true



func _process(delta):
	var playingAsGhost = !Global.character # If true, the ghost is being controlled

	if !Global.ghost_unlocked:
		ghostSprite.modulate.a = 0

	elif playingAsGhost:

		# Lerp the alpha to full visibility
		ghostSprite.modulate.a = lerp(ghostSprite.modulate.a, 1.0, 0.5)

		if Input.is_action_pressed("Right"): #move up down left and right
			velocity.x += SPEED*delta
			ghostSprite.flip_h = false
		if Input.is_action_pressed("Left"):
			velocity.x -= SPEED*delta
			ghostSprite.flip_h = true
		if Input.is_action_pressed("Down"):
			velocity.y += SPEED*delta
		if Input.is_action_pressed("Up"):
			velocity.y -= SPEED*delta
		
		velocity.x *= 0.9 #this movement has some acceleration to feel more like flying
		velocity.y *= 0.9
		move_and_slide()

		if Input.is_action_pressed("Left") or Input.is_action_pressed("Right") or Input.is_action_pressed("Up") or Input.is_action_pressed("Down"):
			if $EffectTimer.time_left == 0:
				$EffectTimer.start() #if you're moving, spawn a trail of clone images
				var effect_instance = effect.instantiate()
				get_parent().add_child(effect_instance)
				effect_instance.position = position
				effect_instance.flip_h = ghostSprite.flip_h

	else:
		# Lerp the alpha to more transparency
		ghostSprite.modulate.a = lerp(ghostSprite.modulate.a, 0.77, 0.5)
		if Global.ghost_anchor: position = lerp(global_position, Global.ghost_anchor.global_position, 0.03) # Move towards the ghost anchor
		ghostSprite.flip_h = Global.player.global_position.x < global_position.x # Face the player
		velocity = Vector2.ZERO
	
#-----------------------------------------------------------------





# METHODS
#--------------------------------
func burst(): #spawns a burst of particles, called when the ghost becomes the active player
	var particles_instance = particles.instantiate()
	get_parent().add_child(particles_instance)
	particles_instance.position = position
