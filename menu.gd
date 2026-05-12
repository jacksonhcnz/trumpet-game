extends Control

var hit_window = 80.0

func _ready():
	$OptionsPanel/VBoxContainer/HSlider.min_value = 20
	$OptionsPanel/VBoxContainer/HSlider.max_value = 200
	$OptionsPanel/VBoxContainer/HSlider.value = hit_window
	$OptionsPanel/VBoxContainer/HSlider.connect("value_changed", _on_slider_changed)
	$VBoxContainer/Songs.connect("pressed", _on_songs_pressed)
	$VBoxContainer/Options.connect("pressed", _on_options_pressed)
	load_songs()

func load_songs():
	var dir = DirAccess.open("res://songs/")
	if dir:
		dir.list_dir_begin()
		var file = dir.get_next()
		while file != "":
			if file.ends_with(".json"):
				var btn = Button.new()
				btn.text = file.replace(".json", "").replace("_", " ")
				btn.connect("pressed", _on_song_selected.bind(file))
				$SongPanel/VBoxContainer.add_child(btn)
			file = dir.get_next()

func _on_songs_pressed():
	$SongPanel.visible = not $SongPanel.visible
	$OptionsPanel.visible = false

func _on_options_pressed():
	$OptionsPanel.visible = not $OptionsPanel.visible
	$SongPanel.visible = false

func _on_slider_changed(value):
	hit_window = value
	$OptionsPanel/VBoxContainer/Label.text = "Hit Window: " + str(int(value))

func _on_song_selected(file: String):
	var data = {"song": file, "hit_window": hit_window}
	get_tree().change_scene_to_file("res://main.tscn")
