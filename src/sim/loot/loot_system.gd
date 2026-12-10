class_name LootSystem
extends RefCounted
## Item drops, Area Chests, the Gambling Shop and dismantling (GDD Loot §1–2).
##
## Roll 1 decides whether an encounter drops equipment: standard enemies use
## P_normal, minibosses P_normal × mult (capped), Area Bosses give a guaranteed
## chest on their first victory of the run and P_normal × mult afterwards. Roll 2
## (rarity and affixes) is done by [ItemGenerator]. Drops use the "loot" stream and
## the shop the "gambling" stream.
##
## Drops and chest items first pass the Loot Filter (GDD Loot §7.1): those it rejects
## are dismantled at once. Shop purchases skip the filter. Kept items go to the stash
## and, with auto-equip on, replace worse equipped items. When the stash is full, the
## new item (or the item it replaced) is dismantled. Dismantling gives forge
## materials, never gold (GDD Loot §7.2).

## An item was received ([param kept] false: the Loot Filter rejected it or the stash
## was full, and it was dismantled).
signal item_received(item: Item, kept: bool)
## An item was equipped automatically.
signal item_auto_equipped(item: Item)

## Safety bound on drop rolls resolved for one aggregate farming report.
const MAX_FARM_ROLLS: int = 200000

var _params: BalanceParams
var _curve: ZoneCurve
var _generator: ItemGenerator
var _equipment: Equipment
var _rng: RngStreams
var _account: AccountState
var _run: RunState


func _init(
	params: BalanceParams,
	curve: ZoneCurve,
	generator: ItemGenerator,
	equipment: Equipment,
	rng: RngStreams
) -> void:
	_params = params
	_curve = curve
	_generator = generator
	_equipment = equipment
	_rng = rng


## Attaches the account and run that receive the loot.
func set_state(run: RunState, account: AccountState) -> void:
	_run = run
	_account = account


## Gives the Common starter set to an account without items and equips it.
func grant_starter_set_if_empty() -> void:
	if not _account.inventory.items.is_empty():
		return
	for item: Item in _generator.starter_set():
		var uid: int = _account.inventory.add(item)
		_account.inventory.equip(uid, InventoryState.slots_for_type(item.item_type)[0])


## Roll 1 for one defeated enemy ([param index] 0-based in [param zone]).
func on_enemy_killed(zone: int, index: int) -> void:
	var last: bool = index == _curve.enemies_per_zone() - 1
	var encounter: ZoneCurve.EncounterType = _curve.zone_encounter(zone)
	if last and encounter == ZoneCurve.EncounterType.AREA_BOSS:
		_on_boss_killed(zone)
	elif last and encounter == ZoneCurve.EncounterType.MINIBOSS:
		_roll_drops(zone, 1, miniboss_drop_chance(), 1)
	else:
		_roll_drops(zone, 1, drop_chance(), 1)


## Roll 1 for enemies farmed in an aggregate jump.
func on_enemies_farmed(zone: int, standard_kills: int, miniboss_kills: int) -> void:
	_roll_drops(zone, mini(standard_kills, MAX_FARM_ROLLS), drop_chance(), 1)
	_roll_drops(zone, mini(miniboss_kills, MAX_FARM_ROLLS), miniboss_drop_chance(), 1)


## P_normal: drop chance of a standard enemy.
func drop_chance() -> float:
	return _params.get_value(&"drop_chance_normal")


## Drop chance of a miniboss: P_normal × mult, capped.
func miniboss_drop_chance() -> float:
	return minf(
		drop_chance() * _params.get_value(&"miniboss_drop_mult"),
		_params.get_value(&"miniboss_drop_cap")
	)


## Gold cost of one Gambling Shop purchase in the current run.
func gamble_cost() -> BigNumber:
	return _curve.gamble_cost(_run.highest_zone)


## Buys an unidentified item of [param item_type] at the run's highest zone.
## Returns the item, or null when gold is short or the type is unknown.
func gamble(item_type: StringName) -> Item:
	if InventoryState.slots_for_type(item_type).is_empty():
		return null
	var cost: BigNumber = gamble_cost()
	if _run.gold.lt(cost):
		return null
	_run.gold.sub_in_place(cost)
	var item: Item = _generator.generate(
		_rng.stream(RngStreams.GAMBLING), item_type, _run.highest_zone, _generator.gamble_weights()
	)
	_receive(item, false)
	return item


## Dismantles an unequipped item into forge materials. Returns false for equipped or
## unknown items.
func dismantle(uid: int) -> bool:
	var item: Item = _account.inventory.items.get(uid)
	if item == null or not _account.inventory.remove(uid):
		return false
	_salvage(item)
	return true


func _on_boss_killed(zone: int) -> void:
	var chest_items: int = _params.get_int(&"boss_chest_items")
	if not zone in _run.boss_chests_claimed:
		_run.boss_chests_claimed.append(zone)
		_roll_drops(zone, 1, 1.0, chest_items)
	else:
		_roll_drops(zone, 1, drop_chance() * _params.get_value(&"boss_farm_drop_mult"), chest_items)


func _roll_drops(zone: int, rolls: int, chance: float, items_per_drop: int) -> void:
	if rolls <= 0 or chance <= 0.0:
		return
	var rng: RandomNumberGenerator = _rng.stream(RngStreams.LOOT)
	for _i: int in rolls:
		if rng.randf() >= chance:
			continue
		for _j: int in items_per_drop:
			var item_type: StringName = _generator.random_item_type(rng)
			_receive(_generator.generate(rng, item_type, zone, _generator.drop_weights()), true)


## Adds [param item] to the inventory; [param filtered] items must pass the Loot
## Filter first.
func _receive(item: Item, filtered: bool) -> void:
	if filtered and not LootFilter.keeps(item, _account.loot_filter, _account.max_zone_reached):
		_salvage(item)
		item_received.emit(item, false)
		return
	var inventory: InventoryState = _account.inventory
	var before: Array[int] = []
	before.assign(inventory.equipped.values())
	var uid: int = inventory.add(item)
	if inventory.auto_equip and _equipment.try_upgrade(_run, uid):
		item_auto_equipped.emit(item)
	var kept: bool = true
	if inventory.stash_items().size() > _params.get_int(&"stash_capacity"):
		# The stash is full: the new item (or the one it replaced) is dismantled.
		var spare: int = uid
		if inventory.is_equipped(uid):
			for old_uid: int in before:
				if not inventory.is_equipped(old_uid):
					spare = old_uid
		kept = spare != uid
		dismantle(spare)
	item_received.emit(item, kept)


func _salvage(item: Item) -> void:
	_account.add_material(_generator.dismantle_material(item), _generator.dismantle_amount(item))
