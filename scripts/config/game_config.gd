class_name GameConfig
extends Resource
## 遊戲的所有數值都集中在這裡。
## 實際使用的數值存在 data/game_config.tres：在 Godot 編輯器的「檔案系統」面板
## 點兩下那個檔案，右邊屬性面板就能改，存檔後重新開始遊戲就生效。

@export_group("金錢")
## 每個人一開始的錢。
@export var start_money: int = 300
## 每份懸賞獎金。
@export var bounty_reward: int = 400
## 懸賞總共有幾份。全部被領走時遊戲結束。
@export var bounty_count: int = 3
## 買麵粉做餅皮的價錢。
@export var crust_price: int = 20
## 買奶油的價錢。
@export var cream_price: int = 20
## 買車的價錢。
@export var car_price: int = 150
## 被鱷魚咬傷送醫的醫藥費（可以欠錢，變負數）。
@export var hospital_fee: int = 60

@export_group("時間（秒）")
## 一場比賽多長。
@export var match_seconds: float = 300.0
## 做餅皮的標準時間（會再乘上職業倍率）。
@export var crust_seconds: float = 1.0
## 抹奶油的標準時間（會再乘上職業倍率）。
@export var cream_seconds: float = 2.0
## 在車行站多久才買好車。
@export var car_buy_seconds: float = 1.0
## 在診所躺多久。
@export var hospital_seconds: float = 2.5
## 被撲倒後暈多久。
@export var knock_stun_seconds: float = 0.9

@export_group("移動")
## 空手時的速度（像素／秒）。
@export var walk_speed: float = 160.0
## 捧蛋糕時的速度。
@export var cake_walk_speed: float = 96.0
## 開車時（只在戶外）的速度倍率。
@export var car_speed_mult: float = 1.55
## 捧蛋糕走樓梯的速度倍率。
@export var stairs_cake_mult: float = 0.85
## 飛撲的速度。
@export var dash_speed: float = 440.0
## 飛撲持續多久。
@export var dash_seconds: float = 0.24
## 飛撲之後要等多久才能再撲。
@export var dash_cooldown: float = 1.4

@export_group("蛋糕晃動")
## 急轉彎超過這個加速度才會開始晃。
@export var wobble_accel_threshold: float = 300.0
## 急轉彎造成的晃動，越大越不容易晃。
@export var wobble_accel_scale: float = 700.0
## 撞牆造成的晃動，越大越不容易晃。
@export var wobble_bump_scale: float = 220.0
## 每秒自己穩下來多少（晃動值 1 就會掉）。
@export var wobble_recover_per_sec: float = 0.28
## 把蛋糕砸出去的速度。
@export var throw_speed: float = 320.0

@export_group("鱷魚")
## 陽台上有幾隻鱷魚。
@export var croc_count: int = 2
## 閒晃速度。
@export var croc_wander_speed: float = 45.0
## 聞到蛋糕時追人的速度。
@export var croc_chase_speed: float = 68.0
## 衝去吃地上蛋糕的速度。
@export var croc_splat_speed: float = 140.0
## 衝去撞擊聲的速度。
@export var croc_noise_speed: float = 120.0
## 能聞到蛋糕的距離。
@export var croc_smell_range: float = 140.0
## 咬完一口要休息多久。
@export var croc_bite_cooldown: float = 1.6
## 打瞌睡多久。
@export var croc_nap_seconds: float = 4.0
## 醒著多久之後又會打瞌睡。
@export var croc_awake_seconds: float = 4.0

@export_group("電腦對手")
## 電腦的速度倍率，小於 1 會讓電腦比較好對付。
@export_range(0.5, 1.2, 0.01) var ai_speed_mult: float = 0.9
## 電腦會先去買車的機率（0 到 1）。
@export_range(0.0, 1.0, 0.05) var ai_buy_car_chance: float = 0.6

@export_group("職業")
## 可以選的職業清單。
@export var jobs: Array[JobConfig] = []


func cake_cost() -> int:
	return crust_price + cream_price


func get_job(id: StringName) -> JobConfig:
	for job in jobs:
		if job.id == id:
			return job
	return jobs[0] if not jobs.is_empty() else JobConfig.new()
