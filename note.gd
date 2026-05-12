extends ColorRect

var speed = 300
var note_id = ""

func _process(delta):
	position.y += speed * delta
	if position.y > 600:
		queue_free()
