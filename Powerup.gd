#ADDED
extends Area2D

signal collected

@export var lifetime = 5.0


func _ready():
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _on_area_entered(area):
	if area.name == "Player":
		collected.emit()
		queue_free()
