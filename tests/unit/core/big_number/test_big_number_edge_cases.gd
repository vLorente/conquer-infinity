extends GdUnitTestSuite
## Edge-case tests for BigNumber (src/core/big_number/big_number.gd).


func _assert_big(actual: BigNumber, mantissa: float, exponent: int) -> void:
	assert_int(actual.exponent).is_equal(exponent)
	assert_float(actual.mantissa).is_equal_approx(mantissa, 1e-9)


func test_normalization_of_point_three_is_exact() -> void:
	assert_int(BigNumber.from_float(0.3).compare(BigNumber.from_parts(3.0, -1))).is_equal(0)


func test_subnormal_input_flushes_to_zero() -> void:
	assert_bool(BigNumber.from_float(5e-324).is_zero()).is_true()


func test_add_mixed_signs_across_exponents() -> void:
	_assert_big(BigNumber.from_parts(1.0, 10).add(BigNumber.from_parts(-5.0, 9)), 5.0, 9)
	# Catastrophic cancellation: compare with a relative tolerance, not digit by digit.
	var cancelled: BigNumber = BigNumber.from_parts(-1.0, 10).add(BigNumber.from_parts(9.99, 9))
	assert_bool(cancelled.is_equal_approx(BigNumber.from_parts(-1.0, 7), 1e-9)).is_true()


func test_precision_gap_boundary() -> void:
	var base: BigNumber = BigNumber.from_parts(1.0, 20)
	assert_bool(base.add(BigNumber.from_parts(1.0, 3)).compare(base) == 0).is_true()  # gap 17
	assert_bool(base.add(BigNumber.from_parts(1.0, 2)).compare(base) == 0).is_true()  # gap 18


func test_compare_two_negatives_same_exponent() -> void:
	assert_bool(BigNumber.from_parts(-3.0, 5).lt(BigNumber.from_parts(-2.0, 5))).is_true()


func test_negative_multiplication_and_division() -> void:
	_assert_big(BigNumber.from_parts(-2.0, 3).mul(BigNumber.from_parts(-3.0, 4)), 6.0, 7)
	_assert_big(BigNumber.from_float(1.0).div(BigNumber.from_float(9.0)), 1.0 / 0.9, -1)
	assert_bool(BigNumber.from_parts(5.0, 50).mul_scalar(0.0).is_zero()).is_true()
	_assert_big(BigNumber.from_parts(5.0, 50).mul_scalar(-2.0), -1.0, 51)


func test_mul_scalar_with_huge_factor_does_not_overflow() -> void:
	_assert_big(BigNumber.from_parts(9.0, 400).mul_scalar(1e308), 9.0, 708)


func test_to_float_at_float_boundary() -> void:
	assert_float(BigNumber.from_parts(1.0, 308).to_float()).is_equal(1e308)
	assert_float(BigNumber.from_parts(1.0, 309).to_float()).is_equal(INF)


func test_from_log10_negative_and_non_finite() -> void:
	_assert_big(BigNumber.from_log10(-2.0), 1.0, -2)
	(
		assert_error(func() -> void: BigNumber.from_log10(INF))
		. is_push_error("BigNumber.from_log10: non-finite input inf")
	)


func test_pow_float_fractional_and_negative_powers() -> void:
	assert_float(BigNumber.from_float(100.0).pow_float(0.5).to_float()).is_equal_approx(10.0, 1e-9)
	_assert_big(BigNumber.from_float(10.0).pow_float(-3.0), 1.0, -3)
	(
		assert_error(func() -> void: BigNumber.from_float(-4.0).pow_float(2.0))
		. is_push_error("BigNumber.pow_float: negative base is not supported")
	)
	(
		assert_error(func() -> void: BigNumber.zero().pow_float(-1.0))
		. is_push_error("BigNumber.pow_float: zero to a negative power")
	)


func test_sub_and_div_in_place() -> void:
	var life: BigNumber = BigNumber.from_parts(5.0, 20)
	var returned: BigNumber = life.sub_in_place(BigNumber.from_parts(2.0, 20))
	assert_object(returned).is_same(life)
	_assert_big(life, 3.0, 20)
	life.div_in_place(BigNumber.from_parts(3.0, 10))
	_assert_big(life, 1.0, 10)


func test_from_array_rejects_wrong_types() -> void:
	(
		assert_error(func() -> void: BigNumber.from_array(["1.0", 2]))
		. is_push_error('BigNumber.from_array expects [mantissa, exponent], got ["1.0", 2]')
	)


func test_is_equal_approx_with_opposite_signs() -> void:
	var positive: BigNumber = BigNumber.from_parts(1.0, 5)
	assert_bool(positive.is_equal_approx(positive.negated())).is_false()
