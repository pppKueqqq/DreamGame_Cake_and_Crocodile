class_name CourierInput
extends RefCounted
## 一個角色在這一格時間（約 1/60 秒）想做的事。
## 不管是本機玩家、電腦、還是之後的線上玩家，都只是產生這個小包裹，
## 遊戲規則（Game）只看它來移動角色。之後做線上連線時，
## 只要把這個包裹透過網路送給主機即可。

## 想走的方向，長度 0 到 1。
var move := Vector2.ZERO
## 這一格有沒有按下「飛撲／砸蛋糕」。
var action := false
## 按下動作時想面對的方向（電腦用來瞄準），零向量代表不改。
var aim := Vector2.ZERO
