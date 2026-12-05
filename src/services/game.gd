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
		session = GameSession.from_snapshot(
			DataRegistry.balance, DataRegistry.passive_nodes, loader.data
		)
	else:
		session = GameSession.new(
			DataRegistry.balance,
			DataRegistry.passive_nodes,
			AccountState.new(),
			RunState.new(),
			RngStreams.create_random()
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


func _on_clock_ticked(elapsed_sec: float, is_jump: bool) -> void:
	if _running:
		session.advance(elapsed_sec, is_jump)
