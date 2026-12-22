class_name Toast
extends PanelContainer
## 畫面上方短暫出現的一句話。

const SHOW_SECONDS := 2.2

@onready var _label: Label = $Label
var _time := 0.0


func _ready() -> void:
	modulate.a = 0.0


func show_text(text: String) -> void:
	_label.text = text
	_time = SHOW_SECONDS
	reset_size()
	position.x = (get_viewport_rect().size.x - size.x) / 2.0


func is_showing() -> bool:
	return _time > 0.0


func _process(delta: float) -> void:
	_time = maxf(0.0, _time - delta)
	modulate.a = minf(1.0, _time)
