class_name Game
extends Node2D
## 一場比賽的所有規則：移動、撞人、做蛋糕、送蛋糕、鱷魚、金錢、計時。
##
## 每一格物理時間（1/60 秒）會：
##   1. 跟每個角色的控制者（玩家／電腦／之後的網路玩家）要一個 CourierInput
##   2. 用同一套規則更新整個世界
## 這樣之後做「房間代碼」線上連線時，讓主機跑這份規則、
## 其他人只送 CourierInput 過來就可以了。

## 有事情發生時要顯示的一句話（例如「撲倒對手！」）。
signal announced(text: String)
## 比賽結束。result 有 reason（原因）與 ranking（依金額排序的 Courier 陣列）。
signal match_finished(result: Dictionary)

@export var config: GameConfig = preload("res://data/game_config.tres")

var map := LevelMap.new()
var couriers: Array[Courier] = []
var crocs: Array[Crocodile] = []
## 被砸出去、正在飛的蛋糕：{pos, vel, t, owner}
var projectiles: Array[Dictionary] = []
## 掉在地上的蛋糕：{pos, t}
var splats: Array[Dictionary] = []
## 小碎屑特效：{pos, vel, life, color}
var particles: Array[Dictionary] = []
## 陽台上的撞擊聲（鱷魚聽得到）。
var noise_pos := Vector2.ZERO
var noise_time := 0.0
var time_left := 0.0
var bounties_left := 0
var running := false
var rng := RandomNumberGenerator.new()

var _shake := 0.0
var _clock := 0.0

@onready var map_view: MapView = $MapView
@onready var ground_fx: Node2D = $GroundFx
@onready var actors: Node2D = $Actors
@onready var top_fx: Node2D = $TopFx


func _ready() -> void:
	map_view.setup(map, config)
	ground_fx.draw.connect(_draw_ground_fx)
	top_fx.draw.connect(_draw_top_fx)


## 開始一場比賽。players 每一項是一個 Dictionary：
##   name（顯示名稱）、job（職業 id）、controller（CourierController）、
##   color、hat_color、local（是不是本機玩家）
func start_match(players: Array[Dictionary]) -> void:
	for child in actors.get_children():
		child.queue_free()
	couriers.clear()
	crocs.clear()
	projectiles.clear()
	splats.clear()
	particles.clear()
	noise_time = 0.0
	_shake = 0.0
	rng.randomize()
	time_left = config.match_seconds
	bounties_left = config.bounty_count

	for i in players.size():
		var p := players[i]
		var c := Courier.new()
		c.display_name = p.name
		c.job = config.get_job(p.job)
		c.controller = p.controller
		c.controller.reset()
		c.body_color = p.color
		c.hat_color = p.hat_color
		c.is_local = p.local
		c.money = config.start_money
		c.position = map.spawn_point(i)
		if c.controller is AIController:
			c.steady_hands = true
			c.speed_handicap = config.ai_speed_mult
			var ai: AIController = c.controller
			ai.wants_car = rng.randf() < config.ai_buy_car_chance
		actors.add_child(c)
		couriers.append(c)

	var cells := map.balcony_cells
	for i in config.croc_count:
		var croc := Crocodile.new()
		croc.game = self
		croc.position = cells[(3 + i * 37) % cells.size()]
		croc.target = croc.position
		croc.nap = i * 2.5
		actors.add_child(croc)
		crocs.append(croc)

	running = true
	announced.emit("開始！去廚房買材料做蛋糕")


func local_courier() -> Courier:
	for c in couriers:
		if c.is_local:
			return c
	return couriers[0] if not couriers.is_empty() else null


func nearest_rival(me: Courier) -> Courier:
	var best: Courier = null
	var best_d := INF
	for c in couriers:
		if c == me:
			continue
		var d := me.position.distance_to(c.position)
		if d < best_d:
			best_d = d
			best = c
	return best


func _physics_process(delta: float) -> void:
	if running:
		step(delta)


func _process(delta: float) -> void:
	_clock += delta
	_shake = maxf(0.0, _shake - delta)
	position = Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)) if _shake > 0.0 else Vector2.ZERO
	ground_fx.queue_redraw()
	top_fx.queue_redraw()


## 世界前進一格。
func step(dt: float) -> void:
	time_left -= dt
	if time_left <= 0.0:
		time_left = 0.0
		_finish("時間到了。")
		return
	for c in couriers:
		if c.hospital > 0.0:
			c.hospital -= dt
	noise_time = maxf(0.0, noise_time - dt)

	for c in couriers:
		var input := c.controller.get_input(c, self, dt)
		if c.stun <= 0.0 and c.dash <= 0.0:
			_steer(c, input.move, dt)
		if input.action:
			if input.aim != Vector2.ZERO:
				c.facing = input.aim
			_do_action(c)

	for c in couriers:
		_step_courier(c, dt)
		if not running:
			return

	_separate_couriers(dt)
	_step_projectiles(dt)
	for croc in crocs:
		croc.tick(dt)
	for s in splats:
		s.t -= dt
	splats = splats.filter(func(s: Dictionary) -> bool: return s.t > 0.0)
	for q in particles:
		q.pos += q.vel * dt
		q.vel.y += 60.0 * dt
		q.life -= dt
	particles = particles.filter(func(q: Dictionary) -> bool: return q.life > 0.0)


# ---------- 移動 ----------

func _steer(c: Courier, dir: Vector2, dt: float) -> void:
	var cake := c.hold == Courier.Hold.CAKE
	var max_speed := config.cake_walk_speed if cake else config.walk_speed
	max_speed *= c.speed_handicap * c.job.move_mult
	var tile := map.tile_at(c.position)
	var drive := c.has_car and LevelMap.is_outdoor(tile)
	if drive:
		max_speed *= config.car_speed_mult
	if cake and tile == "s":
		max_speed *= config.stairs_cake_mult
	var follow := minf(1.0, (3.5 if cake else 10.0) * dt)
	var old := c.velocity
	c.velocity += (dir * max_speed - c.velocity) * follow
	if cake and not c.steady_hands and not drive:
		var accel := (c.velocity - old).length() / dt
		c.tilt += maxf(0.0, accel - config.wobble_accel_threshold) / config.wobble_accel_scale * dt
	if dir.length() > 0.05:
		c.facing = dir.normalized()


func _blocked(p: Vector2) -> bool:
	var r := Courier.RADIUS
	for d: Vector2 in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
		if LevelMap.is_solid(map.tile_at(p + d)):
			return true
	return false


## 照速度移動並處理撞牆，回傳撞牆的力道（用來讓蛋糕晃）。
func _move(c: Courier, dt: float) -> float:
	var bump := 0.0
	var nx := c.position.x + c.velocity.x * dt
	if not _blocked(Vector2(nx, c.position.y)):
		c.position.x = nx
	else:
		bump = absf(c.velocity.x)
		c.velocity.x = 0.0
	var ny := c.position.y + c.velocity.y * dt
	if not _blocked(Vector2(c.position.x, ny)):
		c.position.y = ny
	else:
		bump = maxf(bump, absf(c.velocity.y))
		c.velocity.y = 0.0
	return bump


func _separate_couriers(dt: float) -> void:
	for i in couriers.size():
		for j in range(i + 1, couriers.size()):
			var a := couriers[i]
			var b := couriers[j]
			var d := a.position.distance_to(b.position)
			if d >= 22.0 or d <= 0.0 or a.dash > 0.0 or b.dash > 0.0:
				continue
			var u := (a.position - b.position) / d
			var o := (22.0 - d) / 2.0
			if not _blocked(a.position + u * o):
				a.position += u * o
			if not _blocked(b.position - u * o):
				b.position -= u * o
			for e in [a, b]:
				if e.hold == Courier.Hold.CAKE:
					e.tilt += 0.6 * dt


# ---------- 每個角色的規則 ----------

func _step_courier(c: Courier, dt: float) -> void:
	c.dash_cooldown -= dt
	if c.stun > 0.0:
		c.stun -= dt
		c.velocity *= 1.0 - minf(1.0, 5.0 * dt)
	elif c.dash > 0.0:
		c.dash -= dt
		if c.dash <= 0.0:
			c.velocity *= 0.3
			c.stun = 0.25

	var bump := _move(c, dt)
	c.driving = c.has_car and LevelMap.is_outdoor(map.tile_at(c.position))

	if c.hold == Courier.Hold.CAKE:
		if bump > 45.0:
			c.tilt += bump / (400.0 if c.steady_hands else config.wobble_bump_scale)
		c.tilt = maxf(0.0, c.tilt - config.wobble_recover_per_sec * dt)
		if c.tilt >= 1.0:
			_drop(c, "晃太大，蛋糕掉了！")

	if c.dash > 0.0:
		for o in couriers:
			if o != c and o.stun <= 0.0 and c.position.distance_to(o.position) < 24.0:
				_hit(o, c)
				break

	_step_stations(c, dt)

	if c.hold == Courier.Hold.CAKE and c.position.distance_to(map.table_pos) < 52.0:
		c.hold = Courier.Hold.NONE
		c.tilt = 0.0
		c.delivered += 1
		c.money += config.bounty_reward
		bounties_left -= 1
		_puff(map.table_pos, Art.GOLD, 30)
		if bounties_left <= 0:
			_finish("所有獎金都被領走了。")
			return
		announced.emit("%s領走一份獎金 +$%d！" % [c.display_name, config.bounty_reward])


func _step_stations(c: Courier, dt: float) -> void:
	var make := c.job.make_mult
	var ctrl := c.controller
	var can_work := c.stun <= 0.0
	if can_work and c.hold == Courier.Hold.NONE and map.near_station(&"crust", c.position) and ctrl.allows_station(&"crust"):
		if c.money < config.crust_price:
			c.progress = 0.0
			return
		c.progress_total = config.crust_seconds * make
		c.progress += dt
		if c.progress >= c.progress_total:
			c.hold = Courier.Hold.CRUST
			c.progress = 0.0
			c.money -= config.crust_price
			if c.is_local:
				announced.emit("買了麵粉，餅皮好了 -$%d" % config.crust_price)
	elif can_work and c.hold == Courier.Hold.CRUST and map.near_station(&"cream", c.position) and ctrl.allows_station(&"cream"):
		if c.money < config.cream_price:
			c.progress = 0.0
			return
		c.progress_total = config.cream_seconds * make
		c.progress += dt
		if c.progress >= c.progress_total:
			c.hold = Courier.Hold.CAKE
			c.progress = 0.0
			c.tilt = 0.0
			c.money -= config.cream_price
			_puff(c.position, Art.PINK, 10)
			if c.is_local:
				announced.emit("蛋糕完成！-$%d，小心慢慢走" % config.cream_price)
	elif can_work and not c.has_car and c.hold == Courier.Hold.NONE and c.money >= config.car_price \
			and map.near_station(&"garage", c.position) and ctrl.allows_station(&"garage"):
		c.progress_total = config.car_buy_seconds
		c.progress += dt
		if c.progress >= c.progress_total:
			c.has_car = true
			c.progress = 0.0
			c.money -= config.car_price
			_puff(c.position, Art.GOLD, 14)
			announced.emit("%s買了一台車！" % c.display_name)
	else:
		c.progress = 0.0


# ---------- 動作：飛撲／砸蛋糕／丟餅皮 ----------

func _do_action(c: Courier) -> void:
	if c.stun > 0.0 or c.dash > 0.0:
		return
	if c.hold == Courier.Hold.CAKE:
		projectiles.append({pos = c.position + c.facing * 14.0, vel = c.facing * config.throw_speed, t = 0.55, owner = c})
		c.hold = Courier.Hold.NONE
		c.tilt = 0.0
		if c.is_local:
			announced.emit("把蛋糕砸出去了！")
		return
	if c.hold == Courier.Hold.CRUST:
		c.hold = Courier.Hold.NONE
		c.progress = 0.0
		if c.is_local:
			announced.emit("把餅皮丟了")
		return
	if c.dash_cooldown > 0.0:
		return
	c.dash = config.dash_seconds
	c.dash_cooldown = config.dash_cooldown
	c.velocity = c.facing * config.dash_speed
	if map.is_balcony(c.position):
		_make_noise(c.position, 1.5)


func _hit(victim: Courier, attacker: Courier) -> void:
	var had := victim.hold
	_drop(victim, "的蛋糕被撞掉了！")
	if had == Courier.Hold.CRUST and victim.is_local:
		announced.emit("餅皮被撞掉了")
	elif had == Courier.Hold.NONE:
		announced.emit("%s撲倒了%s！" % [attacker.display_name, victim.display_name])
	victim.stun = config.knock_stun_seconds
	victim.velocity = attacker.facing * 280.0
	attacker.dash = 0.0
	attacker.velocity *= 0.2
	_shake = 0.25
	_make_noise(victim.position, 2.0)
	_puff(victim.position, Art.GOLD, 10)


func _drop(c: Courier, why := "") -> void:
	if c.hold == Courier.Hold.CAKE:
		_splat(c.position + c.facing * 10.0)
		if why != "":
			announced.emit(c.display_name + why)
	c.hold = Courier.Hold.NONE
	c.tilt = 0.0
	c.progress = 0.0


func _step_projectiles(dt: float) -> void:
	var alive: Array[Dictionary] = []
	for q in projectiles:
		q.t -= dt
		var next: Vector2 = q.pos + q.vel * dt
		if LevelMap.is_solid(map.tile_at(next)) or q.t <= 0.0:
			_splat(q.pos)
			continue
		q.pos = next
		var hit_someone := false
		for o in couriers:
			if o == q.owner or o.position.distance_to(q.pos) >= 20.0:
				continue
			var had := o.hold
			_splat(o.position)
			_drop(o)
			o.stun = 0.8
			var msg := "%s用蛋糕砸中了%s！" % [q.owner.display_name, o.display_name]
			if had == Courier.Hold.CAKE:
				msg += "手上的蛋糕也掉了"
			announced.emit(msg)
			hit_someone = true
			break
		if not hit_someone:
			alive.append(q)
	projectiles = alive


## 被鱷魚咬到：丟掉手上的東西、付醫藥費、回山腳診所躺一下。
func send_to_hospital(c: Courier) -> void:
	_drop(c)
	_puff(c.position, Art.MINT, 14)
	_shake = 0.3
	c.money -= config.hospital_fee
	c.position = map.hospital_pos
	c.velocity = Vector2.ZERO
	c.dash = 0.0
	c.stun = config.hospital_seconds
	c.hospital = config.hospital_seconds
	if c.is_local:
		announced.emit("被鱷魚咬傷送醫！醫藥費 -$%d" % config.hospital_fee)
	else:
		announced.emit("%s被鱷魚咬傷送醫了 -$%d" % [c.display_name, config.hospital_fee])


func _make_noise(p: Vector2, seconds: float) -> void:
	noise_pos = p
	noise_time = seconds


func _splat(p: Vector2) -> void:
	splats.append({pos = p, t = 7.0})
	_puff(p, Art.CREAM, 14)
	_puff(p, Art.PINK, 8)


func _puff(p: Vector2, color: Color, count: int) -> void:
	for i in count:
		particles.append({
			pos = p,
			vel = Vector2(rng.randf_range(-80, 80), rng.randf_range(-80, 80) - 30.0),
			life = 0.6 + rng.randf() * 0.5,
			color = color,
		})


func _finish(reason: String) -> void:
	running = false
	var ranking := couriers.duplicate()
	ranking.sort_custom(func(a: Courier, b: Courier) -> bool: return a.money > b.money)
	match_finished.emit({reason = reason, ranking = ranking})


# ---------- 特效繪製 ----------

func _draw_ground_fx() -> void:
	var me := local_courier()
	if me != null and me.hold == Courier.Hold.CAKE:
		var a := 0.25 + sin(_clock * 5.0) * 0.15
		ground_fx.draw_circle(map.table_pos, 48, Color(1.0, 0.83, 0.43, a))
	for s in splats:
		var alpha := minf(1.0, s.t / 2.0)
		var p: Vector2 = s.pos
		var cream := Color(Art.CREAM, alpha)
		ground_fx.draw_circle(p, 12, cream)
		ground_fx.draw_circle(p + Vector2(9, 5), 7, cream)
		ground_fx.draw_circle(p + Vector2(-8, 6), 6, cream)
		ground_fx.draw_circle(p + Vector2(2, -2), 5, Color(Art.PINK, alpha))


func _draw_top_fx() -> void:
	for q in projectiles:
		Art.cake(top_fx, q.pos, 1.0, _clock * 12.0)
	for q in particles:
		var col: Color = q.color
		col.a = clampf(q.life, 0.0, 1.0)
		top_fx.draw_rect(Rect2(q.pos - Vector2(2, 2), Vector2(4, 4)), col)
