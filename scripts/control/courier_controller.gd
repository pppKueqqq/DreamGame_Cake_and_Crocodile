class_name CourierController
extends RefCounted
## 控制者的共同介面。PlayerController（本機玩家）和 AIController（電腦）都繼承它。
## 之後加線上連線時，可以新增 NetworkController：從網路收到對方的 CourierInput 再回傳。


func get_input(_me: Courier, _game: Game, _delta: float) -> CourierInput:
	return CourierInput.new()


## 站在某種料理台旁邊時，要不要自動開始製作／購買。
## kind 是 &"crust"（餅皮）、&"cream"（奶油）、&"garage"（車行）。
func allows_station(_kind: StringName) -> bool:
	return true


func reset() -> void:
	pass
