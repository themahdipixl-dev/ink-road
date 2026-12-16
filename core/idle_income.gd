class_name IdleIncome
extends RefCounted
## Pure offline income math with clock-change defense. Must NOT read the clock or the save.

const ROUNDING_SLACK: float = 0.000001


## Coins earned between `last_seen` and `now`. Unknown or negative time earns nothing.
static func earned(last_seen: int, now: int, per_sec: float, cap_sec: int) -> int:
	if last_seen <= 0:
		return 0
	return floori(clampi(now - last_seen, 0, cap_sec) * per_sec + ROUNDING_SLACK)


## The next stored timestamp. A clock set back keeps the old value, so the same time is not
## paid twice; a value far in the future (a once-wrong clock) is resynced.
static func next_last_seen(last_seen: int, now: int) -> int:
	if last_seen - now > Constants.CLOCK_RESYNC_SEC:
		return now
	return maxi(last_seen, now)
