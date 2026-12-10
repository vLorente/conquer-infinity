extends Control
## Placeholder combat screen (M2): zone, enemy, resources and the passive tree.
##
## Reads the Game session every frame and sends commands to the Game autoload; it
## never mutates game state itself.

const PERCENT_DECIMALS: int = 1
## The screen redraws its texts ten times per second instead of every frame.
const REFRESH_INTERVAL_SEC: float = 0.1
## Zone progress bar: one segment per enemy of the zone (docs/art/m2 §6).
const ZONE_SEGMENTS: int = 10
const ZONE_SEGMENT_PX: float = 27.0
const ZONE_FRAME: Texture2D = preload("res://assets/ui/barra_zona_marco.aseprite")
const ZONE_FILL: Texture2D = preload("res://assets/ui/barra_zona_relleno.aseprite")
const GOLD_ICON: Texture2D = preload("res://assets/icons/recursos/oro.aseprite")
const XP_ICON: Texture2D = preload("res://assets/icons/recursos/xp.aseprite")

var _style: NumberStyle
var _since_refresh: float = REFRESH_INTERVAL_SEC
## Per node id: {"button": Button, "label": Label}.
var _node_rows: Dictionary[StringName, Dictionary] = {}
var _rage_bar: RageBar = RageBar.new()
var _boss_bars: BossBars = BossBars.new()
var _status_icons: StatusIcons = StatusIcons.new()
var _zone_bar: SegmentBar = SegmentBar.new(ZONE_FRAME, ZONE_FILL, ZONE_SEGMENT_PX)
var _gold_label: Label = Label.new()
var _xp_label: Label = Label.new()
var _xp_bar: ProgressBar = ProgressBar.new()

@onready var _zone_label: Label = %ZoneLabel
@onready var _enemy_label: Label = %EnemyLabel
@onready var _enemy_life: ProgressBar = %EnemyLife
@onready var _enemy_life_label: Label = %EnemyLifeLabel
@onready var _attack_button: Button = %AttackButton
@onready var _boss_label: Label = %BossLabel
@onready var _player_life: ProgressBar = %PlayerLife
@onready var _player_life_label: Label = %PlayerLifeLabel
@onready var _challenge_boss: Button = %ChallengeBoss
@onready var _defeat_label: Label = %DefeatLabel
@onready var _auto_advance: CheckButton = %AutoAdvance
@onready var _stats_label: Label = %StatsLabel
@onready var _version_label: Label = %VersionLabel
@onready var _level_label: Label = %LevelLabel
@onready var _rank_cost_label: Label = %RankCostLabel
@onready var _node_list: VBoxContainer = %NodeList
@onready var _save_blocked_label: Label = %SaveBlockedLabel


func _ready() -> void:
	_style = NumberStyle.from_translations(tr)
	_version_label.text = tr("UI_VERSION").format({"version": GameVersion.current()})
	_attack_button.pressed.connect(Game.click)
	_auto_advance.toggled.connect(Game.set_auto_advance)
	Game.start()
	_auto_advance.set_pressed_no_signal(Game.session.run.auto_advance)
	_challenge_boss.pressed.connect(_on_challenge_boss_pressed)
	Game.session.combat.defeated.connect(_on_defeated)
	Game.session.combat.boss_defeated.connect(_on_boss_defeated)
	_player_life.add_sibling(_rage_bar)
	_rage_bar.add_sibling(_status_icons)
	_boss_label.add_sibling(_boss_bars)
	_zone_label.add_sibling(_zone_bar)
	_build_resources()
	_build_tree()
	_save_blocked_label.visible = Game.is_save_blocked()


func _process(delta: float) -> void:
	if not Game.is_running():
		return
	_since_refresh += delta
	if _since_refresh < REFRESH_INTERVAL_SEC:
		return
	_since_refresh = 0.0
	var session: GameSession = Game.session
	var run: RunState = session.run
	_zone_label.text = tr("UI_ZONE").format({"zone": run.zone})
	var enemy_text: String = tr("UI_ENEMY").format(
		{"current": run.kills_in_zone + 1, "total": session.combat.enemies_to_clear()}
	)
	if session.combat.boss() != null:
		enemy_text = tr("UI_ENEMY_WITH_TAG").format(
			{"enemy": enemy_text, "tag": tr("UI_AREA_BOSS")}
		)
	elif session.combat.is_miniboss():
		enemy_text = tr("UI_ENEMY_WITH_TAG").format({"enemy": enemy_text, "tag": tr("UI_MINIBOSS")})
	_enemy_label.text = enemy_text
	_zone_bar.set_lit(
		SegmentBar.lit_for(run.kills_in_zone, session.combat.enemies_to_clear(), ZONE_SEGMENTS)
	)
	_gold_label.text = tr("UI_GOLD").format({"value": _fmt(run.gold)})
	_xp_label.text = tr("UI_XP").format({"value": _fmt(run.xp)})
	var rank_cost: BigNumber = session.tree.next_rank_cost(run)
	_xp_bar.value = 1.0 if rank_cost.is_zero() else minf(run.xp.div(rank_cost).to_float(), 1.0)
	var max_life: BigNumber = run.enemy_max_life
	_enemy_life.value = 0.0 if max_life.is_zero() else run.enemy_life.div(max_life).to_float()
	_enemy_life_label.text = tr("UI_ENEMY_LIFE").format(
		{"current": _fmt(run.enemy_life), "max": _fmt(max_life)}
	)
	_stats_label.text = (
		"\n"
		. join(
			[
				tr("UI_DPS").format({"value": _fmt(session.stats.passive_dps(run))}),
				tr("UI_CLICK_DAMAGE").format({"value": _fmt(session.stats.click_damage(run))}),
				(
					tr("UI_CRIT_STATS")
					. format(
						{
							"chance": String.num(session.stats.crit_chance(run) * 100.0, 1),
							"multiplier": String.num(session.stats.crit_multiplier(run), 2),
						}
					)
				),
				tr("UI_RUN_TIME").format({"value": _format_time(run.elapsed_sec)}),
			]
		)
	)
	if not session.stats.has_auto_attack(run):
		_stats_label.text += "\n" + tr("UI_AUTO_ATTACK_HINT")
	_player_life.value = run.life_fraction
	var player_max: BigNumber = session.stats.max_life(run)
	_player_life_label.text = tr("UI_PLAYER_LIFE").format(
		{"current": _fmt(player_max.mul_scalar(run.life_fraction)), "max": _fmt(player_max)}
	)
	_rage_bar.refresh(session)
	_status_icons.refresh(session)
	_boss_bars.refresh(session)
	_refresh_boss(session)
	_level_label.text = tr("UI_LEVEL").format({"value": run.level()})
	_rank_cost_label.text = tr("UI_RANK_COST").format(
		{"value": _fmt(session.tree.next_rank_cost(run))}
	)
	_refresh_tree()


func _build_tree() -> void:
	for node: PassiveNodeDef in Game.session.tree.nodes_of_class(GameSession.DEFAULT_CLASS):
		var row: HBoxContainer = HBoxContainer.new()
		row.add_child(NodeIcon.new(node))
		var label: Label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var button: Button = Button.new()
		button.text = "UI_BUY_RANK"
		button.custom_minimum_size = Vector2(72, 48)
		button.pressed.connect(Game.assign_rank.bind(node.id))
		row.add_child(label)
		row.add_child(button)
		_node_list.add_child(row)
		_node_rows[node.id] = {"button": button, "label": label}


## Gold and XP with their icons, and the XP bar towards the next rank (docs/art/m2 §5-6).
func _build_resources() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	for pair: Array in [[GOLD_ICON, _gold_label], [XP_ICON, _xp_label]]:
		var icon: TextureRect = TextureRect.new()
		icon.texture = pair[0]
		row.add_child(icon)
		var label: Label = pair[1]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
	_stats_label.add_sibling(row)
	_stats_label.get_parent().move_child(row, _stats_label.get_index())
	_xp_bar.theme_type_variation = &"BarXP"
	_xp_bar.show_percentage = false
	_xp_bar.max_value = 1.0
	_xp_bar.step = 0.0
	_xp_bar.custom_minimum_size = Vector2(0, 33)
	row.add_sibling(_xp_bar)


func _refresh_tree() -> void:
	var session: GameSession = Game.session
	for node_id: StringName in _node_rows:
		var node: PassiveNodeDef = session.tree.node(node_id)
		var rank: int = session.run.rank_of(node_id)
		var ranks_text: String
		if node.is_unlimited():
			ranks_text = tr("UI_NODE_RANKS_UNLIMITED").format({"current": rank})
		else:
			ranks_text = tr("UI_NODE_RANKS").format({"current": rank, "max": node.max_ranks})
		var percent: String = String.num(node.value_per_rank * 100.0, PERCENT_DECIMALS)
		var lines: PackedStringArray = [
			tr("UI_NODE_TITLE").format({"name": tr(node.name_key()), "ranks": ranks_text}),
			tr(node.description_key()).format({"value": percent}),
		]
		if not session.tree.is_unlocked(session.run, node_id):
			lines.append(tr("UI_NODE_LOCKED"))
		var row: Dictionary = _node_rows[node_id]
		(row["label"] as Label).text = "\n".join(lines)
		(row["button"] as Button).disabled = not session.tree.can_assign(session.run, node_id)


func _refresh_boss(session: GameSession) -> void:
	var fight: BossFight = session.combat.boss()
	_boss_label.visible = fight != null
	_challenge_boss.visible = session.combat.can_challenge_boss()
	if fight == null:
		return
	var lines: PackedStringArray = [
		tr("UI_BOSS_TIMER").format({"value": String.num(maxf(fight.time_left, 0.0), 1)}),
		(
			tr("UI_BOSS_HIT_CHANCE")
			. format(
				{
					"value": String.num(session.combat.boss_hit_chance() * 100.0, 0),
					"stacks": fight.exposure_stacks,
				}
			)
		),
	]
	if fight.is_barrier_up():
		(
			lines
			. append(
				(
					tr("UI_BOSS_BARRIER")
					. format(
						{
							"clicks": fight.phase_clicks,
							"total": DataRegistry.balance.get_int(&"boss_phase_clicks"),
							"time": String.num(maxf(fight.phase_time_left, 0.0), 1),
						}
					)
				)
			)
		)
	_boss_label.text = "\n".join(lines)


func _on_challenge_boss_pressed() -> void:
	_defeat_label.visible = false
	Game.challenge_boss()


func _on_defeated(zone: int, reason: WaveCombat.DefeatReason) -> void:
	var keys: Dictionary[int, String] = {
		WaveCombat.DefeatReason.DEATH: "UI_DEFEAT_DEATH",
		WaveCombat.DefeatReason.TIMER: "UI_DEFEAT_TIMER",
		WaveCombat.DefeatReason.BARRIER: "UI_DEFEAT_BARRIER",
	}
	_defeat_label.text = tr(keys[reason]).format({"zone": zone})
	_defeat_label.visible = true
	_auto_advance.set_pressed_no_signal(false)


func _on_boss_defeated(_zone: int) -> void:
	_defeat_label.visible = false


func _fmt(value: BigNumber) -> String:
	return BigNumberFormatter.format(value, BigNumberFormatter.Notation.SUFFIX, _style)


static func _format_time(seconds: float) -> String:
	var total: int = int(seconds)
	return "%d:%02d:%02d" % [total / 3600, (total / 60) % 60, total % 60]
