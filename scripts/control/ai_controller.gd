class_name AIController
extends CourierController
## 電腦對手。每 0.2 秒想一次要做什麼，再用找路走過去。
## 想法很單純：有錢就做蛋糕送上去；對手捧著蛋糕就去撲；沒錢了就專心搗亂。

const THINK_INTERVAL := 0.2

var wants_car := false

var _think := 1.5
var _mode: StringName = &""
var _goal_point := Vector2.ZERO
var _goal_courier: Courier = null
var _has_goal := false
var _next := Vector2.ZERO
var _wait := 0.0


func reset() -> void:
	_think = 1.5
	_mode = &""
	_has_goal = false
	_goal_courier = null
	_wait = 0.0


func allows_station(kind: StringName) -> bool:
	return _mode == kind


func _goal() -> Vector2:
	if _goal_courier != null:
		return _goal_courier.position
	return _goal_point


func _set_point(p: Vector2, mode: StringName) -> void:
	_goal_point = p
	_goal_courier = null
	_mode = mode
	_has_goal = true


func _hunt(target: Courier) -> void:
	_goal_courier = target
	_mode = &"hunt"
	_has_goal = true


func get_input(me: Courier, game: Game, delta: float) -> CourierInput:
	var input := CourierInput.new()
	var rival := game.nearest_rival(me)
	if rival == null:
		return input
	_think -= delta
	if _think > THINK_INTERVAL and not _has_goal:
		return input  # 開場先愣一下，給玩家一點領先
	if _think <= 0.0:
		_think = THINK_INTERVAL
		_decide(me, game, rival, input)
		_next = game.map.next_step(me.position, _goal())
	if me.stun > 0.0 or me.dash > 0.0 or not _has_goal:
		return input

	# 捧著蛋糕到陽台附近時，醒著的鱷魚太近就先退開等一下
	if me.hold == Courier.Hold.CAKE and me.position.x > 19 * LevelMap.TILE:
		var croc := _nearest_awake_croc(me, game, 120.0)
		if croc != null and _wait < 9.0:
			_wait += delta
			input.move = (me.position - croc.position).normalized()
			return input
		if croc == null:
			_wait = maxf(0.0, _wait - delta)

	var goal := _goal()
	var dir := Vector2.ZERO
	var at_station := _mode == &"crust" or _mode == &"cream" or _mode == &"garage"
	if not (at_station and me.position.distance_to(goal) < 34.0):
		var close_hunt := _mode == &"hunt" and me.position.distance_to(rival.position) < 60.0
		var target := goal if close_hunt else _next
		dir = target - me.position
	# 離鱷魚遠一點
	for croc in game.crocs:
		var d := me.position.distance_to(croc.position)
		if d < 70.0 and d > 0.0:
			dir += (me.position - croc.position) / d * 1.5 * (70.0 - d)
	if dir.length() > 2.0:
		input.move = dir.normalized()

	if _mode == &"hunt" and me.position.distance_to(rival.position) < 78.0 \
			and me.dash_cooldown <= 0.0 and rival.stun <= 0.0 and rival.hospital <= 0.0:
		input.action = true
		input.aim = (rival.position - me.position).normalized()
	return input


func _decide(me: Courier, game: Game, rival: Courier, input: CourierInput) -> void:
	var cfg := game.config
	var map := game.map
	if me.hold == Courier.Hold.CAKE:
		_set_point(map.table_pos, &"deliver")
		# 在陽台被追上時，有機會把蛋糕砸向對手
		if rival.hold == Courier.Hold.NONE and rival.stun <= 0.0 \
				and me.position.distance_to(rival.position) < 80.0 \
				and map.is_balcony(me.position) and game.rng.randf() < 0.35:
			input.action = true
			input.aim = (rival.position - me.position).normalized()
	elif me.hold == Courier.Hold.CRUST and me.money < cfg.cream_price:
		input.action = true  # 錢不夠抹奶油，把餅皮丟掉
		_hunt(rival)
	elif me.hold == Courier.Hold.CRUST:
		_set_point(map.nearest_station(&"cream", me.position), &"cream")
	elif rival.hold == Courier.Hold.CAKE and (me.position.distance_to(rival.position) < 300.0 \
			or rival.position.x > 13 * LevelMap.TILE or me.money < cfg.cake_cost()):
		_hunt(rival)
	elif me.money < cfg.cake_cost():
		_hunt(rival)
	elif wants_car and not me.has_car and me.money >= cfg.car_price + cfg.cake_cost():
		_set_point(map.nearest_station(&"garage", me.position), &"garage")
	else:
		_set_point(map.nearest_station(&"crust", me.position), &"crust")


func _nearest_awake_croc(me: Courier, game: Game, radius: float) -> Crocodile:
	var best: Crocodile = null
	var best_d := radius
	for croc in game.crocs:
		if croc.nap > 0.0:
			continue
		var d := me.position.distance_to(croc.position)
		if d < best_d:
			best_d = d
			best = croc
	return best
