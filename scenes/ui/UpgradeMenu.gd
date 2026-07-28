extends Control

signal chosen(upgrade_id: String)

@onready var buttons: Array = [
	$Panel/VBoxContainer/Button1,
	$Panel/VBoxContainer/Button2,
	$Panel/VBoxContainer/Button3,
]

var _current_choices: Array = []


func _ready() -> void:
	visible = false
	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_pressed.bind(i))


func open(choices: Array) -> void:
	_current_choices = choices
	for i in range(buttons.size()):
		if i < choices.size():
			buttons[i].visible = true
			buttons[i].text = "%s\n%s" % [choices[i]["name"], choices[i]["desc"]]
		else:
			buttons[i].visible = false
	visible = true


func _on_pressed(i: int) -> void:
	visible = false
	chosen.emit(_current_choices[i]["id"])
