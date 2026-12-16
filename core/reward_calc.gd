class_name RewardCalc
extends RefCounted
## Coin reward rules for a finished level. Pure functions.
## Must NOT touch GameState, signals or the save.


## First completion: stars and the completion bonus. Better stars on a replay: only the new
## stars. A replay without improvement: a small flat reward. A failed level pays nothing.
static func level_reward(old_stars: int, new_stars: int) -> int:
	if new_stars <= 0:
		return 0
	if old_stars <= 0:
		return new_stars * Constants.COINS_PER_STAR + Constants.COINS_LEVEL_BONUS
	if new_stars > old_stars:
		return (new_stars - old_stars) * Constants.COINS_PER_STAR
	return Constants.COINS_REPLAY
