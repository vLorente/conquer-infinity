extends Node
## Session orchestrator (autoload: Game).
##
## Owns the [GameSession], feeds it real time from GameClock and receives commands
## from the UI. The UI reads [member session] but never mutates it directly.
##
## Nothing is loaded or saved until [method start] is called by the main screen, so
## unit tests (which never open that scene) never touch the player's save files.

## Emitted after a session is started or replaced.
signal session_started

var session: GameSession
var _running: bool = false


func _ready() -> void:
	GameClock.ticked.connect(_on_clock_ticked)


## Loads the save (or starts a new game) and begins simulating.
func start() -> void:
	if _running:
		return
	var loader: SaveLoader = SaveService.load_save()
	if loader.status == SaveLoader.Status.OK:
		session = GameSession.from_snapshot(_game_data(), loader.data)
	else:
		session = GameSession.new(
			_game_data(), AccountState.new(), RunState.new(), RngStreams.create_random()
		)
	SaveService.set_snapshot_provider(session.snapshot)
	_running = true
	session_started.emit()


## True once [method start] has run.
func is_running() -> bool:
	return _running


## True when progress is not being saved because the save on disk is unusable
## (corrupt or from a newer build). The UI must warn the player.
func is_save_blocked() -> bool:
	return SaveService.writes_blocked()


## Buys an item of [param item_type] in the Gambling Shop.
func gamble(item_type: StringName) -> Item:
	return session.loot.gamble(item_type) if _running else null


## Equips [param uid] in [param slot].
func equip(uid: int, slot: StringName) -> bool:
	return _running and session.equipment.equip(uid, slot)


## Dismantles the stash item [param uid] into forge materials.
func dismantle(uid: int) -> bool:
	return _running and session.loot.dismantle(uid)


## Turns automatic equipping of better items on or off.
func set_auto_equip(enabled: bool) -> void:
	if _running:
		session.account.inventory.auto_equip = enabled


## Loot Filter: keeps only items of [param item_type] of [param rarity] or better.
func set_filter_min_rarity(item_type: StringName, rarity: int) -> void:
	if _running and rarity >= Item.Rarity.COMMON and rarity <= Item.Rarity.UNIQUE:
		session.account.loot_filter.min_rarity[item_type] = rarity
		session.account.loot_filter.touch()


## Loot Filter: turns the item level rule on or off, with its zone [param margin].
func set_filter_ilvl_rule(enabled: bool, margin: int) -> void:
	if _running:
		session.account.loot_filter.ilvl_rule_enabled = enabled
		session.account.loot_filter.ilvl_margin = maxi(margin, 0)
		session.account.loot_filter.touch()


## Loot Filter: adds or removes [param affix_id] from the wanted affixes.
func set_filter_affix_wanted(affix_id: StringName, wanted: bool) -> void:
	if not _running:
		return
	var affixes: Array[StringName] = session.account.loot_filter.wanted_affixes
	if wanted and not affix_id in affixes:
		affixes.append(affix_id)
	elif not wanted:
		affixes.erase(affix_id)
	session.account.loot_filter.touch()


## Loot Filter: worst Tier (1–10) a wanted affix may have.
func set_filter_min_tier(tier: int) -> void:
	if _running:
		session.account.loot_filter.min_tier = clampi(tier, 1, LootFilterState.WORST_TIER)
		session.account.loot_filter.touch()


## Manual attack on the current enemy.
func click() -> void:
	if _running:
		session.combat.click()


## Buys one rank of [param node_id] if affordable. Returns true on success.
func assign_rank(node_id: StringName) -> bool:
	return _running and session.tree.assign(session.run, node_id)


## "Challenge Boss": fights the next unlocked Area Boss right away.
func challenge_boss() -> bool:
	return _running and session.combat.challenge_boss()


## Enables or disables automatic advance to the next zone.
func set_auto_advance(enabled: bool) -> void:
	if _running:
		session.combat.set_auto_advance(enabled)


func _game_data() -> GameData:
	return GameData.new(
		DataRegistry.balance,
		DataRegistry.passive_nodes,
		DataRegistry.item_bases,
		DataRegistry.affixes,
		DataRegistry.uniques
	)


func _on_clock_ticked(elapsed_sec: float, is_jump: bool) -> void:
	if _running:
		session.advance(elapsed_sec, is_jump)
