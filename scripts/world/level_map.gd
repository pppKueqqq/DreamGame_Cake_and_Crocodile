class_name LevelMap
extends RefCounted
## 地圖：用文字畫的格子地圖，一個字元是一格（32×32 像素）。
##
## 字元說明：
##   #  牆                .  草地（戶外）        T  樹
##   k  山腳廚房（戶外）  P  餅皮台（麵粉）      M  奶油台
##   G  車行              X  被咬壞的外送車      r  山路（戶外）
##   1 2 3  洋房 1／2／3 樓地板                  s  樓梯
##   b  3 樓大陽台        D  交貨餐桌            ^  陽台外的懸崖
##
## 想改地圖時，改下面三塊文字就好：左邊山腳、中間洋房、右邊陽台，
## 每一列長度要固定（13、8、8 個字）。

const TILE := 32

const OUTSIDE := [
	"#T..T..T...T.",
	"#..T....T....",
	"#T....T....T.",
	"#...T....T...",
	"#.T.....T....",
	"#....T......T",
	"#.T......T...",
	"#kkkkkk..T...",
	"#kPkkMk......",
	"#kkkkkk...T..",
	"#kPkkMk......",
	"#kkkkkk....T.",
	"#.......G..T.",
	"#.XX.........",
	"#.XX.....T...",
	"#rrrrrrrrrrrr",
]
const MANSION := [
	"33333333", "3#3##3#3", "33333333", "3#33#333", "33333333", "#s####s#",
	"22222222", "2##2#2#2", "22222222", "2#22##22", "##s##s##",
	"11111111", "1#1##1#1", "11111111", "1##11#11", "11111111",
]
const BALCONY := [
	"#bbbbbb#", "3bbbbbb#", "3bbbbbb#", "3bbbbbb#", "#bbDDbb#", "#bbbbbb#",
	"#bbbbbb#", "#bbbbbb#", "#bbbbbb#", "#^^^^^^#", "#^^^^^^#", "#^^^^^^#",
	"#^^^^^^#", "#^^^^^^#", "#^^^^^^#", "#^^^^^^#",
]
## 洋房入口在山腳區那一列的第幾列（這一格改成 1 樓地板）。
const ENTRANCE_ROW := 13

## 玩家出生點（格子座標），最多支援 6 人。
const SPAWN_CELLS := [
	Vector2i(4, 12), Vector2i(5, 13), Vector2i(3, 12),
	Vector2i(6, 12), Vector2i(3, 13), Vector2i(4, 13),
]

var rows: PackedStringArray = []
var width := 0
var height := 0
## 各種料理台的中心點：&"crust"、&"cream"、&"garage"。
var stations := {&"crust": [], &"cream": [], &"garage": []}
## 陽台上每一格的中心點（鱷魚只能在這些格子走）。
var balcony_cells: Array[Vector2] = []
var table_pos := Vector2(26 * TILE, 5 * TILE + 16)
var hospital_pos := Vector2(6 * TILE + 16, 13 * TILE + 16)
var truck_cell := Vector2i(2, 14)


func _init() -> void:
	var full_width: int = String(OUTSIDE[0]).length() + 1 + String(MANSION[0]).length() + String(BALCONY[0]).length()
	rows.append("#".repeat(full_width))
	for i in OUTSIDE.size():
		rows.append(OUTSIDE[i] + ("1" if i == ENTRANCE_ROW else "#") + MANSION[i] + BALCONY[i])
	rows.append("#".repeat(full_width))
	width = full_width
	height = rows.size()
	for y in height:
		for x in width:
			var c := cell(x, y)
			match c:
				"P":
					stations[&"crust"].append(cell_center(x, y))
				"M":
					stations[&"cream"].append(cell_center(x, y))
				"G":
					stations[&"garage"].append(cell_center(x, y))
				"b":
					balcony_cells.append(cell_center(x, y))


func cell(x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= width or y >= height:
		return "#"
	return rows[y][x]


func tile_at(p: Vector2) -> String:
	return cell(floori(p.x / TILE), floori(p.y / TILE))


func cell_center(x: int, y: int) -> Vector2:
	return Vector2(x * TILE + TILE / 2.0, y * TILE + TILE / 2.0)


func spawn_point(index: int) -> Vector2:
	var c: Vector2i = SPAWN_CELLS[index % SPAWN_CELLS.size()]
	return cell_center(c.x, c.y)


static func is_solid(c: String) -> bool:
	return "#TXPMD^G".contains(c)


static func is_outdoor(c: String) -> bool:
	return ".rk".contains(c)


func is_balcony(p: Vector2) -> bool:
	return tile_at(p) == "b"


func nearest_station(kind: StringName, from: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var best_d := INF
	for s: Vector2 in stations[kind]:
		var d := from.distance_to(s)
		if d < best_d:
			best_d = d
			best = s
	return best


func near_station(kind: StringName, p: Vector2, radius := 38.0) -> bool:
	for s: Vector2 in stations[kind]:
		if p.distance_to(s) < radius:
			return true
	return false


## 找路：從 from 走向 goal，回傳下一個要走去的格子中心。
## 如果目標本身走不到（例如料理台本身是實心的），會走到離它最近的格子。
func next_step(from: Vector2, goal: Vector2) -> Vector2:
	var sx := floori(from.x / TILE)
	var sy := floori(from.y / TILE)
	var start := sy * width + sx
	var gx := goal.x / TILE - 0.5
	var gy := goal.y / TILE - 0.5
	var prev := PackedInt32Array()
	prev.resize(width * height)
	prev.fill(-1)
	var seen := PackedByteArray()
	seen.resize(width * height)
	if start < 0 or start >= width * height:
		return goal
	seen[start] = 1
	var queue := PackedInt32Array([start])
	var best := start
	var best_d := INF
	var i := 0
	while i < queue.size():
		var n := queue[i]
		i += 1
		var x := n % width
		var y := n / width
		var d := Vector2(x - gx, y - gy).length()
		if d < best_d:
			best_d = d
			best = n
		for dir: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := x + dir.x
			var ny := y + dir.y
			if is_solid(cell(nx, ny)):
				continue
			var m := ny * width + nx
			if seen[m] == 0:
				seen[m] = 1
				prev[m] = n
				queue.append(m)
	if best == start:
		return goal
	var step := best
	while prev[step] != -1 and prev[step] != start:
		step = prev[step]
	return cell_center(step % width, step / width)
