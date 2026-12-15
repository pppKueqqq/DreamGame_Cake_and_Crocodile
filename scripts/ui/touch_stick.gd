class_name TouchStick
extends Control
## 手機觸控操作：
##   ・手指按住畫面任何地方拖曳＝搖桿
##   ・按右下角的圓形按鈕＝飛撲／砸蛋糕（可以和搖桿同時按）

## 目前搖桿的方向（長度 0 到 1），PlayerController 會讀它。
static var vector := Vector2.ZERO

const RADIUS := 40.0
const DEAD_ZONE := 8.0

## 右下角的動作按鈕；手指按在它上面時不算搖桿。
@export var action_button: Control

var enabled := false:
	set(value):
		enabled = value
		_release_all()

var _stick_index := -1
var _action_index := -1
var _origin := Vector2.ZERO
var _current := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if action_button != null and action_button.visible and _action_index == -1 \
					and action_button.get_global_rect().grow(12).has_point(touch.position):
				_action_index = touch.index
				Input.action_press(&"action")
			elif _stick_index == -1:
				_stick_index = touch.index
				_origin = touch.position
				_current = touch.position
		else:
			if touch.index == _action_index:
				_action_index = -1
				Input.action_release(&"action")
			elif touch.index == _stick_index:
				_stick_index = -1
				vector = Vector2.ZERO
		queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _stick_index:
			_current = drag.position
			var d := _current - _origin
			vector = Vector2.ZERO if d.length() < DEAD_ZONE else (d / RADIUS).limit_length(1.0)
			queue_redraw()


func _release_all() -> void:
	if _action_index != -1:
		Input.action_release(&"action")
	_action_index = -1
	_stick_index = -1
	vector = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if _stick_index == -1:
		return
	var o := _origin - global_position
	draw_arc(o, RADIUS, 0, TAU, 48, Color(0.965, 0.933, 0.988, 0.5), 3.0)
	var knob := (_current - _origin).limit_length(RADIUS)
	draw_circle(o + knob, 16, Color(1.0, 0.56, 0.69, 0.6))
