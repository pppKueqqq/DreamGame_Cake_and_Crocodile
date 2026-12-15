class_name MapView
extends Node2D
## 畫出靜態的地圖背景（地板、牆、樹、料理台、文字標籤）。
## 只在一開始畫一次，Godot 會把結果快取起來。

var map: LevelMap
var config: GameConfig


func setup(level: LevelMap, cfg: GameConfig) -> void:
	map = level
	config = cfg
	queue_redraw()


func _draw() -> void:
	if map == null:
		return
	var ts := LevelMap.TILE
	for y in map.height:
		for x in map.width:
			_draw_tile(map.cell(x, y), x, y, ts)
	_draw_props(ts)
	_draw_labels(ts)


func _floor_color(c: String, x: int, y: int) -> Color:
	match c:
		".", "T":
			return Color("#356660") if (x * 7 + y * 3) % 5 == 0 else Color("#2f5d5a")
		"k", "P", "M":
			return Color("#f2d9e4") if (x + y) % 2 == 1 else Color("#e6c3d4")
		"1":
			return Color("#8a6040") if x % 2 == 1 else Color("#80583a")
		"2":
			return Color("#a07250") if x % 2 == 1 else Color("#966a49")
		"3":
			return Color("#b88a5f") if x % 2 == 1 else Color("#ad8158")
		"s":
			return Color("#c9a27a")
		"b", "D":
			return Color("#d9b88f") if y % 2 == 1 else Color("#cfae85")
		"r", "X":
			return Color("#4a4458")
		"^":
			return Color("#2b2240")
	return Color("#3b2f4a")


func _draw_tile(c: String, x: int, y: int, ts: int) -> void:
	var px := float(x * ts)
	var py := float(y * ts)
	draw_rect(Rect2(px, py, ts, ts), _floor_color(c, x, y))
	match c:
		"#":
			draw_rect(Rect2(px, py, ts, 6), Color("#4a3c5c"))
		"^":
			var col := Color("#3a2f55")
			draw_colored_polygon(PackedVector2Array([Vector2(px + 2, py + 30), Vector2(px + 12, py + 8), Vector2(px + 22, py + 30)]), col)
			draw_colored_polygon(PackedVector2Array([Vector2(px + 14, py + 30), Vector2(px + 24, py + 14), Vector2(px + 32, py + 30)]), col)
		"s":
			for i in 4:
				draw_rect(Rect2(px, py + i * 8, ts, 3), Color("#8f6a49"))
		"r":
			if x % 2 == 1:
				draw_rect(Rect2(px + 4, py + 14, 22, 4), Color("#d8d0a0"))
		"T":
			draw_circle(Vector2(px + 16, py + 18), 15, Color("#1d3d3a"))
			draw_circle(Vector2(px + 13, py + 14), 10, Color("#24504a"))
		"b":
			draw_rect(Rect2(px, py + ts - 2, ts, 2), Color(0.47, 0.31, 0.2, 0.25))


func _draw_props(ts: int) -> void:
	# 陽台欄杆
	draw_rect(Rect2(23 * ts, 10 * ts - 4, 6 * ts, 4), Art.INK)
	draw_rect(Rect2(29 * ts - 4, ts, 4, 9 * ts), Art.INK)
	# 交貨餐桌（粉紅條紋桌巾）
	var tx := 25.0 * ts
	var ty := 4.0 * ts
	draw_rect(Rect2(tx + 2, ty + 4, 2 * ts - 4, ts + 24), Color("#fff1f6"))
	for i in 4:
		draw_rect(Rect2(tx + 6 + i * 15, ty + 4, 7, ts + 24), Art.PINK)
	draw_rect(Rect2(tx + 2, ty + 4, 2 * ts - 4, 6), Color(1, 1, 1, 0.8))
	# 被咬壞的外送車
	var cx := float(map.truck_cell.x * ts)
	var cy := float(map.truck_cell.y * ts)
	draw_rect(Rect2(cx + 4, cy + 6, 56, 44), Color("#c25b6e"))
	Art.text(self, Vector2(cx + 32, cy + 36), "蛋糕外送", 11, Art.INK)
	draw_rect(Rect2(cx + 12, cy + 12, 40, 10), Color("#8ec6e6"))
	draw_circle(Vector2(cx + 14, cy + 52), 7, Color("#222222"))
	draw_circle(Vector2(cx + 50, cy + 52), 7, Color("#222222"))
	for i in 5:
		draw_line(Vector2(cx + 8 + i * 4, cy + 40), Vector2(cx + 10 + i * 4, cy + 48), Color.WHITE, 2.0)
	# 料理台
	var counter := Color("#7d5f86")
	for s: Vector2 in map.stations[&"crust"]:
		draw_rect(Rect2(s.x - 15, s.y - 15, 30, 30), counter)
		Art.ellipse(self, s, 11, 8, Color("#e8b86a"))
		Art.ellipse(self, s + Vector2(0, -3), 11, 8, Color("#d49a4c"))
	for s: Vector2 in map.stations[&"cream"]:
		draw_rect(Rect2(s.x - 15, s.y - 15, 30, 30), counter)
		draw_circle(s + Vector2(0, 1), 10, Color.WHITE)
		draw_circle(s + Vector2(0, -3), 5, Art.PINK)
	for s: Vector2 in map.stations[&"garage"]:
		draw_rect(Rect2(s.x - 15, s.y - 15, 30, 30), counter)
		draw_rect(Rect2(s.x - 11, s.y - 4, 22, 9), Art.GOLD)
		draw_rect(Rect2(s.x - 6, s.y - 9, 12, 6), Art.GOLD)
		draw_circle(s + Vector2(-6, 6), 3, Color("#222222"))
		draw_circle(s + Vector2(6, 6), 3, Color("#222222"))
	# 診所的十字
	var h := map.hospital_pos
	draw_rect(Rect2(h.x - 4, h.y - 12, 8, 24), Art.INK)
	draw_rect(Rect2(h.x - 12, h.y - 4, 24, 8), Art.INK)
	draw_rect(Rect2(h.x - 2, h.y - 10, 4, 20), Art.RED)
	draw_rect(Rect2(h.x - 10, h.y - 2, 20, 4), Art.RED)


func _draw_labels(ts: int) -> void:
	var dark := Art.DARK
	var light := Color(0.965, 0.933, 0.988, 0.85)
	var crust_s: Array = map.stations[&"crust"]
	var cream_s: Array = map.stations[&"cream"]
	var garage_s: Array = map.stations[&"garage"]
	if not crust_s.is_empty():
		Art.text(self, crust_s[0] + Vector2(0, 28), "餅皮 $%d" % config.crust_price, 13, dark)
	if not cream_s.is_empty():
		Art.text(self, cream_s[0] + Vector2(0, 28), "奶油 $%d" % config.cream_price, 13, dark)
	Art.text(self, Vector2(4 * ts, 8 * ts - 8), "山腳廚房", 15, light)
	Art.text(self, Vector2(18 * ts, 15 * ts + 20), "洋房 1 樓", 15, light)
	Art.text(self, Vector2(18 * ts, 8 * ts + 20), "2 樓", 15, light)
	Art.text(self, Vector2(18 * ts, 3 * ts + 20), "3 樓", 15, light)
	Art.text(self, Vector2(26 * ts, 2 * ts - 10), "3 樓大陽台", 15, dark)
	Art.text(self, Vector2(26 * ts, 6 * ts + 24), "交貨餐桌", 15, dark)
	Art.text(self, Vector2(13 * ts + 16, 13 * ts - 4), "入口", 15, Color(0.965, 0.933, 0.988, 0.6))
	if not garage_s.is_empty():
		Art.text(self, garage_s[0] + Vector2(0, 28), "車行 $%d" % config.car_price, 12, light)
	Art.text(self, map.hospital_pos + Vector2(0, 26), "診所", 12, light)
	Art.text(self, Vector2(3 * ts, 14 * ts - 4), "被咬壞的外送車", 12, light)
