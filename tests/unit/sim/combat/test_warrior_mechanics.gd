extends GdUnitTestSuite
## Rage, Frenzy, crits, Bleed, overkill, Crushing Blow and Seismic Impact in combat
## (src/sim/combat/wave_combat.gd, GDD Classes §2).

## No Rage and no crits: plain discrete hits.
const PLAIN: Dictionary = {
	&"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0, &"crit_chance_base": 0.0
}
## A wave enemy that never dies and never hurts.
const ENDLESS: Dictionary = {&"enemy_life_base": 1e12, &"enemy_dps_fraction": 0.0}
const BOSS_ZONE: int = 50
## One hit per second, Frenzy of 8 s (+10 % damage) started by the first hit, no speed
## bonus: hits land at 1, 2, ... 8 s after it, the last exactly when Frenzy ends.
const FRENZY_EDGE: Dictionary = {
	&"crit_chance_base": 0.0,
	&"rage_per_hit_dealt": 200.0,
	&"rage_per_hit_received": 0.0,
	&"rage_max_base": 200.0,
	&"frenzy_attack_speed_mult": 1.0,
	&"attacks_per_sec_base": 1.0 / 1.04,
}

var _session: GameSession
var _combat: WaveCombat
var _run: RunState
var _hits: Array[bool] = []
var _frenzies: int = 0
var _frenzy_ends: int = 0
var _bleeds: Array[int] = []
var _damages: Array[float] = []


func before_test() -> void:
	_hits.clear()
	_bleeds.clear()
	_damages.clear()
	_frenzies = 0
	_frenzy_ends = 0


func _setup(overrides: Dictionary = {}, run: RunState = null) -> void:
	_session = SimFixtures.session(overrides, run)
	_combat = _session.combat
	_run = _session.run
	_combat.set_auto_advance(false)
	_combat.damage_dealt.connect(_on_damage)
	_combat.frenzy_started.connect(_on_frenzy_started)
	_combat.frenzy_ended.connect(_on_frenzy_ended)
	_combat.bleed_applied.connect(_on_bleed)


func _at_boss(overrides: Dictionary, veteran: bool = true) -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = BOSS_ZONE
	run.highest_zone = BOSS_ZONE
	run.kills_in_zone = 9
	_setup(overrides, run)
	if veteran:
		_session.account.defeated_boss_zones.append(BOSS_ZONE)
		_combat.set_state(_run, _session.account)


func _on_damage(_damage: BigNumber, critical: bool, _from_click: bool) -> void:
	_hits.append(critical)


func _on_frenzy_started(_duration: float) -> void:
	_frenzies += 1


func _on_frenzy_ended() -> void:
	_frenzy_ends += 1


func _on_bleed(stacks: int) -> void:
	_bleeds.append(stacks)


func test_hits_are_discrete_at_the_attack_rate() -> void:
	_setup(PLAIN.merged(ENDLESS))
	_combat.tick(10.0)
	# First hit at once, then one every 1 / 1.04 s.
	assert_int(_hits.size()).is_equal(floori(10.0 * 1.04) + 1)
	var dealt: float = _run.enemy_max_life.sub(_run.enemy_life).to_float()
	var hit: float = _session.stats.hit_damage(_run).to_float()
	assert_float(dealt).is_equal_approx(hit * _hits.size(), hit * 1e-3)


func test_rage_fills_into_frenzy_that_doubles_the_attack_speed() -> void:
	_setup(
		(
			{
				&"crit_chance_base": 0.0,
			}
			. merged(ENDLESS)
		)
	)
	var attack: AttackState = _combat.attack_state()
	# +4.16 Rage/s from hits and +4/s from the waves: full after about 12 s.
	_combat.tick(11.0)
	assert_int(_frenzies).is_equal(0)
	assert_float(attack.rage).is_greater(80.0)
	_combat.tick(2.0)
	assert_int(_frenzies).is_equal(1)
	assert_bool(attack.is_frenzied()).is_true()
	var hits_before: int = _hits.size()
	_combat.tick(2.0)
	assert_int(_hits.size() - hits_before).is_between(4, 5)
	_combat.tick(2.5)
	assert_int(_frenzy_ends).is_equal(1)
	assert_bool(attack.is_frenzied()).is_false()


func test_frenzy_hits_are_stronger_with_extra_max_rage() -> void:
	_setup(
		(
			{
				&"crit_chance_base": 0.0,
				&"rage_max_base": 300.0,
			}
			. merged(ENDLESS)
		)
	)
	assert_float(_session.stats.frenzy_duration(_run)).is_equal_approx(12.0, 1e-9)
	assert_float(_session.stats.frenzy_damage_mult(_run)).is_equal_approx(1.2, 1e-9)


func test_crits_apply_bleed_that_damages_over_time() -> void:
	_setup(
		(
			{
				&"crit_chance_base": 1.0,
				&"rage_per_hit_dealt": 0.0,
				&"rage_per_hit_received": 0.0,
			}
			. merged(ENDLESS)
		)
	)
	_combat.tick(0.1)
	assert_array(_hits).contains_exactly([true])
	assert_array(_bleeds).contains_exactly([1])
	var crit_hit: float = _session.stats.hit_damage(_run).to_float() * 1.5
	var bleed_dps: float = crit_hit * 0.2
	assert_float(_combat.attack_state().bleed_total().to_float()).is_equal_approx(bleed_dps, 1e-6)
	var life: float = _run.enemy_life.to_float()
	_combat.tick(0.5)  # no hit in between: only Bleed
	assert_float(life - _run.enemy_life.to_float()).is_equal_approx(bleed_dps * 0.5, 1e-3)


func test_bleed_is_capped_at_max_stacks() -> void:
	_setup(
		(
			{
				&"crit_chance_base": 1.0,
				&"rage_per_hit_dealt": 0.0,
				&"rage_per_hit_received": 0.0,
			}
			. merged(ENDLESS)
		)
	)
	_combat.tick(3.5)
	assert_int(_hits.size()).is_equal(4)
	assert_array(_bleeds).contains_exactly([1, 2, 3, 3])
	assert_int(_combat.attack_state().bleed_stacks()).is_equal(3)


func test_bleed_dies_with_the_enemy() -> void:
	_setup({&"crit_chance_base": 1.0, &"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0})
	_combat.tick(0.1)
	assert_int(_combat.attack_state().bleed_stacks()).is_equal(1)
	_combat.tick(3.0)
	assert_int(_run.kills_in_zone).is_greater(0)
	assert_int(_combat.attack_state().bleed_stacks()).is_less_equal(1)


func test_overkill_carries_to_the_next_enemy() -> void:
	# Each hit deals 1.5 enemies of life at the slowest pace: the second enemy spawns
	# with the half enemy left over.
	var life: float = SimFixtures.params().get_value(&"enemy_life_base")
	var weapon: float = life * 1.5 / 1.0
	_setup(PLAIN.merged({&"weapon_damage_base": weapon, &"min_time_per_enemy_sec": 0.5}))
	_combat.tick(0.1)
	assert_int(_run.kills_in_zone).is_equal(0)
	_combat.tick(0.5)
	assert_int(_run.kills_in_zone).is_equal(1)
	assert_float(_run.enemy_life.to_float()).is_equal_approx(life * 0.5, 1e-6)


func test_clicks_can_crit_and_apply_bleed() -> void:
	_setup({&"crit_chance_base": 1.0, &"enemy_life_base": 1e6}, RunState.new())
	var click: float = _session.stats.click_damage(_run).to_float()
	_combat.click()
	assert_array(_hits).contains_exactly([true])
	assert_float(_run.enemy_max_life.sub(_run.enemy_life).to_float()).is_equal_approx(
		click * 1.5, 1e-6
	)
	assert_array(_bleeds).contains_exactly([1])


func test_crushing_blow_adds_armor_to_boss_clicks() -> void:
	_at_boss(PLAIN.merged({&"area_boss_life_mult": 1e9}))
	var life: BigNumber = _run.enemy_life.copy()
	_combat.click()
	var expected: float = (
		_session.stats.click_damage(_run).to_float() + _session.stats.armor(_run).to_float() * 0.1
	)
	assert_float(life.sub(_run.enemy_life).to_float()).is_equal_approx(expected, 1e-3)


func test_seismic_impact_bleeds_and_builds_rage_on_boss_clicks() -> void:
	_at_boss({&"crit_chance_base": 0.0, &"area_boss_life_mult": 1e9})
	_run.ranks[&"warrior_seismic_impact"] = 1
	var rolls: int = 200
	for _i: int in rolls:
		_combat.click()
	# 25 % of the clicks proc: Bleed stacks (capped) and Rage.
	assert_int(_bleeds.size()).is_between(30, 70)
	var attack: AttackState = _combat.attack_state()
	assert_bool(attack.rage > 0.0 or attack.is_frenzied() or _frenzies > 0).is_true()


func test_resolute_technique_never_crits() -> void:
	_setup(
		(
			{
				&"crit_chance_base": 1.0,
			}
			. merged(ENDLESS)
		)
	)
	_run.ranks[&"warrior_resolute_technique"] = 1
	_combat.tick(5.0)
	_combat.click()
	assert_bool(true in _hits).is_false()
	assert_int(_bleeds.size()).is_equal(0)


func test_boss_hits_build_rage() -> void:
	_at_boss(PLAIN.merged({&"rage_per_hit_received": 10.0, &"area_boss_life_mult": 1e9}, true))
	_combat.tick(3.05)
	assert_float(_combat.attack_state().rage).is_equal_approx(10.0, 1e-9)


func test_bleed_on_boss_stops_at_the_barrier() -> void:
	_at_boss(
		{&"crit_chance_base": 1.0, &"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0}, false
	)
	_combat.tick(25.0)
	var half: BigNumber = _run.enemy_max_life.mul_scalar(0.5)
	if _combat.boss() != null and _combat.boss().is_barrier_up():
		assert_bool(_run.enemy_life.is_equal_approx(half)).is_true()
	assert_bool(_run.enemy_life.gte(half) or _combat.boss() == null).is_true()


func _aggregate_ratio(overrides: Dictionary, zone: int, seconds: float) -> float:
	var runs: Array[RunState] = []
	for _i: int in 2:
		var run: RunState = SimFixtures.active_run()
		run.zone = zone
		run.highest_zone = zone
		runs.append(run)
	var ticked: GameSession = SimFixtures.session(overrides, runs[0])
	var jumped: GameSession = SimFixtures.session(overrides, runs[1])
	for session: GameSession in [ticked, jumped]:
		session.combat.set_auto_advance(false)
		session.account.inventory.auto_equip = false
	ticked.combat.tick(seconds)
	jumped.combat.advance_aggregate(seconds)
	return jumped.run.xp.div(ticked.run.xp).to_float()


func test_aggregate_matches_hits_in_a_later_zone() -> void:
	assert_float(_aggregate_ratio({}, 20, 1800.0)).is_between(0.97, 1.03)


func test_aggregate_matches_hits_with_strong_frenzy_and_crits() -> void:
	var overrides: Dictionary = {&"crit_chance_base": 0.25, &"rage_max_base": 200.0}
	# Bleed adds a small bias (expected damage of a convex curve): wider margin.
	assert_float(_aggregate_ratio(overrides, 20, 1800.0)).is_between(0.95, 1.05)


## Hits worth 1.1 times the first one, which starts Frenzy and is not boosted.
func _frenzied_hits() -> int:
	var hit: float = _damages[0]
	var count: int = 0
	for damage: float in _damages:
		if is_equal_approx(damage / hit, 1.1):
			count += 1
	return count


func _on_damage_value(damage: BigNumber, _critical: bool, _from_click: bool) -> void:
	_damages.append(damage.to_float())


func test_hit_at_the_end_of_frenzy_lands_inside_it() -> void:
	_setup(FRENZY_EDGE.merged(ENDLESS))
	_combat.damage_dealt.connect(_on_damage_value)
	_combat.tick(8.5)
	# The first hit starts Frenzy (not aged in that event); the 8th lands at its end.
	assert_int(_frenzies).is_equal(1)
	assert_int(_frenzied_hits()).is_equal(8)


func test_boss_hit_at_the_end_of_frenzy_lands_inside_it() -> void:
	_at_boss(FRENZY_EDGE.merged({&"area_boss_life_mult": 1e9}))
	_combat.damage_dealt.connect(_on_damage_value)
	_combat.tick(8.5)
	assert_int(_frenzied_hits()).is_equal(8)
