extends GdUnitTestSuite
## Tests for the DataRegistry autoload and the committed generated data.


func test_generated_balance_params_load_with_all_keys() -> void:
	var params: BalanceParams = DataRegistry.load_balance_params(DataRegistry.BALANCE_PARAMS_PATH)
	for key: String in BalanceParams.keys():
		(
			assert_bool(params.values.has(StringName(key)))
			. override_failure_message("missing %s" % key)
			. is_true()
		)


func test_generated_values_match_balance_sheet_calibration() -> void:
	# Values calibrated in the balance sheet (GDD Progression §9.2).
	var params: BalanceParams = DataRegistry.balance
	assert_float(params.get_value(&"enemy_life_growth_t1")).is_equal_approx(1.18, 1e-9)
	assert_float(params.get_value(&"weapon_growth_t1")).is_equal_approx(1.15, 1e-9)
	assert_float(params.get_value(&"damage_per_class_point")).is_equal_approx(0.04, 1e-9)
	assert_int(params.get_int(&"enemies_per_zone")).is_equal(10)
	assert_float(params.get_value(&"offline_cap_hours")).is_equal_approx(4.0, 1e-9)


func test_missing_resource_returns_empty_params_with_error() -> void:
	(
		assert_error(
			func() -> void: DataRegistry.load_balance_params("res://data/generated/nope.tres")
		)
		. is_push_error(
			"DataRegistry: res://data/generated/nope.tres not found; run tools/import_data.gd"
		)
	)


func test_get_value_of_missing_key_logs_error() -> void:
	var params: BalanceParams = BalanceParams.new()
	(
		assert_error(func() -> void: params.get_value(&"ghost"))
		. is_push_error("BalanceParams: missing key 'ghost'")
	)


func test_generated_passive_nodes_load() -> void:
	var nodes: Dictionary[StringName, PassiveNodeDef] = DataRegistry.load_passive_nodes(
		DataRegistry.PASSIVE_NODES_PATH
	)
	assert_int(nodes.size()).is_greater_equal(4)


func test_missing_passive_nodes_return_empty_with_error() -> void:
	(
		assert_error(
			func() -> void: DataRegistry.load_passive_nodes("res://data/generated/nope.tres")
		)
		. is_push_error(
			"DataRegistry: res://data/generated/nope.tres not found; run tools/import_data.gd"
		)
	)


func test_wrong_resource_type_logs_error() -> void:
	(
		assert_error(
			func() -> void: DataRegistry.load_passive_nodes(DataRegistry.BALANCE_PARAMS_PATH)
		)
		. is_push_error(
			"DataRegistry: %s is not a PassiveNodeTable resource" % DataRegistry.BALANCE_PARAMS_PATH
		)
	)
