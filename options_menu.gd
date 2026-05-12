extends Control

func _ready():
	$Back.connect("pressed", _on_back_pressed)
	
	# Hit window
	$VBoxContainer/HSlider.min_value = 20
	$VBoxContainer/HSlider.max_value = 200
	$VBoxContainer/HSlider.value = GameData.hit_window
	$VBoxContainer/HitWindowValue.text = "Hit Window: " + str(int(GameData.hit_window))
	$VBoxContainer/HSlider.connect("value_changed", _on_slider_changed)
	
	# Debug
	$VBoxContainer/DebugCheck.text = "Show Debug Console"
	$VBoxContainer/DebugCheck.button_pressed = GameData.debug_enabled
	$VBoxContainer/DebugCheck.connect("toggled", _on_debug_toggled)
	
	# Songs folder
	$VBoxContainer/OpenSongsFolder.text = "Open Songs Folder"
	$VBoxContainer/OpenSongsFolder.connect("pressed", _on_open_songs_folder)

func _on_slider_changed(value):
	GameData.hit_window = value
	$VBoxContainer/HitWindowValue.text = "Hit Window: " + str(int(value))

func _on_debug_toggled(value):
	GameData.debug_enabled = value

func _on_open_songs_folder():
	var path = ProjectSettings.globalize_path("res://songs/")
	OS.shell_open(path)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://menu.tscn")
