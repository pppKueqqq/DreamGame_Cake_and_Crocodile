class_name Courier
extends Node2D
## 一個參賽者（玩家或電腦）。這裡只放「狀態」和「畫法」；
## 怎麼移動、撞人、買東西等規則寫在 game.gd，方便之後線上同步。

enum Hold { NONE, CRUST, CAKE }

const RADIUS := 10.0

var job: JobConfig
var controller: CourierController
var display_name := "你"
var body_color := Art.PINK
var hat_color := Color("#c2456b")
## 是不是這台裝置上的玩家（決定要不要顯示晃動條、私人提示）。
var is_local := false
## 電腦對手比較不會因為急轉彎晃掉蛋糕（只有撞牆才會晃）。
var steady_hands := false
## 速度倍率（電腦對手用來調難度）。
var speed_handicap := 1.0

var money := 0
var has_car := false
var delivered := 0
var velocity := Vector2.ZERO
var facing := Vector2.RIGHT
var hold := Hold.NONE
var stun := 0.0
var dash := 0.0
var dash_cooldown := 0.0
## 蛋糕晃動值，到 1 就會掉。
var tilt := 0.0
## 在料理台／車行站著的進度（秒）。
var progress := 0.0
var progress_total := 1.0
## 還要在診所躺幾秒。
var hospital := 0.0
## 現在是不是開著車（由 game.gd 每格更新，只在戶外）。
var driving := false

var _anim_time := 0.0


func _process(delta: float) -> void:
	_anim_time += delta
	modulate.a = 0.5 if hospital > 0.0 else 1.0
	queue_redraw()


func _draw() -> void:
	var t := _anim_time
	var speed := velocity.length()
	var squash := minf(0.25, speed / 900.0)
	var wobble := sin(t * 14.0) * speed / 160.0

	if driving:
		draw_set_transform(Vector2.ZERO, facing.angle(), Vector2.ONE)
		draw_rect(Rect2(-20, -14, 40, 28), hat_color)
		for w: Vector2 in [Vector2(-13, -16), Vector2(9, -16), Vector2(-13, 12), Vector2(9, 12)]:
			draw_rect(Rect2(w, Vector2(8, 4)), Color("#222222"))
		draw_rect(Rect2(10, -10, 6, 20), Color("#8ec6e6"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	Art.ellipse(self, Vector2(0, 12), 12, 4, Color(0, 0, 0, 0.28))

	var rot := wobble * 0.08
	if stun > 0.3 and dash <= 0.0:
		rot += 0.9
	draw_set_transform(Vector2.ZERO, rot, Vector2(1.0 + squash, 1.0 - squash))
	Art.ellipse(self, Vector2(0, 2), 11, 12, body_color)
	draw_circle(Vector2(0, -8), 8, Art.SKIN)
	Art.half_circle_top(self, Vector2(0, -11), 8, hat_color)
	draw_rect(Rect2(0.0 if facing.x >= 0.0 else -12.0, -12, 12, 3), hat_color)
	draw_rect(Rect2(-4 + facing.x * 2, -8 + facing.y, 2, 2), Art.DARK)
	draw_rect(Rect2(2 + facing.x * 2, -8 + facing.y, 2, 2), Art.DARK)
	if hold != Hold.NONE:
		draw_circle(Vector2(-9, -14), 3, Art.SKIN)
		draw_circle(Vector2(9, -14), 3, Art.SKIN)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if hold == Hold.CAKE:
		var r := tilt * sin(t * 9.0) * 0.6
		Art.cake(self, Vector2(r * 14.0, -22), 1.1, r)
		if is_local and tilt > 0.15:
			draw_rect(Rect2(-16, -42, 32, 5), Color(0, 0, 0, 0.4))
			draw_rect(Rect2(-16, -42, 32 * minf(1.0, tilt), 5), Color("#ff4f7b") if tilt > 0.7 else Art.GOLD)
	elif hold == Hold.CRUST:
		Art.crust(self, Vector2(0, -20))

	if progress > 0.0:
		var frac := clampf(progress / progress_total, 0.0, 1.0)
		draw_arc(Vector2.ZERO, 20, -PI / 2.0, -PI / 2.0 + TAU * frac, 40, Art.GOLD, 4.0)

	if stun > 0.3:
		Art.star(self, Vector2(-14, -26), 6, Art.GOLD)
		Art.star(self, Vector2(13, -30), 5, Art.GOLD)

	Art.text(self, Vector2(0, 28), display_name, 12, body_color)

	if dash > 0.0:
		var side := Vector2(-facing.y, facing.x) * 6.0
		for i in range(1, 4):
			var a := -facing * 10.0 * i + side
			draw_line(a, a - facing * 8.0, Color(1, 1, 1, 0.5), 2.0)
