extends GdUnitTestSuite
## Tests for BigNumberFormatter and NumberStyle (src/core/big_number/).

const SUFFIXES: PackedStringArray = [
	"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"
]

var _en: NumberStyle = NumberStyle.new(".", SUFFIXES)
var _es: NumberStyle = NumberStyle.new(",", SUFFIXES)


func _fmt(value: BigNumber, style: NumberStyle = _en, decimals: int = 2) -> String:
	return BigNumberFormatter.format(value, BigNumberFormatter.Notation.SUFFIX, style, decimals)


func _translate_stub(key: String) -> String:
	var table: Dictionary = {"NUMBER_DECIMAL_SEPARATOR": ",", "NUMBER_SUFFIX_3": "mil"}
	return table.get(key, "?")


func test_zero() -> void:
	assert_str(_fmt(BigNumber.zero())).is_equal("0")


func test_plain_values_without_suffix() -> void:
	assert_str(_fmt(BigNumber.from_float(42.0))).is_equal("42")
	assert_str(_fmt(BigNumber.from_float(999.5))).is_equal("999.5")
	assert_str(_fmt(BigNumber.from_float(1.257))).is_equal("1.25")
	assert_str(_fmt(BigNumber.from_float(0.5))).is_equal("0.5")


func test_tiny_values_use_scientific() -> void:
	assert_str(_fmt(BigNumber.from_float(0.004))).is_equal("4.00e-3")


func test_thousand_boundary() -> void:
	assert_str(_fmt(BigNumber.from_float(999.99))).is_equal("999.99")
	assert_str(_fmt(BigNumber.from_float(1000.0))).is_equal("1K")


func test_suffixes() -> void:
	assert_str(_fmt(BigNumber.from_float(1500.0))).is_equal("1.5K")
	assert_str(_fmt(BigNumber.from_parts(2.34, 7))).is_equal("23.4M")
	assert_str(_fmt(BigNumber.from_parts(1.0, 9))).is_equal("1B")
	assert_str(_fmt(BigNumber.from_parts(4.56, 35))).is_equal("456Dc")


func test_suffix_falls_back_to_scientific_after_last_suffix() -> void:
	assert_str(_fmt(BigNumber.from_parts(1.5, 36))).is_equal("1.50e36")


func test_configurable_suffix_threshold() -> void:
	var short_style: NumberStyle = NumberStyle.new(".", SUFFIXES, 2)
	assert_str(_fmt(BigNumber.from_parts(2.0, 8), short_style)).is_equal("200M")
	assert_str(_fmt(BigNumber.from_parts(2.0, 9), short_style)).is_equal("2.00e9")


func test_truncates_instead_of_rounding_up() -> void:
	assert_str(_fmt(BigNumber.from_parts(9.9999, 5))).is_equal("999.99K")


func test_zero_decimals() -> void:
	assert_str(_fmt(BigNumber.from_parts(1.999, 4), _en, 0)).is_equal("19K")


func test_scientific_notation() -> void:
	var text: String = BigNumberFormatter.format(
		BigNumber.from_parts(1.5, 30), BigNumberFormatter.Notation.SCIENTIFIC, _en
	)
	assert_str(text).is_equal("1.50e30")


func test_engineering_notation() -> void:
	var text: String = BigNumberFormatter.format(
		BigNumber.from_parts(1.5, 31), BigNumberFormatter.Notation.ENGINEERING, _en
	)
	assert_str(text).is_equal("15.00e30")


func test_spanish_decimal_comma() -> void:
	assert_str(_fmt(BigNumber.from_float(1500.0), _es)).is_equal("1,5K")
	assert_str(_fmt(BigNumber.from_parts(2.5, 7), _es)).is_equal("25M")
	assert_str(_fmt(BigNumber.from_parts(1.5, 40), _es)).is_equal("1,50e40")


func test_negative_values() -> void:
	assert_str(_fmt(BigNumber.from_float(-2500.0))).is_equal("-2.5K")
	var text: String = BigNumberFormatter.format(
		BigNumber.from_parts(-1.5, 40), BigNumberFormatter.Notation.SCIENTIFIC, _en
	)
	assert_str(text).is_equal("-1.50e40")


func test_style_from_translations() -> void:
	var style: NumberStyle = NumberStyle.from_translations(_translate_stub)
	assert_str(style.decimal_separator).is_equal(",")
	assert_str(style.suffixes[1]).is_equal("mil")
	assert_int(style.suffixes.size()).is_equal(NumberStyle.SUFFIX_GROUP_COUNT + 1)


func test_project_translations_provide_number_keys() -> void:
	TranslationServer.set_locale("es")
	var style: NumberStyle = NumberStyle.from_translations(TranslationServer.translate)
	TranslationServer.set_locale("en")
	assert_str(style.decimal_separator).is_equal(",")
	assert_str(style.suffixes[1]).is_equal("K")
	assert_str(style.suffixes[11]).is_equal("Dc")
