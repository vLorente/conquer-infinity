class_name BalanceBot
extends RefCounted
## Simulated player for the balance regression tests.
##
## Behaviour: clicks while the automatic attack is locked and while a boss barrier
## is up; assigns ranks with the default template; turns auto-equip on and spends
## gold in the Gambling Shop on the item type with the lowest item level, counting for
## each type the higher of its equipped item level and the level it was last bought
## at (empty slots first), so a type whose purchases were not equipped waits for the
## next zones; after a defeat farms the previous zone for RETRY_SEC and then
## challenges the boss again.

const FRAME_SEC: float = 0.25
const CLICKS_PER_SEC: float = 4.0
const RETRY_SEC: float = 30.0
## Item types the bot buys, in tie-break order.
const GAMBLE_TYPES: Array[StringName] = [
	&"weapon", &"chest", &"helmet", &"gloves", &"boots", &"offhand", &"amulet", &"ring"
]

var session: GameSession
## Real seconds when each Area Boss zone was first reached.
var boss_zone_reached_at: Dictionary[int, float] = {}
var gambles: int = 0
var _retry_at: float = -1.0
## Item level of the last purchase per item type.
var _bought_at: Dictionary[StringName, int] = {}
var _click_budget: float = 0.0


func _init(overrides: Dictionary = {}, seed: int = 42) -> void:
	session = SimFixtures.session(overrides, RunState.new(), seed)
	session.account.inventory.auto_equip = true
	session.combat.auto_assign_template = session.default_template()
	session.combat.boss_started.connect(_on_boss_started)


## Plays one frame of FRAME_SEC seconds.
func play_frame() -> void:
	var combat: WaveCombat = session.combat
	var clicking: bool = (
		not session.stats.has_auto_attack(session.run)
		or (combat.boss() != null and combat.boss().is_barrier_up())
	)
	if clicking:
		_click_budget += CLICKS_PER_SEC * FRAME_SEC
		while _click_budget >= 1.0:
			_click_budget -= 1.0
			combat.click()
	session.advance(FRAME_SEC, false)
	_spend_gold()
	if combat.boss() == null and not session.run.auto_advance:
		if _retry_at < 0.0:
			_retry_at = session.run.elapsed_sec + RETRY_SEC
		elif session.run.elapsed_sec >= _retry_at:
			_retry_at = -1.0
			combat.challenge_boss()
			session.run.auto_advance = true


## Minutes played so far.
func minutes() -> float:
	return session.run.elapsed_sec / 60.0


## Average item level of the equipped items minus the current zone.
func gear_lag() -> float:
	var items: Array[Item] = session.account.inventory.equipped_items()
	var total: float = 0.0
	for item: Item in items:
		total += item.ilvl
	return session.run.zone - total / maxi(items.size(), 1)


func _spend_gold() -> void:
	while session.run.gold.gte(session.loot.gamble_cost()):
		var item_type: StringName = _weakest_type()
		var item: Item = session.loot.gamble(item_type)
		if item == null:
			return
		_bought_at[item_type] = item.ilvl
		gambles += 1


func _weakest_type() -> StringName:
	var inventory: InventoryState = session.account.inventory
	var best: StringName = GAMBLE_TYPES[0]
	var lowest: int = 1 << 30
	for item_type: StringName in GAMBLE_TYPES:
		for slot: StringName in InventoryState.slots_for_type(item_type):
			var item: Item = inventory.equipped_item(slot)
			var ilvl: int = 0 if item == null else maxi(item.ilvl, _bought_at.get(item_type, 0))
			if ilvl < lowest:
				lowest = ilvl
				best = item_type
	return best


func _on_boss_started(zone: int) -> void:
	if not boss_zone_reached_at.has(zone):
		boss_zone_reached_at[zone] = session.run.elapsed_sec
