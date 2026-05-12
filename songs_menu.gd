extends Control

func _ready():
	$VBoxContainer/Back.connect("pressed", _on_back_pressed)
	$VBoxContainer/Back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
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
				btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				btn.connect("pressed", _on_song_selected.bind(file))
				$VBoxContainer.add_child(btn)
			file = dir.get_next()
	$VBoxContainer.move_child($VBoxContainer/Back, $VBoxContainer.get_child_count() - 1)

func _on_song_selected(file: String):
	GameData.selected_song = file
	get_tree().change_scene_to_file("res://main.tscn")

func _on_back_pressed():
	get_tree().change_scene_to_file("res://menu.tscn")
