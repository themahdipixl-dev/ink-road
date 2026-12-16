extends Node
## Global signal hub (see docs/REGISTRY.md). Must NOT hold state or logic.

@warning_ignore_start("unused_signal")
signal level_started(level_id: int)
signal level_completed(level_id: int, stars: int, stats: Dictionary)
signal level_failed(level_id: int, reason: String) # "budget" | "time"
signal road_built(road_id: int, a_id: String, b_id: String, cost: int)
signal road_removed(road_id: int)
signal caravan_spawned(caravan_id: int)
signal caravan_arrived(caravan_id: int)
signal goods_delivered(node_id: String, good: String, amount: int)
signal order_progress(good: String, current: int, target: int)
signal goal_progress(good: String, current: int, target: int)
signal level_time_changed(seconds_left: int)
signal pause_requested(paused: bool)
signal restart_requested
signal budget_changed(left: int)
signal coins_changed(total: int)
signal stars_changed(total: int)
signal ad_shown(placement: String)
signal ad_reward_granted(placement: String)
signal purchase_completed(product_id: String)
signal language_changed(code: String)
signal scene_change_requested(scene_path: String)
signal offline_income_ready(amount: int)
signal post_purchased(post_id: String)
signal upgrade_purchased(key: String, level: int)
signal setting_changed(key: String, value: Variant)
signal tutorial_text_changed(text: String) # empty text hides the banner
signal tutorial_skipped
