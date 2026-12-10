class_name RageBar
extends VBoxContainer
## Rage bar of the Warrior (GDD Classes §2): fills with hits, drains during Frenzy and
## shows the Bleed stacks on the current enemy.
##
## Built in code so the screen only needs one node; it reads the session and never
## changes game state.

var _label: Label
var _bar: ProgressBar


func _init() -> void:
	_label = Label.new()
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.theme_type_variation = &"BarRage"
	_bar.custom_minimum_size = Vector2(0, 33)
	add_child(_label)
	add_child(_bar)


## Updates the bar and its text from [param session].
func refresh(session: GameSession) -> void:
	var run: RunState = session.run
	var attack: AttackState = session.combat.attack_state()
	var max_rage: float = session.stats.max_rage(run)
	var shown: float = attack.displayed_rage(max_rage)
	_bar.value = 0.0 if max_rage <= 0.0 else shown / max_rage
	_bar.theme_type_variation = &"BarRageFull" if attack.is_frenzied() else &"BarRage"
	var text: String
	if attack.is_frenzied():
		text = tr("UI_FRENZY").format({"seconds": String.num(attack.frenzy_left, 1)})
	else:
		text = tr("UI_RAGE").format({"current": int(shown), "max": int(max_rage)})
	if attack.bleed_stacks() > 0:
		text += "  " + tr("UI_BLEED_STACKS").format({"stacks": attack.bleed_stacks()})
	_label.text = text
