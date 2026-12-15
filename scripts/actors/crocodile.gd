class_name Crocodile
extends Node2D
## 陽台上的鱷魚。會打瞌睡；醒著時聞得到附近的蛋糕、聽得到撞擊聲，
## 也會衝去吃掉在地上的蛋糕。咬到人就送醫。

var game: Game
var target := Vector2.ZERO
var wander_time := 0.0
var bite_cooldown := 1.0
## 大於 0 代表正在打瞌睡（剩幾秒），小於 0 代表醒著多久了。
var nap := 0.0
var angle := 0.0


func tick(delta: float) -> void:
	var cfg := game.config
	var map := game.map
	bite_cooldown -= delta
	wander_time -= delta
	nap -= delta
	if nap < -cfg.croc_awake_seconds:
		nap = cfg.croc_nap_seconds

	var goal := Vector2.INF
	var speed := cfg.croc_wander_speed
	var balcony_splats: Array[Vector2] = []
	for s in game.splats:
		if map.is_balcony(s.pos):
			balcony_splats.append(s.pos)
	if not balcony_splats.is_empty():
		goal = _nearest(balcony_splats)
		speed = cfg.croc_splat_speed
	elif game.noise_time > 0.0 and map.is_balcony(game.noise_pos):
		goal = game.noise_pos
		speed = cfg.croc_noise_speed
	elif nap > 0.0:
		goal = position
	else:
		var smells: Array[Vector2] = []
		for c in game.couriers:
			if c.hold == Courier.Hold.CAKE and map.is_balcony(c.position) \
					and c.position.distance_to(position) < cfg.croc_smell_range:
				smells.append(c.position)
		if not smells.is_empty():
			goal = _nearest(smells)
			speed = cfg.croc_chase_speed
	if goal == Vector2.INF:
		if wander_time <= 0.0 or target.distance_to(position) < 8.0:
			target = map.balcony_cells[game.rng.randi() % map.balcony_cells.size()]
			wander_time = 3.0
		goal = target

	var d := goal - position
	if d.length() > 4.0:
		var step := d.normalized() * speed * delta
		angle = d.angle()
		if map.tile_at(position + Vector2(step.x + signf(step.x) * 14.0, 0)) == "b":
			position.x += step.x
		else:
			wander_time = 0.0
		if map.tile_at(position + Vector2(0, step.y + signf(step.y) * 14.0)) == "b":
			position.y += step.y
		else:
			wander_time = 0.0

	# 在地上蛋糕旁邊就吃掉它
	for s in game.splats:
		if s.pos.distance_to(position) < 22.0:
			s.t -= delta * 2.5

	if bite_cooldown > 0.0 or (nap > 0.0 and game.splats.is_empty()):
		return
	for c in game.couriers:
		if c.hospital <= 0.0 and c.position.distance_to(position) < 26.0:
			bite_cooldown = cfg.croc_bite_cooldown
			game.send_to_hospital(c)
			break


func _nearest(points: Array[Vector2]) -> Vector2:
	var best := points[0]
	for p in points:
		if p.distance_to(position) < best.distance_to(position):
			best = p
	return best


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if nap > 0.0:
		Art.text(self, Vector2(14, -20), "z z", 12, Art.INK)
	var open := bite_cooldown > game.config.croc_bite_cooldown - 0.5 if game else false
	draw_set_transform(Vector2.ZERO, angle + PI / 2.0, Vector2.ONE)
	Art.ellipse(self, Vector2(2, 2), 11, 28, Color(0, 0, 0, 0.25))
	var dark := Color("#3d7d49")
	draw_colored_polygon(PackedVector2Array([Vector2(-6, 10), Vector2(0, 32), Vector2(6, 10)]), dark)
	Art.ellipse(self, Vector2.ZERO, 10, 18, Color("#4f9a5c"))
	for leg: Vector2 in [Vector2(-11, -8), Vector2(11, -8), Vector2(-11, 8), Vector2(11, 8)]:
		draw_rect(Rect2(leg - Vector2(3, 3), Vector2(6, 6)), dark)
	draw_rect(Rect2(-6, -30, 12, 16), Color("#5fb06c"))
	if open:
		draw_rect(Rect2(-4, -30, 8, 10), Color("#b8344e"))
	draw_rect(Rect2(-6, -28, 2, 3), Color.WHITE)
	draw_rect(Rect2(4, -28, 2, 3), Color.WHITE)
	draw_rect(Rect2(-7, -16, 4, 4), Art.GOLD)
	draw_rect(Rect2(3, -16, 4, 4), Art.GOLD)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
