class_name UniqueKit
extends RefCounted
## Helpers for the Unique tests (GDD Loot §8.7): equip a Unique in a session and
## compare the aggregate model with discrete hits.

## No Rage and no crits: plain discrete hits.
const PLAIN: Dictionary = {
	&"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0, &"crit_chance_base": 0.0
}
## A wave enemy that never dies and never hurts.
const ENDLESS: Dictionary = {&"enemy_life_base": 1e12, &"enemy_dps_fraction": 0.0}
## Zone of the Area Boss used by the boss tests.
const BOSS_ZONE: int = 50


## Equips the Unique [param unique_id] at the item level of the equipped gear, in the
## first slot of its type. With [param bare] its fixed affixes are removed, so only
## the effect (and the base) differ from a plain item.
static func equip(session: GameSession, unique_id: StringName, bare: bool = true) -> Item:
	var ilvl: int = 1
	var equipped: Array[Item] = session.account.inventory.equipped_items()
	if not equipped.is_empty():
		ilvl = equipped[0].ilvl
	var item: Item = session.generator.create_unique(unique_id, ilvl)
	if bare:
		item.affixes.clear()
	session.account.inventory.add(item)
	session.account.inventory.equip(item.uid, InventoryState.slots_for_type(item.item_type)[0])
	return item


## A session in front of the Area Boss of [constant BOSS_ZONE], already defeated by
## the account (no barrier) unless [param veteran] is false.
static func boss_session(overrides: Dictionary, veteran: bool = true) -> GameSession:
	var run: RunState = SimFixtures.active_run()
	run.zone = BOSS_ZONE
	run.highest_zone = BOSS_ZONE
	run.kills_in_zone = 9
	var session: GameSession = SimFixtures.session(overrides, run)
	session.combat.set_auto_advance(false)
	if veteran:
		session.account.defeated_boss_zones.append(BOSS_ZONE)
		session.combat.set_state(session.run, session.account)
	return session


## XP of an aggregate jump divided by the XP of ticking the same [param seconds] in
## [param zone], with the Uniques [param unique_ids] equipped (fixed affixes kept).
static func aggregate_ratio(
	overrides: Dictionary, zone: int, seconds: float, unique_ids: Array[StringName]
) -> float:
	var sessions: Array[GameSession] = []
	for _i: int in 2:
		var run: RunState = SimFixtures.active_run()
		run.zone = zone
		run.highest_zone = zone
		var session: GameSession = SimFixtures.session(overrides, run)
		session.combat.set_auto_advance(false)
		session.account.inventory.auto_equip = false
		for unique_id: StringName in unique_ids:
			equip(session, unique_id, false)
		session.combat.set_state(session.run, session.account)
		sessions.append(session)
	sessions[0].combat.tick(seconds)
	sessions[1].combat.advance_aggregate(seconds)
	return sessions[1].run.xp.div(sessions[0].run.xp).to_float()
