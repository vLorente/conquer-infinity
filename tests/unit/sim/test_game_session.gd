extends GdUnitTestSuite
## Tests for GameSession (src/sim/game_session.gd).


func test_default_template_puts_masteries_last_and_skips_keystones() -> void:
	var session: GameSession = SimFixtures.session()
	var template: Array[StringName] = session.default_template()
	assert_int(template.size()).is_equal(10)
	assert_str(String(template[8])).is_equal("warrior_might_mastery")
	assert_str(String(template[9])).is_equal("warrior_carnage_mastery")
	assert_bool(&"warrior_seismic_impact" in template).is_true()
	assert_bool(&"warrior_resolute_technique" in template).is_false()


func test_snapshot_roundtrip_restores_progress() -> void:
	var session: GameSession = SimFixtures.session({&"weapon_damage_base": 1e9})
	session.advance(35.05, false)
	var json: String = JSON.stringify(session.snapshot(), "", true, true)
	var restored: GameSession = GameSession.from_snapshot(
		SimFixtures.data({&"weapon_damage_base": 1e9}), JSON.parse_string(json)
	)
	assert_int(restored.run.zone).is_equal(session.run.zone)
	assert_int(restored.run.kills_in_zone).is_equal(session.run.kills_in_zone)
	assert_bool(restored.run.xp.is_equal_approx(session.run.xp)).is_true()
	assert_int(restored.account.max_zone_reached).is_equal(session.account.max_zone_reached)
	assert_int(restored.rng.master_seed).is_equal(42)


func test_jump_uses_aggregate_model_without_advancing() -> void:
	var session: GameSession = SimFixtures.session({&"weapon_damage_base": 1e9})
	session.advance(500.0, true)
	assert_int(session.run.zone).is_equal(1)
	assert_bool(session.run.xp.is_zero()).is_false()


func test_new_session_records_starting_zone() -> void:
	var session: GameSession = SimFixtures.session()
	assert_int(session.account.max_zone_reached).is_equal(1)


func test_snapshot_without_rng_key_loads() -> void:
	var data: Dictionary = SimFixtures.session().snapshot()
	data.erase("rng")
	var restored: GameSession = GameSession.from_snapshot(SimFixtures.data(), data)
	assert_object(restored.rng).is_not_null()
	assert_int(restored.run.zone).is_equal(1)


func test_kills_during_ticks_drop_items_into_the_inventory() -> void:
	var session: GameSession = SimFixtures.session(
		{&"drop_chance_normal": 1.0, &"weapon_damage_base": 1e9}
	)
	session.account.inventory.auto_equip = false
	var before: int = session.account.inventory.items.size()
	session.advance(3.05, false)
	assert_int(session.account.inventory.items.size()).is_equal(before + 3)


func test_drops_are_not_equipped_unless_auto_equip_is_on() -> void:
	var session: GameSession = SimFixtures.session(
		{&"drop_chance_normal": 1.0, &"weapon_damage_base": 1e9}
	)
	assert_bool(session.account.inventory.auto_equip).is_false()
	var before: Dictionary = session.account.inventory.equipped.duplicate()
	session.combat.advance_aggregate(200.0)
	assert_dict(session.account.inventory.equipped).is_equal(before)
