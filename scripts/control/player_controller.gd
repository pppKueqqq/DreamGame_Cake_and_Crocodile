class_name PlayerController
extends CourierController
## 本機玩家：鍵盤（WASD／方向鍵＋空白鍵或 J）、手把、手機觸控。


func get_input(_me: Courier, _game: Game, _delta: float) -> CourierInput:
	var input := CourierInput.new()
	var v := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if TouchStick.vector != Vector2.ZERO:
		v = TouchStick.vector
	input.move = v.limit_length(1.0)
	input.action = Input.is_action_just_pressed(&"action")
	return input
