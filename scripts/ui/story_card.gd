class_name StoryCard
extends PanelContainer
## 畫面下方的對話卡片：開場劇情、選職業、比賽結果都用它。

@onready var _title: Label = %Title
@onready var _body: Label = %Body
@onready var _buttons: HBoxContainer = %Buttons


## options 每一項是 [按鈕文字, 按下時要呼叫的 Callable, 是否為次要按鈕(可省略)]。
func show_card(title: String, body: String, options: Array = []) -> void:
	_title.text = title
	_body.text = body
	for b in _buttons.get_children():
		_buttons.remove_child(b)
		b.queue_free()
	var first: Button = null
	for o: Array in options:
		var b := Button.new()
		b.text = o[0]
		b.pressed.connect(o[1])
		if o.size() > 2 and o[2]:
			b.theme_type_variation = &"GhostButton"
		_buttons.add_child(b)
		if first == null:
			first = b
	_buttons.visible = first != null
	show()
	if first != null:
		first.grab_focus.call_deferred()
