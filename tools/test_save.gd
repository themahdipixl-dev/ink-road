extends Node
## Persistence check: each run adds coins to the real save and prints the change.
## Run twice: the second "before" must equal the first "after". Dev only.

const TEST_COINS: int = 10


func _ready() -> void:
	var before: int = GameState.coins
	GameState.add_coins(TEST_COINS)
	var stored: int = SaveService.load_data()["coins"]
	print("coins: %d -> %d" % [before, GameState.coins])
	if stored == before + TEST_COINS:
		print("TEST PASS: save")
		get_tree().quit()
	else:
		print("TEST FAIL: save - stored %d" % stored)
		get_tree().quit(1)
