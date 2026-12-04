extends GdUnitTestSuite
## Tests for BigNumber (src/core/big_number/big_number.gd).


func _assert_big(actual: BigNumber, mantissa: float, exponent: int) -> void:
	assert_int(actual.exponent).is_equal(exponent)
	assert_float(actual.mantissa).is_equal_approx(mantissa, 1e-9)


# --- Normalisation -----------------------------------------------------------


func test_new_normalizes_large_mantissa() -> void:
	_assert_big(BigNumber.from_parts(1234.5, 0), 1.2345, 3)


func test_new_normalizes_small_mantissa() -> void:
	_assert_big(BigNumber.from_parts(0.05, 10), 5.0, 8)


func test_zero_has_zero_exponent() -> void:
	_assert_big(BigNumber.from_parts(0.0, 99), 0.0, 0)
	assert_bool(BigNumber.zero().is_zero()).is_true()


func test_negative_values_keep_sign() -> void:
	var n: BigNumber = BigNumber.from_float(-2500.0)
	_assert_big(n, -2.5, 3)
	assert_bool(n.is_negative()).is_true()


func test_from_float_exact_power_of_ten() -> void:
	_assert_big(BigNumber.from_float(1000.0), 1.0, 3)


func test_from_log10() -> void:
	_assert_big(BigNumber.from_log10(30.5), sqrt(10.0), 30)


func test_non_finite_mantissa_becomes_zero() -> void:
	var n: BigNumber = BigNumber.from_float(INF)
	assert_bool(n.is_zero()).is_true()
	(
		assert_error(func() -> void: BigNumber.from_float(NAN))
		. is_push_error("BigNumber: non-finite mantissa nan")
	)


# --- Arithmetic --------------------------------------------------------------


func test_add_same_exponent() -> void:
	_assert_big(BigNumber.from_float(500.0).add(BigNumber.from_float(700.0)), 1.2, 3)


func test_add_different_exponents() -> void:
	_assert_big(BigNumber.from_parts(1.0, 10).add(BigNumber.from_parts(5.0, 9)), 1.5, 10)


func test_add_ignores_negligible_operand() -> void:
	var big: BigNumber = BigNumber.from_parts(3.0, 50)
	_assert_big(big.add(BigNumber.from_parts(9.0, 20)), 3.0, 50)
	_assert_big(BigNumber.from_parts(9.0, 20).add(big), 3.0, 50)


func test_add_zero_returns_other() -> void:
	_assert_big(BigNumber.zero().add(BigNumber.from_parts(4.0, 7)), 4.0, 7)


func test_sub_can_go_negative() -> void:
	_assert_big(BigNumber.from_float(100.0).sub(BigNumber.from_float(250.0)), -1.5, 2)


func test_sub_to_zero() -> void:
	var n: BigNumber = BigNumber.from_parts(7.5, 40)
	assert_bool(n.sub(n.copy()).is_zero()).is_true()


func test_mul_adds_exponents() -> void:
	_assert_big(BigNumber.from_parts(2.0, 100).mul(BigNumber.from_parts(6.0, 250)), 1.2, 351)


func test_mul_scalar() -> void:
	_assert_big(BigNumber.from_parts(4.0, 12).mul_scalar(2.5), 1.0, 13)


func test_div() -> void:
	_assert_big(BigNumber.from_parts(1.0, 300).div(BigNumber.from_parts(4.0, 100)), 2.5, 199)


func test_div_by_zero_returns_zero_with_error() -> void:
	(
		assert_error(func() -> void: BigNumber.one().div(BigNumber.zero()))
		. is_push_error("BigNumber.div: division by zero")
	)


func test_pow_float_matches_exponential_growth() -> void:
	# Enemy life growth: 1.18^149 (GDD Progression §2.1).
	var expected_log: float = 149.0 * log(1.18) / log(10.0)
	var result: BigNumber = BigNumber.from_float(1.18).pow_float(149.0)
	assert_float(result.log10()).is_equal_approx(expected_log, 1e-9)


func test_pow_float_zero_cases() -> void:
	_assert_big(BigNumber.zero().pow_float(0.0), 1.0, 0)
	assert_bool(BigNumber.zero().pow_float(3.0).is_zero()).is_true()


func test_huge_values_beyond_float_range() -> void:
	var huge: BigNumber = BigNumber.from_parts(5.0, 300).mul(BigNumber.from_parts(4.0, 300))
	_assert_big(huge, 2.0, 601)
	assert_float(huge.to_float()).is_equal(INF)


# --- In place ------------------------------------------------------------------


func test_in_place_operations_mutate_and_return_self() -> void:
	var n: BigNumber = BigNumber.from_float(10.0)
	var returned: BigNumber = n.add_in_place(BigNumber.from_float(5.0))
	assert_object(returned).is_same(n)
	n.mul_in_place(BigNumber.from_float(2.0)).mul_scalar_in_place(10.0)
	_assert_big(n, 3.0, 2)


func test_pure_operations_do_not_mutate() -> void:
	var a: BigNumber = BigNumber.from_float(10.0)
	a.add(BigNumber.from_float(5.0))
	a.mul(BigNumber.from_float(5.0))
	_assert_big(a, 1.0, 1)


# --- Comparison ----------------------------------------------------------------


func test_compare_by_exponent_then_mantissa() -> void:
	var small: BigNumber = BigNumber.from_parts(9.0, 10)
	var big: BigNumber = BigNumber.from_parts(1.0, 11)
	assert_int(small.compare(big)).is_equal(-1)
	assert_int(big.compare(small)).is_equal(1)
	assert_int(big.compare(big.copy())).is_equal(0)
	assert_bool(BigNumber.from_parts(2.0, 5).gt(BigNumber.from_parts(1.5, 5))).is_true()


func test_compare_with_signs() -> void:
	var negative_big: BigNumber = BigNumber.from_parts(-9.0, 50)
	var negative_small: BigNumber = BigNumber.from_parts(-1.0, 2)
	assert_bool(negative_big.lt(negative_small)).is_true()
	assert_bool(negative_small.lt(BigNumber.zero())).is_true()
	assert_bool(BigNumber.zero().lt(BigNumber.from_parts(1.0, -5))).is_true()


func test_min_max() -> void:
	var a: BigNumber = BigNumber.from_parts(3.0, 8)
	var b: BigNumber = BigNumber.from_parts(2.0, 9)
	assert_bool(BigNumber.max_of(a, b).compare(b) == 0).is_true()
	assert_bool(BigNumber.min_of(a, b).compare(a) == 0).is_true()


func test_is_equal_approx_across_exponent_boundary() -> void:
	var almost: BigNumber = BigNumber.from_parts(9.9999999999, 2)
	assert_bool(almost.is_equal_approx(BigNumber.from_float(1000.0), 1e-9)).is_true()
	assert_bool(almost.is_equal_approx(BigNumber.from_float(1001.0), 1e-9)).is_false()


# --- Conversion and serialisation ----------------------------------------------


func test_to_float() -> void:
	assert_float(BigNumber.from_parts(1.5, 3).to_float()).is_equal_approx(1500.0, 1e-9)
	assert_float(BigNumber.from_parts(1.0, -400).to_float()).is_equal(0.0)


func test_log10() -> void:
	assert_float(BigNumber.from_parts(1.0, 88).log10()).is_equal_approx(88.0, 1e-12)
	assert_float(BigNumber.zero().log10()).is_equal(-INF)


func test_array_roundtrip_through_json() -> void:
	var original: BigNumber = BigNumber.from_parts(7.123456789, 2999)
	var json_text: String = JSON.stringify(original.to_array())
	var restored: BigNumber = BigNumber.from_array(JSON.parse_string(json_text) as Array)
	_assert_big(restored, 7.123456789, 2999)


func test_from_array_rejects_bad_input() -> void:
	(
		assert_error(func() -> void: BigNumber.from_array([1.0]))
		. is_push_error("BigNumber.from_array expects [mantissa, exponent], got [1.0]")
	)
