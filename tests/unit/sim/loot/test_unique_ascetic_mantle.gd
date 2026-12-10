extends GdUnitTestSuite
## Ascetic Mantle: ×1.8 damage while no jewellery has attack speed (GDD Loot §8.7).


func _speed_ring(session: GameSession) -> Item:
	var ring: Item = Item.new()
	ring.base_id = &"iron_ring"
	ring.item_type = &"ring"
	ring.rarity = Item.Rarity.MAGIC
	ring.affixes.append(
		{
			"id": "attack_speed",
			"kind": "suffix",
			"stat": "attack_speed_pct",
			"tier": 10,
			"value": 0.01
		}
	)
	session.account.inventory.add(ring)
	session.account.inventory.equip(ring.uid, &"ring_1")
	return ring


func test_multiplies_hit_and_click_damage() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	var hit: float = session.stats.hit_damage(session.run).to_float()
	var click: float = session.stats.click_damage(session.run).to_float()
	UniqueKit.equip(session, &"ascetic_mantle")
	assert_float(session.stats.more_damage_mult(session.run)).is_equal_approx(1.8, 1e-9)
	assert_float(session.stats.hit_damage(session.run).to_float()).is_equal_approx(
		hit * 1.8, hit * 1e-6
	)
	assert_float(session.stats.click_damage(session.run).to_float()).is_equal_approx(
		click * 1.8, click * 1e-6
	)


func test_attack_speed_on_jewellery_turns_it_off() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	UniqueKit.equip(session, &"ascetic_mantle")
	_speed_ring(session)
	assert_float(session.stats.more_damage_mult(session.run)).is_equal(1.0)


func test_attack_speed_elsewhere_keeps_it() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	UniqueKit.equip(session, &"ascetic_mantle")
	var weapon: Item = session.account.inventory.equipped_item(&"weapon")
	weapon.affixes.append(
		{
			"id": "attack_speed",
			"kind": "suffix",
			"stat": "attack_speed_pct",
			"tier": 10,
			"value": 0.01
		}
	)
	session.account.inventory.touch()
	assert_float(session.stats.more_damage_mult(session.run)).is_equal_approx(1.8, 1e-9)
