extends Area2D
signal hit

@export var speed = 400
var screen_size
var atack: bool = false

func _ready():
	screen_size = get_viewport_rect().size
	hide()
	$AttackArea/CollisionShape2D.disabled = true

func _process(delta):

	if atack:
		return

	var velocity = Vector2.ZERO

	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	if Input.is_action_just_pressed("atack"):
		start_attack()
		return

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

	if velocity.x != 0:
		$AnimatedSprite2D.flip_h = velocity.x < 0


func start_attack():
	if atack:
		return

	atack = true
	$AnimatedSprite2D.animation = "atack"
	$AnimatedSprite2D.play()

	# Activar hitbox
	$AttackArea/CollisionShape2D.disabled = false

	await get_tree().create_timer(0.6).timeout

	# Desactivar hitbox
	$AttackArea/CollisionShape2D.disabled = true

	atack = false
	$AnimatedSprite2D.animation = "walk"


func _on_attack_area_body_entered(body):
	if body.is_in_group("mobs"):
		body.queue_free()


func _on_body_entered(_body):
	hide()
	hit.emit()
	$CollisionShape2D.set_deferred("disabled", true)


func start(pos):
	position = pos
	show()
	atack = false
	$AnimatedSprite2D.animation = "walk"
	$AnimatedSprite2D.play()
	$CollisionShape2D.disabled = false
