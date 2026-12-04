extends Node
## Session orchestrator (autoload: Game).
##
## Owns the AccountState, runs the simulation, receives commands from the UI
## and emits simulation events. The UI never mutates state directly.
## Implemented from milestone M2 onwards.
