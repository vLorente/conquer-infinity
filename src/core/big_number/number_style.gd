class_name NumberStyle
extends RefCounted
## Locale-dependent presentation rules for BigNumberFormatter.
##
## Core code stays free of player-facing text: the UI layer builds a NumberStyle from
## translated strings (see [method from_translations]) and passes it to the formatter.

## Translation keys used by [method from_translations].
const KEY_DECIMAL_SEPARATOR: String = "NUMBER_DECIMAL_SEPARATOR"
const KEY_SUFFIX_PREFIX: String = "NUMBER_SUFFIX_"
## Number of suffix groups looked up in the translations (10^3 ... 10^33).
const SUFFIX_GROUP_COUNT: int = 11

## Character placed between the integer and decimal parts.
var decimal_separator: String = "."
## Suffix per power of 1000; index 0 (no suffix) is always "".
var suffixes: PackedStringArray = PackedStringArray([""])
## Highest power-of-1000 group shown with a suffix; larger values use scientific.
var max_suffix_group: int = 0


func _init(
	p_decimal_separator: String = ".",
	p_suffixes: PackedStringArray = PackedStringArray([""]),
	p_max_suffix_group: int = -1
) -> void:
	decimal_separator = p_decimal_separator
	suffixes = p_suffixes
	if suffixes.is_empty() or suffixes[0] != "":
		suffixes.insert(0, "")
	var last_group: int = suffixes.size() - 1
	max_suffix_group = (
		last_group if p_max_suffix_group < 0 else mini(p_max_suffix_group, last_group)
	)


## Builds a style from a translation function such as [method Object.tr].
## [param translate] receives a key and returns the translated text.
static func from_translations(translate: Callable, p_max_suffix_group: int = -1) -> NumberStyle:
	var parts: PackedStringArray = PackedStringArray([""])
	for group: int in range(1, SUFFIX_GROUP_COUNT + 1):
		parts.append(str(translate.call(KEY_SUFFIX_PREFIX + str(group * 3))))
	return NumberStyle.new(str(translate.call(KEY_DECIMAL_SEPARATOR)), parts, p_max_suffix_group)
