extends Node

@export var mob_scene: PackedScene
@export var powerup_scene: PackedScene
@export var start_health = 1
@export var max_health = 5

var score
var health


func _ready():
	$Player.hit.connect(_on_player_hit)


func game_over():
	$ScoreTimer.stop()
	$MobTimer.stop()
	$PowerupTimer.stop() #ADDED
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()


func new_game():
	get_tree().call_group("mobs", "queue_free")
	get_tree().call_group("powerups", "queue_free")
	score = 0
	health = start_health
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.update_health(health) #ADD
	$HUD.show_message("Get Ready")
	$Music.play()

#ADDED
func _on_player_hit():
	health -= 1
	$HUD.update_health(health)
	if health <= 0:
		$Player.hide()
		game_over()


func _on_MobTimer_timeout():
	var mob = mob_scene.instantiate()

	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	var direction = mob_spawn_location.rotation + PI / 2
	mob.position = mob_spawn_location.position

	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction

	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)

#ADDED
func _on_PowerupTimer_timeout():
	$PowerupTimer.wait_time = randf_range(4.0, 8.0)

	var powerup = powerup_scene.instantiate()

	var screen = get_viewport().get_visible_rect().size
	var margin = 60
	powerup.position = Vector2(
		randf_range(margin, screen.x - margin),
		randf_range(margin, screen.y - margin)
	)

	powerup.collected.connect(_on_powerup_collected)
	powerup.add_to_group("powerups")
	add_child(powerup)

#ADDED
func _on_powerup_collected():
	health = min(health + 1, max_health)
	$HUD.update_health(health)


func _on_ScoreTimer_timeout():
	score += 1
	$HUD.update_score(score)


func _on_StartTimer_timeout():
	$MobTimer.start()
	$ScoreTimer.start()
	$PowerupTimer.start()
