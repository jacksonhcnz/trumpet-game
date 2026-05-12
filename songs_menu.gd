extends Control

func _ready():
	$Back.connect("pressed", _on_back_pressed)
	load_songs()

func load_songs():
	var dir = DirAccess.open("res://songs/")
	if dir:
		dir.list_dir_begin()
		var file = dir.get_next()
		while file != "":
			if file.ends_with(".json"):
				var btn = Button.new()
				btn.text = file.replace(".json", "").replace("_", " ").capitalize()
				btn.custom_minimum_size = Vector2(300, 48)
				btn.connect("pressed", _on_song_selected.bind(file))
				$VBoxContainer.add_child(btn)
			file = dir.get_next()

func _on_song_selected(file: String):
	# pass song and hit_window to game
	var data = load("res://game_data.gd")
	print("Selected: ", file)
	get_tree().change_scene_to_file("res://main.tscn")

func _on_back_pressed():
	get_tree().change_scene_to_file("res://menu.tscn")
