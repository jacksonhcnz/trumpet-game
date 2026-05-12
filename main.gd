extends Node2D

var note_scene = preload("res://note.tscn")
var score = 0
var song_timer = 0.0
var next_note = 0
var active_notes = {}
var hit_window = 80.0
var audio_cache = {}

# [time, [lanes], note_type]
# note_type: "single", "double", "open"
var chart = []

func _ready():
	$BlowZone.position.y = 520 - hit_window
	$BlowZone.size.y = hit_window * 2
	var file = FileAccess.open("res://songs/c_major_scale.json", FileAccess.READ)
	var json = JSON.new()
	json.parse(file.get_as_text())
	var data = json.get_data()
	chart = data["notes"]
	for note in chart:
		var path = "res://audio/" + note["audio"]
		if not audio_cache.has(path):
			audio_cache[path] = load(path)

func _process(delta):
	song_timer += delta
	while next_note < chart.size() and chart[next_note]["time"] <= song_timer:
		spawn_note(chart[next_note])
		next_note += 1
	if Input.is_action_just_pressed("blow"):
		check_hit()

func spawn_note(note_data: Dictionary):
	var id = str(note_data["time"])
	var lanes = []
	for l in note_data["lanes"]:
		lanes.append(int(l))
	var type = note_data["type"]

	if type == "open":
		var note = note_scene.instantiate() as ColorRect
		note.position = Vector2(160, 0)
		add_child(note)
		note.size = Vector2(280, 20)
		note.color = Color(1, 1, 1)
		active_notes[id] = {"type": type, "nodes": [note], "lanes": lanes, "audio": note_data["audio"]}
	else:
		var nodes = []
		for lane in lanes:
			var note = note_scene.instantiate() as ColorRect
			note.position = Vector2(160 + (lane - 1) * 100, 0)
			match lane:
				1: note.color = Color(0, 1, 0)
				2: note.color = Color(1, 1, 0)
				3: note.color = Color(0, 0.4, 1)
			add_child(note)
			nodes.append(note)
		active_notes[id] = {"type": type, "nodes": nodes, "lanes": lanes, "audio": note_data["audio"]}
func check_hit():
	var v1 = Input.is_action_pressed("valve_1")
	var v2 = Input.is_action_pressed("valve_2")
	var v3 = Input.is_action_pressed("valve_3")

	for id in active_notes.keys().duplicate():
		var note_data = active_notes[id]
		var nodes = note_data["nodes"]
		if nodes.is_empty():
			continue
		var first = nodes[0]
		if not is_instance_valid(first):
			active_notes.erase(id)
			continue
		if first.position.y > (520 - hit_window) and first.position.y < (520 + hit_window):
			var lanes = note_data["lanes"]
			var type = note_data["type"]
			var correct = false
			match type:
				"open":
					correct = not v1 and not v2 and not v3
				"single":
					match lanes[0]:
						1: correct = v1 and not v2 and not v3
						2: correct = not v1 and v2 and not v3
						3: correct = not v1 and not v2 and v3
				"double":
					if lanes == [1,2]: correct = v1 and v2 and not v3
					if lanes == [1,3]: correct = v1 and not v2 and v3
					if lanes == [2,3]: correct = not v1 and v2 and v3
			print("Note y: ", first.position.y, " window: ", 520 - hit_window, " to ", 520 + hit_window)
			print("Correct: ", correct, " v1: ", v1, " v2: ", v2, " v3: ", v3)
			if correct:
				score += 100
				print("HIT! Score: ", score)
				var audio_file = active_notes[id]["audio"]
				var stream = audio_cache["res://audio/" + audio_file]
				var player = AudioStreamPlayer.new()
				add_child(player)
				player.stream = stream
				player.play()
				player.finished.connect(player.queue_free)
				for n in nodes:
					if is_instance_valid(n):
						n.queue_free()
				active_notes.erase(id)
			else:
				print("MISS! Wrong fingering")
