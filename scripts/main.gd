extends Node
## 遊戲流程：開場劇情 → 選職業 → 比賽 → 結果。

enum Phase { INTRO, PICK, PLAY, OVER }

const PLAYER_COLOR := Color("#ff8fb1")
const PLAYER_HAT := Color("#c2456b")
const RIVAL_COLOR := Color("#8fe3c8")
const RIVAL_HAT := Color("#3d8f7a")
const INTRO_END := 5.2

var phase := Phase.INTRO
var intro_time := 0.0
var _shown_line := -1
var _last_job: StringName = &""

@onready var game: Game = $Game
@onready var intro_view: IntroView = $IntroView
@onready var hud: Hud = %Hud
@onready var card: StoryCard = %Card
@onready var toast: Toast = %Toast
@onready var touch_stick: TouchStick = %TouchStick
@onready var action_button: Button = %ActionButton


func _ready() -> void:
	game.announced.connect(toast.show_text)
	game.match_finished.connect(_on_match_finished)
	_enter_intro()


func _intro_lines() -> Array:
	var cfg := game.config
	return [
		[0.0, "山頂的洋房", "山頂住著一對富豪夫婦和他們的獨生女。這天晚上，女兒說她想吃蛋糕，於是他們叫了外送。"],
		[2.6, "咔嚓！", "外送車開到半山腰，水裡衝出一隻鱷魚咬壞了車，外送員也被咬傷送醫。從此再也沒有人敢送。"],
		[INTRO_END, "富豪的懸賞", "「誰能把蛋糕送上 3 樓陽台，就給 $%d 獎金！」一共只有 %d 份。所有人都想搶這筆錢：空手的時候你是獵人，捧著蛋糕的時候你是獵物。" % [cfg.bounty_reward, cfg.bounty_count]],
	]


func _enter_intro() -> void:
	phase = Phase.INTRO
	intro_time = 0.0
	_shown_line = -1
	game.hide()
	hud.hide()
	intro_view.show()
	_set_playing_ui(false)


func _process(delta: float) -> void:
	match phase:
		Phase.INTRO:
			intro_time += delta
			intro_view.t = intro_time
			_update_intro_card()
		Phase.PLAY:
			hud.refresh(game)
			var me := game.local_courier()
			if me != null:
				action_button.text = "砸蛋糕" if me.hold == Courier.Hold.CAKE else "飛撲"


func _update_intro_card() -> void:
	var lines := _intro_lines()
	var k := 0
	for i in lines.size():
		if intro_time >= lines[i][0]:
			k = i
	if k == _shown_line:
		return
	_shown_line = k
	if k == lines.size() - 1:
		card.show_card(lines[k][1], lines[k][2], [["選擇職業", _enter_pick]])
	else:
		card.show_card(lines[k][1], lines[k][2], [["跳過開場", _skip_intro, true]])


func _skip_intro() -> void:
	intro_time = INTRO_END + 0.1


func _enter_pick() -> void:
	phase = Phase.PICK
	var cfg := game.config
	var lines: PackedStringArray = []
	var options := []
	for job in cfg.jobs:
		lines.append("%s：%s。" % [job.display_name, job.describe()])
		options.append([job.display_name, _start.bind(job.id)])
	lines.append("每人起始 $%d。對手會選另一個職業。" % cfg.start_money)
	card.show_card("選擇職業", "\n".join(lines), options)


func _start(job_id: StringName) -> void:
	_last_job = job_id
	var cfg := game.config
	var rival_job := job_id
	for job in cfg.jobs:
		if job.id != job_id:
			rival_job = job.id
			break
	var players: Array[Dictionary] = [
		{name = "你", job = job_id, controller = PlayerController.new(), color = PLAYER_COLOR, hat_color = PLAYER_HAT, local = true},
		{name = "對手", job = rival_job, controller = AIController.new(), color = RIVAL_COLOR, hat_color = RIVAL_HAT, local = false},
	]
	phase = Phase.PLAY
	card.hide()
	intro_view.hide()
	game.show()
	hud.show()
	_set_playing_ui(true)
	game.start_match(players)


func _set_playing_ui(on: bool) -> void:
	touch_stick.enabled = on
	action_button.visible = on and DisplayServer.is_touchscreen_available()


func _on_match_finished(result: Dictionary) -> void:
	phase = Phase.OVER
	_set_playing_ui(false)
	hud.refresh(game)
	var me := game.local_courier()
	var ranking: Array = result.ranking
	var top: Courier = ranking[0]
	var tie: bool = ranking.size() > 1 and (ranking[1] as Courier).money == top.money
	var summary := ""
	for c: Courier in ranking:
		summary += "%s $%d（送達 %d 個）　" % [c.display_name, c.money, c.delivered]
	var title := ""
	var tail := ""
	if tie and top.money == me.money:
		title = "平手"
		tail = "誰也沒贏過誰。"
	elif top == me:
		title = "你最有錢，你贏了！"
		tail = "富豪的女兒吃得很開心。"
	else:
		title = "%s賺得比較多" % top.display_name
		tail = "再挑戰一次？"
	card.show_card(title, "%s\n%s\n%s" % [result.reason, summary.strip_edges(), tail], [
		["同職業再來", _start.bind(_last_job)],
		["換職業", _enter_pick, true],
	])
