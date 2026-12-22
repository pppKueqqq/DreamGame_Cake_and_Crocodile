class_name Art
extends RefCounted
## 共用的顏色、字型和小圖案畫法。目前所有圖都是程式畫的，
## 之後換成美術素材時，只要改各角色的 _draw()。

const FONT: FontFile = preload("res://assets/fonts/jf-openhuninn-2.1.ttf")

const BG := Color("#1d1530")
const BG2 := Color("#271c40")
const INK := Color("#f6eefc")
const DIM := Color("#c3b4d8")
const PINK := Color("#ff8fb1")
const MINT := Color("#8fe3c8")
const GOLD := Color("#ffd36e")
const DARK := Color("#2b1a30")
const CREAM := Color("#fff1f6")
const SKIN := Color("#ffe0c2")
const RED := Color("#e8344e")


static func ellipse(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	ci.draw_colored_polygon(pts, color)


static func half_circle_top(ci: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 15:
		var a := PI + PI * i / 14.0
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	ci.draw_colored_polygon(pts, color)


static func star(ci: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := -PI / 2.0 + PI * i / 4.0
		var rr := r if i % 2 == 0 else r * 0.35
		pts.append(center + Vector2(cos(a), sin(a)) * rr)
	ci.draw_colored_polygon(pts, color)


## 以 pos 為中心畫一行字（pos.y 是文字基線）。
static func text(ci: CanvasItem, pos: Vector2, s: String, size: int, color: Color) -> void:
	var w := FONT.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(FONT, Vector2(pos.x - w / 2.0, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## 畫一個蛋糕。s 是縮放，rot 是旋轉角度（弧度）。
static func cake(ci: CanvasItem, pos: Vector2, s := 1.0, rot := 0.0) -> void:
	ci.draw_set_transform(pos, rot, Vector2(s, s))
	ci.draw_rect(Rect2(-10, -4, 20, 10), CREAM)
	ci.draw_rect(Rect2(-10, -1, 20, 3), PINK)
	ci.draw_rect(Rect2(-10, -7, 20, 4), Color.WHITE)
	ci.draw_circle(Vector2(0, -9), 3, RED)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func crust(ci: CanvasItem, pos: Vector2) -> void:
	ellipse(ci, pos, 10, 6, Color("#e8b86a"))
