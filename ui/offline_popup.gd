class_name OfflinePopup
extends CanvasLayer
## "Your income: X" popup with a normal and a doubled (mock rewarded ad) collect button.
## Must NOT compute income.


func _ready() -> void:
	layer = 2
	var shade := ColorRect.new()
	shade.color = Color(Constants.COLOR_BG, Constants.RESULT_SHADE_ALPHA)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = Constants.RESULT_PANEL_WIDTH
	panel.add_theme_stylebox_override("panel", UiFactory.box())
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.UI_PADDING)
	panel.add_child(column)
	column.add_child(UiFactory.label(Loc.t("OFFLINE_TITLE"), Constants.HUD_FONT_SIZE))
	column.add_child(UiFactory.label(
		Loc.fmt("COINS_AMOUNT", [GameState.get_pending_income()]), Constants.HUD_FONT_SIZE, Constants.COLOR_GOLD
	))
	column.add_child(UiFactory.button(Loc.t("OFFLINE_X2"), _collect_doubled))
	column.add_child(UiFactory.button(Loc.t("OFFLINE_COLLECT"), _collect.bind(1)))


# Mock ad: the reward is granted at once. Stage 15 replaces this with AdService.
func _collect_doubled() -> void:
	EventBus.ad_shown.emit(Constants.PLACEMENT_IDLE_X2)
	EventBus.ad_reward_granted.emit(Constants.PLACEMENT_IDLE_X2)
	_collect(Constants.AD_REWARD_MULTIPLIER)


func _collect(multiplier: int) -> void:
	GameState.claim_offline_income(multiplier)
	queue_free()
