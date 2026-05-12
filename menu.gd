extends Control

var menu_items = ["Songs", "HighScores", "Profiles", "Options", "Exit"]
var current_index = 0

func _ready():
	$CenterContainer/VBoxContainer/Songs.connect("pressed", _on_songs_pressed)
	$CenterContainer/VBoxContainer/HighScores.connect("pressed", _on_high_scores_pressed)
	$CenterContainer/VBoxContainer/Profiles.connect("pressed", _on_profiles_pressed)
	$CenterContainer/VBoxContainer/Options.connect("pressed", _on_options_pressed)
	$CenterContainer/VBoxContainer/Exit.connect("pressed", _on_exit_pressed)
	update_selection()

func _input(event):
	if event.is_action_pressed("ui_down"):
		current_index = (current_index + 1) % menu_items.size()
		update_selection()
	if event.is_action_pressed("ui_up"):
		current_index = (current_index - 1 + menu_items.size()) % menu_items.size()
		update_selection()
	if event.is_action_pressed("ui_accept"):
		activate_current()

func update_selection():
	for i in menu_items.size():
		var btn = $CenterContainer/VBoxContainer.get_node(menu_items[i])
		if i == current_index:
			btn.grab_focus()

func activate_current():
	match current_index:
		0: _on_songs_pressed()
		1: _on_high_scores_pressed()
		2: _on_profiles_pressed()
		3: _on_options_pressed()
		4: _on_exit_pressed()

func _on_songs_pressed():
	get_tree().change_scene_to_file("res://songs_menu.tscn")

func _on_high_scores_pressed():
	print("High Scores - coming soon")

func _on_profiles_pressed():
	print("Profiles - coming soon")

func _on_options_pressed():
	get_tree().change_scene_to_file("res://options_menu.tscn")

func _on_exit_pressed():
	get_tree().quit()
