extends ProgressBar
class_name HumanityMeter

@onready var passenger_name_label: Label = $PassengerName
@onready var state_label: Label = $State

func set_passenger_state(passenger_name: String, humanity_value: float, max_humanity: float, zombie_state: bool) -> void:
	passenger_name_label.text = passenger_name
	max_value = max_humanity
	value = humanity_value

	if zombie_state:
		state_label.text = "Status: Zombie"
		modulate = Color(0.6, 1.0, 0.6, 1.0)
	else:
		state_label.text = "Status: Alive"
		modulate = Color(1.0, 1.0, 1.0, 1.0)

func clear_meter() -> void:
	passenger_name_label.text = "No passenger nearby"
	state_label.text = "Status: -"
	max_value = 100.0
	value = 0.0
	modulate = Color(1.0, 1.0, 1.0, 1.0)
