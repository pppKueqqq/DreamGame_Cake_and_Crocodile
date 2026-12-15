class_name Hud
extends Control
## 上方的資訊列（金額、剩餘獎金、時間）和下方的提示文字。

@onready var _me: Label = %Me
@onready var _rival: Label = %Rival
@onready var _bounties: Label = %Bounties
@onready var _time: Label = %Time
@onready var _hint: Label = %Hint


func refresh(game: Game) -> void:
	var me := game.local_courier()
	if me == null:
		return
	var rival := game.nearest_rival(me)
	_me.text = "%s（%s）$%d" % [me.display_name, me.job.display_name, me.money]
	if rival != null:
		_rival.text = "%s（%s）$%d" % [rival.display_name, rival.job.display_name, rival.money]
	_bounties.text = "剩餘獎金 %d 份" % game.bounties_left
	var s := ceili(game.time_left)
	_time.text = "剩餘 %d:%02d" % [s / 60, s % 60]
	_hint.text = hint_text(game, me, rival)


static func action_word() -> String:
	return "右下角按鈕" if DisplayServer.is_touchscreen_available() else "空白鍵"


func hint_text(game: Game, me: Courier, rival: Courier) -> String:
	var cfg := game.config
	var act := action_word()
	if me.hospital > 0.0:
		return "在診所包紮中……"
	if me.stun > 0.0:
		return "站起來……"
	if me.hold == Courier.Hold.CAKE:
		if game.map.is_balcony(me.position):
			return "放上中間的交貨餐桌！鱷魚聞得到蛋糕。被追上就按%s把蛋糕砸到對手腳邊。" % act
		return "慢慢走進洋房，爬上 3 樓陽台。急轉彎或撞牆蛋糕會晃，晃過頭就掉。"
	if me.hold == Courier.Hold.CRUST:
		if me.money < cfg.cream_price:
			return "錢不夠買奶油，按%s把餅皮丟掉，去撲對手吧。" % act
		return "去奶油台抹奶油（$%d）。" % cfg.cream_price
	if rival != null and rival.hold == Courier.Hold.CAKE:
		return "對手捧著蛋糕！追上去按%s飛撲，把它撞掉。或者先去做你自己的。" % act
	if me.money < cfg.crust_price:
		return "沒錢買材料了，去撲對手的蛋糕，讓對手也賺不到。"
	var t := "去山腳廚房買材料做蛋糕（$%d）。" % cfg.cake_cost()
	if not me.has_car:
		t += "有 $%d 也可以先去車行買車，戶外跑更快、蛋糕不會晃。" % cfg.car_price
	return t
