class_name BigNumber
extends RefCounted
## Arbitrary-magnitude number stored as mantissa x 10^exponent.
##
## The mantissa is normalised so that 1 <= |mantissa| < 10 (or exactly 0).
## Used for every scaling quantity of the game (life, damage, gold, XP, costs),
## which exceed the float range (~1e308) in the late game.
##
## Arithmetic methods return new instances. Methods suffixed with [code]_in_place[/code]
## mutate the receiver and return it, for hot simulation loops.

## Beyond this exponent gap, adding the smaller operand cannot change the result.
const MAX_PRECISION_GAP: int = 17
## Mantissas below this magnitude (subnormal territory) are flushed to zero.
const MIN_MAGNITUDE: float = 1e-300
## Largest exponent that still converts to a finite float.
const MAX_FLOAT_EXPONENT: int = 308

var mantissa: float = 0.0
var exponent: int = 0


func _init(p_mantissa: float = 0.0, p_exponent: int = 0) -> void:
	mantissa = p_mantissa
	exponent = p_exponent
	_normalize()


# --- Construction -------------------------------------------------------------


## Returns a new zero.
static func zero() -> BigNumber:
	return BigNumber.new(0.0, 0)


## Returns a new one.
static func one() -> BigNumber:
	return BigNumber.new(1.0, 0)


## Builds a BigNumber from a native float.
static func from_float(value: float) -> BigNumber:
	return BigNumber.new(value, 0)


## Builds a BigNumber from mantissa and exponent (normalised automatically).
static func from_parts(p_mantissa: float, p_exponent: int) -> BigNumber:
	return BigNumber.new(p_mantissa, p_exponent)


## Builds a BigNumber from 10^[param log_value] (positive result).
## Non-finite input logs an error and returns zero.
static func from_log10(log_value: float) -> BigNumber:
	if not is_finite(log_value):
		push_error("BigNumber.from_log10: non-finite input %s" % log_value)
		return BigNumber.zero()
	var exp_part: int = floori(log_value)
	return BigNumber.new(pow(10.0, log_value - exp_part), exp_part)


## Builds a BigNumber from its serialised form [code][mantissa, exponent][/code].
static func from_array(data: Array) -> BigNumber:
	if (
		data.size() != 2
		or not (data[0] is float or data[0] is int)
		or not (data[1] is float or data[1] is int)
	):
		push_error("BigNumber.from_array expects [mantissa, exponent], got %s" % [data])
		return BigNumber.zero()
	return BigNumber.new(float(data[0]), int(data[1]))


## Returns an independent copy.
func copy() -> BigNumber:
	var result: BigNumber = BigNumber.new()
	result.mantissa = mantissa
	result.exponent = exponent
	return result


## Serialises to [code][mantissa, exponent][/code] (JSON friendly).
func to_array() -> Array:
	return [mantissa, exponent]


# --- Queries -----------------------------------------------------------------


## True when the value is exactly zero.
func is_zero() -> bool:
	return mantissa == 0.0


## True when the value is strictly negative.
func is_negative() -> bool:
	return mantissa < 0.0


## Returns log10(|value|). Returns -INF for zero.
func log10() -> float:
	if is_zero():
		return -INF
	return log(absf(mantissa)) / log(10.0) + exponent


## Converts to float. Returns +/-INF when the value exceeds the float range.
func to_float() -> float:
	if is_zero():
		return 0.0
	if exponent > MAX_FLOAT_EXPONENT:
		return INF if mantissa > 0.0 else -INF
	if exponent < -MAX_FLOAT_EXPONENT:
		return 0.0
	return mantissa * pow(10.0, exponent)


## Compares with [param other]: -1 if smaller, 0 if equal, 1 if greater.
func compare(other: BigNumber) -> int:
	if mantissa == other.mantissa and exponent == other.exponent:
		return 0
	var self_sign: int = signi(sign(mantissa))
	var other_sign: int = signi(sign(other.mantissa))
	if self_sign != other_sign:
		return 1 if self_sign > other_sign else -1
	# Same sign and both non-zero.
	var magnitude_cmp: int = 0
	if exponent != other.exponent:
		magnitude_cmp = 1 if exponent > other.exponent else -1
	else:
		magnitude_cmp = 1 if absf(mantissa) > absf(other.mantissa) else -1
	return magnitude_cmp * self_sign


## True when this value is greater than [param other].
func gt(other: BigNumber) -> bool:
	return compare(other) > 0


## True when this value is greater than or equal to [param other].
func gte(other: BigNumber) -> bool:
	return compare(other) >= 0


## True when this value is lower than [param other].
func lt(other: BigNumber) -> bool:
	return compare(other) < 0


## True when this value is lower than or equal to [param other].
func lte(other: BigNumber) -> bool:
	return compare(other) <= 0


## True when both values are equal within [param relative_tolerance].
func is_equal_approx(other: BigNumber, relative_tolerance: float = 1e-9) -> bool:
	if is_zero() or other.is_zero():
		return is_zero() and other.is_zero()
	if exponent != other.exponent:
		# Values like 9.9999999e2 and 1.0e3 are equal but differ in exponent.
		return (
			absf(log10() - other.log10()) <= relative_tolerance
			and sign(mantissa) == sign(other.mantissa)
		)
	return absf(mantissa - other.mantissa) <= relative_tolerance * absf(mantissa)


# --- Arithmetic (new instances) ---------------------------------------------


## Returns this + [param other].
func add(other: BigNumber) -> BigNumber:
	return copy().add_in_place(other)


## Returns this - [param other].
func sub(other: BigNumber) -> BigNumber:
	return copy().add_in_place(other.negated())


## Returns this * [param other].
func mul(other: BigNumber) -> BigNumber:
	return copy().mul_in_place(other)


## Returns this * [param factor] for a native float factor.
func mul_scalar(factor: float) -> BigNumber:
	return copy().mul_scalar_in_place(factor)


## Returns this / [param other]. Division by zero logs an error and returns zero.
func div(other: BigNumber) -> BigNumber:
	if other.is_zero():
		push_error("BigNumber.div: division by zero")
		return BigNumber.zero()
	return BigNumber.new(mantissa / other.mantissa, exponent - other.exponent)


## Returns this ^ [param power]. Only defined for non-negative bases.
func pow_float(power: float) -> BigNumber:
	if is_zero():
		if power < 0.0:
			push_error("BigNumber.pow_float: zero to a negative power")
			return BigNumber.zero()
		return BigNumber.one() if power == 0.0 else BigNumber.zero()
	if is_negative():
		push_error("BigNumber.pow_float: negative base is not supported")
		return BigNumber.zero()
	return BigNumber.from_log10(log10() * power)


## Returns -this.
func negated() -> BigNumber:
	var result: BigNumber = copy()
	result.mantissa = -mantissa
	return result


## Returns |this|.
func abs_value() -> BigNumber:
	var result: BigNumber = copy()
	result.mantissa = absf(mantissa)
	return result


## Returns the larger of [param a] and [param b] (a copy).
static func max_of(a: BigNumber, b: BigNumber) -> BigNumber:
	return a.copy() if a.gte(b) else b.copy()


## Returns the smaller of [param a] and [param b] (a copy).
static func min_of(a: BigNumber, b: BigNumber) -> BigNumber:
	return a.copy() if a.lte(b) else b.copy()


# --- Arithmetic (in place) ---------------------------------------------------


## Adds [param other] to this value and returns self.
func add_in_place(other: BigNumber) -> BigNumber:
	if other.is_zero():
		return self
	if is_zero():
		mantissa = other.mantissa
		exponent = other.exponent
		return self
	var gap: int = exponent - other.exponent
	if gap > MAX_PRECISION_GAP:
		return self
	if gap < -MAX_PRECISION_GAP:
		mantissa = other.mantissa
		exponent = other.exponent
		return self
	if gap >= 0:
		mantissa += other.mantissa * pow(10.0, -gap)
	else:
		mantissa = mantissa * pow(10.0, gap) + other.mantissa
		exponent = other.exponent
	_normalize()
	return self


## Subtracts [param other] from this value and returns self.
func sub_in_place(other: BigNumber) -> BigNumber:
	mantissa = -mantissa
	add_in_place(other)
	mantissa = -mantissa
	return self


## Divides this value by [param other] and returns self.
## Division by zero logs an error and sets the value to zero.
func div_in_place(other: BigNumber) -> BigNumber:
	if other.is_zero():
		push_error("BigNumber.div: division by zero")
		mantissa = 0.0
		exponent = 0
		return self
	mantissa /= other.mantissa
	exponent -= other.exponent
	_normalize()
	return self


## Multiplies this value by [param other] and returns self.
func mul_in_place(other: BigNumber) -> BigNumber:
	mantissa *= other.mantissa
	exponent += other.exponent
	_normalize()
	return self


## Multiplies this value by a native float and returns self.
## The factor is normalised first so huge factors cannot overflow the mantissa.
func mul_scalar_in_place(factor: float) -> BigNumber:
	return mul_in_place(BigNumber.from_float(factor))


# --- Internal ----------------------------------------------------------------


func _normalize() -> void:
	if mantissa == 0.0 or not is_finite(mantissa):
		if not is_finite(mantissa):
			push_error("BigNumber: non-finite mantissa %s" % mantissa)
		mantissa = 0.0
		exponent = 0
		return
	var magnitude: float = absf(mantissa)
	if magnitude >= 1.0 and magnitude < 10.0:
		return
	if magnitude < MIN_MAGNITUDE:
		mantissa = 0.0
		exponent = 0
		return
	var shift: int = floori(log(magnitude) / log(10.0))
	# Multiplying by an exact power of ten is more precise for negative shifts
	# (0.3 -> 3.0 exactly instead of 2.9999999999999996).
	if shift < 0:
		mantissa *= pow(10.0, -shift)
	else:
		mantissa /= pow(10.0, shift)
	exponent += shift
	# Guard against floating point drift at the boundaries.
	magnitude = absf(mantissa)
	if magnitude >= 10.0:
		mantissa /= 10.0
		exponent += 1
	elif magnitude < 1.0:
		mantissa *= 10.0
		exponent -= 1


func _to_string() -> String:
	return "%se%d" % [mantissa, exponent]
