class_name BigNumberFormatter
extends RefCounted
## Turns BigNumber values into player-facing strings (GDD Offline & Platform §4.3).
##
## Three notations chosen by the player. Suffix notation switches to scientific
## beyond [member NumberStyle.max_suffix_group]. Separators and suffixes come from an
## injected [NumberStyle], built by the UI from the translation tables.

enum Notation { SUFFIX, SCIENTIFIC, ENGINEERING }

## Values whose magnitude is below 10^this are shown in scientific notation.
const MIN_PLAIN_EXPONENT: int = -2


## Formats [param value] with [param notation], [param style] and [param decimals].
static func format(
	value: BigNumber, notation: Notation, style: NumberStyle, decimals: int = 2
) -> String:
	if value.is_zero():
		return "0"
	var sign_prefix: String = "-" if value.is_negative() else ""
	var magnitude: BigNumber = value.abs_value()
	var text: String
	if magnitude.exponent < MIN_PLAIN_EXPONENT:
		text = _scientific(magnitude, decimals)
	elif magnitude.exponent < 3:
		text = _fixed(magnitude.to_float(), decimals)
	else:
		match notation:
			Notation.SCIENTIFIC:
				text = _scientific(magnitude, decimals)
			Notation.ENGINEERING:
				text = _engineering(magnitude, decimals)
			_:
				text = _suffix(magnitude, decimals, style)
	return sign_prefix + text.replace(".", style.decimal_separator)


static func _suffix(magnitude: BigNumber, decimals: int, style: NumberStyle) -> String:
	var group: int = magnitude.exponent / 3
	if group > style.max_suffix_group:
		return _scientific(magnitude, decimals)
	var scaled: float = magnitude.mantissa * pow(10.0, magnitude.exponent % 3)
	return _fixed(scaled, decimals) + style.suffixes[group]


static func _scientific(magnitude: BigNumber, decimals: int) -> String:
	return "%se%d" % [_fixed_padded(magnitude.mantissa, decimals), magnitude.exponent]


static func _engineering(magnitude: BigNumber, decimals: int) -> String:
	var remainder: int = posmod(magnitude.exponent, 3)
	var scaled: float = magnitude.mantissa * pow(10.0, remainder)
	return "%se%d" % [_fixed_padded(scaled, decimals), magnitude.exponent - remainder]


## Fixed decimals with trailing zeros removed (1.50 -> 1.5, 2.00 -> 2).
static func _fixed(number: float, decimals: int) -> String:
	var text: String = _fixed_padded(number, decimals)
	if text.contains("."):
		text = text.rstrip("0").rstrip(".")
	return text


## Fixed decimals keeping trailing zeros (used for scientific mantissas).
static func _fixed_padded(number: float, decimals: int) -> String:
	if decimals <= 0:
		return str(floori(number + 1e-9))
	# Truncate instead of rounding so 9.999 never displays as 10.00.
	var factor: float = pow(10.0, decimals)
	var truncated: float = floorf(number * factor + 1e-9) / factor
	return ("%." + str(decimals) + "f") % truncated
