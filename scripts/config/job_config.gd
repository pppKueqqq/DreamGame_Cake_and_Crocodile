class_name JobConfig
extends Resource
## 職業設定。在 Godot 編輯器裡點 data/jobs/ 底下的 .tres 檔，
## 右邊的「屬性面板」就能直接改數字，不用碰程式。

## 程式內部用的代號（英文，不要有空白）。
@export var id: StringName = &"baker"
## 遊戲裡顯示的名稱。
@export var display_name: String = "蛋糕師"
## 移動速度倍率：1 是標準，0.9 代表慢 10%，1.12 代表快 12%。
@export_range(0.5, 2.0, 0.01) var move_mult: float = 1.0
## 做蛋糕時間倍率：越小做越快。0.6 代表只要 60% 的時間。
@export_range(0.2, 3.0, 0.01) var make_mult: float = 1.0


## 選職業畫面上的一句說明，會依照數值自動算出百分比。
func describe() -> String:
	var parts: PackedStringArray = []
	if make_mult < 1.0:
		parts.append("做蛋糕快 %d%%" % roundi((1.0 - make_mult) * 100.0))
	elif make_mult > 1.0:
		parts.append("做蛋糕慢 %d%%" % roundi((make_mult - 1.0) * 100.0))
	if move_mult < 1.0:
		parts.append("走路慢 %d%%" % roundi((1.0 - move_mult) * 100.0))
	elif move_mult > 1.0:
		parts.append("跑得快 %d%%" % roundi((move_mult - 1.0) * 100.0))
	return "，".join(parts)
