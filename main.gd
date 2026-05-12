extends Node2D

var note_scene = preload("res://note.tscn")
var score = 0
var song_timer = 0.0
var next_note = 0
var active_notes = {}
var audio_cache = {}
var combo = 0
var total_notes = 0
var hit_notes = 0
var song_start_time = 0.0
var song_end_time = 0.0
var note_travel_time = 520.0 / 300.0


@onready var song_title = $HUD/SongTitle
@onready var score_label = $HUD/ScoreLabel
@onready var combo_label = $HUD/ComboLabel
@onready var accuracy_label = $HUD/AccuracyLabel
@onready var song_progress = $HUD/SongProgress
@onready var song_track = $HUD/SongTrack
@onready var song_dot = $HUD/SongDot

# [time, [lanes], note_type]
# note_type: "single", "double", "open"
var chart = []

func _ready():
	var file = FileAccess.open("res://songs/" + GameData.selected_song, FileAccess.READ)
	var json = JSON.new()
	json.parse(file.get_as_text())
	var data = json.get_data()
	chart = data["notes"]
	
	# preload audio
	for note in chart:
		var path = "res://audio/" + note["audio"]
		if not audio_cache.has(path):
			audio_cache[path] = load(path)
	
	$BlowZone.position.y = 520 - GameData.hit_window
	$BlowZone.size.y = GameData.hit_window * 2
	
	song_title.text = GameData.selected_song.replace(".json", "").replace("_", " ").capitalize()
	score_label.text = "Score: 0"
	combo_label.text = "Combo: 0"
	accuracy_label.text = "Accuracy: 100%"
	song_start_time = chart[0]["time"]
	song_end_time = chart[chart.size() - 1]["time"]
	total_notes = chart.size()
	
	score_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	score_label.position = Vector2(1060, 20)
	combo_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	combo_label.position = Vector2(1060, 60)
	accuracy_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	accuracy_label.position = Vector2(1060, 100)
	
	song_track.color = Color(0.5, 0.5, 0.5)
	song_track.size = Vector2(500, 20)
	song_track.position = Vector2(390, 650)

	song_dot.color = Color(0.2, 0.8, 0.2)
	song_dot.size = Vector2(20, 20)
	song_dot.position = Vector2(390, 650)
	
	print("Score label position: ", score_label.global_position)
	print("Score label size: ", score_label.size)
	

	


func _process(delta):
	song_timer += delta
	var progress = clamp((song_timer - song_start_time - note_travel_time) / (song_end_time - song_start_time), 0.0, 1.0)
	song_dot.position.x = 390 + (500 - 20) * progress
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
		note.position = Vector2(500, 0)
		add_child(note)
		note.size = Vector2(280, 20)
		note.color = Color(1, 1, 1)
		active_notes[id] = {"type": type, "nodes": [note], "lanes": lanes, "audio": note_data["audio"]}
	else:
		var nodes = []
		for lane in lanes:
			var note = note_scene.instantiate() as ColorRect
			note.position = Vector2(500 + (lane - 1) * 100, 0)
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
		if first.position.y > (520 - GameData.hit_window) and first.position.y < (520 + GameData.hit_window):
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
			print("Note y: ", first.position.y, " window: ", 520 - GameData.hit_window, " to ", 520 + GameData.hit_window)
			print("Correct: ", correct, " v1: ", v1, " v2: ", v2, " v3: ", v3)
			if correct:
				score += 100
				hit_notes += 1
				combo += 1
				update_hud()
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
				combo = 0
				update_hud()
				print("MISS! Wrong fingering")

func update_hud():
	score_label.text = "Score: " + str(score)
	combo_label.text = "Combo: " + str(combo)
	var accuracy = 100.0 if total_notes == 0 else (float(hit_notes) / float(total_notes)) * 100.0
	accuracy_label.text = "Accuracy: " + str(int(accuracy)) + "%"
