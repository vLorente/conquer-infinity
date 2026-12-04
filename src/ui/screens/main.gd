extends Control
## Placeholder main screen for milestone M0.

@onready var _version_label: Label = %VersionLabel


func _ready() -> void:
	_version_label.text = tr("UI_VERSION").format({"version": GameVersion.current()})
