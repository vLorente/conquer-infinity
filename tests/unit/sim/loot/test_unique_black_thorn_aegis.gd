extends GdUnitTestSuite
## Black Thorn Aegis: flat damage from Armour relative to the set (GDD Loot §8.7).


func test_adds_a_share_of_the_weapon_curve_at_the_shield_level() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	var stats: CharacterStats = session.stats
	var before: float = stats.weapon_damage(session.run).to_float()
	var aegis: Item = UniqueKit.equip(session, &"black_thorn_aegis")
	# The starter set at one item level is exactly the reference set: +35 %.
	var weapon: float = session.curve.weapon_damage(aegis.ilvl).to_float()
	assert_float(stats.weapon_damage(session.run).to_float()).is_equal_approx(
		before + 0.35 * weapon, weapon * 1e-6
	)


func test_an_old_shield_falls_behind_the_rest_of_the_gear() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	var aegis: Item = UniqueKit.equip(session, &"black_thorn_aegis")
	for item: Item in session.account.inventory.equipped_items():
		if item != aegis:
			item.ilvl += 50
	session.account.inventory.touch()
	var weapon: float = session.curve.weapon_damage(aegis.ilvl + 50).to_float()
	var bonus: float = session.stats.weapon_damage(session.run).to_float() - weapon
	# Fresh it adds 35 % of the weapon; 50 levels behind, far less.
	assert_float(bonus / weapon).is_less(0.01)


func test_empty_defensive_slots_lower_it() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	UniqueKit.equip(session, &"black_thorn_aegis")
	var full: float = session.stats.weapon_damage(session.run).to_float()
	session.account.inventory.equipped.erase(&"chest")
	session.account.inventory.touch()
	assert_float(session.stats.weapon_damage(session.run).to_float()).is_less(full)


func test_click_damage_gets_it_too() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	var click: float = session.stats.click_damage(session.run).to_float()
	UniqueKit.equip(session, &"black_thorn_aegis")
	assert_float(session.stats.click_damage(session.run).to_float()).is_greater(click * 1.3)
