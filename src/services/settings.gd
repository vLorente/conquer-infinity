extends Node
## Player options stored separately from the save game (autoload: Settings).

const SUPPORTED_LOCALES: PackedStringArray = ["en", "es"]
const DEFAULT_LOCALE: String = "en"


func _ready() -> void:
	apply_locale(detect_locale())


## Picks Spanish when the OS language is Spanish, English otherwise.
func detect_locale() -> String:
	var os_language: String = OS.get_locale_language()
	if os_language in SUPPORTED_LOCALES:
		return os_language
	return DEFAULT_LOCALE


func apply_locale(locale: String) -> void:
	TranslationServer.set_locale(locale if locale in SUPPORTED_LOCALES else DEFAULT_LOCALE)
