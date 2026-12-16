extends Node2D

@onready var hero: Sprite2D = $Hero
@onready var enemy: Sprite2D = $Enemy
@onready var bullet: Sprite2D = $Bullet
var impact: Node2D
var flying := false

func _ready() -> void:
	impact = preload("res://addons/sheep_impact/sheep_impact.tscn").instantiate()
	impact.strength = 0.8
	impact.shake_enabled = true
	impact.camera = $Camera2D
	add_child(impact)
	fire()

func fire() -> void:
	flying = true
	bullet.position = hero.position + Vector2(72, 0)
	bullet.visible = true
	var tween := create_tween()
	tween.tween_property(bullet, "position", enemy.position + Vector2(-30, 0), 0.55)
	tween.tween_callback(hit)

func hit() -> void:
	bullet.visible = false
	impact.hit(enemy, enemy.position + Vector2(-25, 0), Vector2.RIGHT)
	await get_tree().create_timer(1.3).timeout
	flying = false

func _unhandled_input(event: InputEvent) -> void:
	if not flying and ((event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed)):
		fire()
