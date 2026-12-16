class_name BudgetLabel
extends CanvasLayer
## Temporary on-screen budget number (the full HUD is stage 6). Must NOT change the budget.

var _label: Label = Label.new()


func _ready() -> void:
	_label.position = Constants.BUDGET_LABEL_POSITION
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_color_override("font_color", Constants.COLOR_GOLD)
	_label.add_theme_font_size_override("font_size", Constants.BUDGET_FONT_SIZE)
	add_child(_label)
	EventBus.budget_changed.connect(_on_budget_changed)


func _on_budget_changed(left: int) -> void:
	_label.text = str(left)
