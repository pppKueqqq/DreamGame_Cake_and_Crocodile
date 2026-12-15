class_name IntroView
extends Node2D
## 開場動畫：外送車開上山，被鱷魚咬壞。時間軸由 main.gd 推進。

const CAR_STOP := 2.7

var t := 0.0


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _road_y(x: float) -> float:
	return 470.0 - x * 0.22


func _draw() -> void:
	# 夜空
	var sky := PackedColorArray([Color("#2a1f55"), Color("#2a1f55"), Color("#7a4f8f"), Color("#7a4f8f")])
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(960, 0), Vector2(960, 576), Vector2(0, 576)]), sky)
	draw_circle(Vector2(780, 110), 40, Color("#fff6d6"))
	draw_circle(Vector2(795, 100), 36, Color("#2a1f55"))
	for i in 30:
		draw_rect(Rect2((i * 137) % 960, (i * 71) % 260, 2, 2), Color(1, 1, 1, 0.6))
	# 山
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 576), Vector2(300, 200), Vector2(520, 330), Vector2(760, 170),
		Vector2(960, 400), Vector2(960, 576)]), Color("#3b2f5c"))
	# 山頂洋房
	draw_rect(Rect2(712, 120, 96, 70), Color("#4a3c5c"))
	for i in 3:
		for j in 3:
			draw_rect(Rect2(722 + i * 30, 128 + j * 20, 12, 10), Art.GOLD)
	draw_rect(Rect2(704, 124, 112, 4), Art.INK)
	# 草地、山路、水池
	draw_rect(Rect2(0, 440, 960, 136), Color("#2f5d5a"))
	draw_line(Vector2(-20, _road_y(-20)), Vector2(980, _road_y(980)), Color("#4a4458"), 40.0)
	Art.ellipse(self, Vector2(560, 520), 150, 40, Color("#2f5f99"))

	# 外送車
	var car_x := -80.0 + minf(t, CAR_STOP) * 230.0
	var car_y := _road_y(car_x + 32.0)
	var shake := randf_range(-3, 3) if t > CAR_STOP and t < CAR_STOP + 0.6 else 0.0
	draw_set_transform(Vector2(car_x + shake, car_y - 30.0), -0.22, Vector2.ONE)
	draw_rect(Rect2(0, -14, 64, 40), Color("#c25b6e"))
	Art.text(self, Vector2(32, 12), "蛋糕外送", 11, Art.INK)
	draw_rect(Rect2(50, -10, 12, 10), Color("#8ec6e6"))
	draw_circle(Vector2(14, 28), 8, Color("#222222"))
	draw_circle(Vector2(50, 28), 8, Color("#222222"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if t < 2.6:
		Art.text(self, Vector2(760, 108), "想吃蛋糕！", 14, Art.GOLD)

	# 鱷魚從水裡衝出來
	if t > 1.6:
		var k := clampf((t - 2.1) / 0.6, 0.0, 1.0)
		var pos := Vector2(560.0 - k * (560.0 - car_x - 30.0), 520.0 - k * (520.0 - car_y - 10.0))
		var rot := -1.2 + k * 0.4
		var jaw := 0.2 if t > CAR_STOP else 0.6
		var green := Color("#5fb06c")
		draw_set_transform(pos, rot, Vector2.ONE)
		Art.ellipse(self, Vector2.ZERO, 16, 44, Color("#4f9a5c"))
		draw_rect(Rect2(-7, -30, 4, 4), Art.GOLD)
		draw_rect(Rect2(3, -30, 4, 4), Art.GOLD)
		draw_set_transform(pos, rot - jaw, Vector2.ONE)
		draw_rect(Rect2(-8, -70, 16, 32), green)
		draw_set_transform(pos, rot + jaw, Vector2.ONE)
		draw_rect(Rect2(-8, -70, 16, 32), green)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 冒煙
	if t > CAR_STOP:
		for i in 6:
			var a := 0.5 - fmod(t - CAR_STOP + i * 0.3, 2.0) / 4.0
			var p := Vector2(car_x + 20.0 + sin(t * 2.0 + i) * 8.0, car_y - 50.0 - fmod((t - CAR_STOP) * 30.0 + i * 14.0, 90.0))
			draw_circle(p, 10.0 + i, Color(0.78, 0.75, 0.86, a))
