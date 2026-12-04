extends GdUnitTestSuite
## Example suite for milestone M0: proves the test pipeline works end to end.


func test_current_version_is_valid_semver() -> void:
	assert_bool(GameVersion.is_valid_semver(GameVersion.current())).is_true()


func test_is_valid_semver_accepts_valid_versions() -> void:
	assert_bool(GameVersion.is_valid_semver("0.1.0")).is_true()
	assert_bool(GameVersion.is_valid_semver("12.34.56")).is_true()


func test_is_valid_semver_rejects_invalid_versions() -> void:
	assert_bool(GameVersion.is_valid_semver("1.0")).is_false()
	assert_bool(GameVersion.is_valid_semver("01.0.0")).is_false()
	assert_bool(GameVersion.is_valid_semver("v1.0.0")).is_false()


func test_parse_returns_three_parts() -> void:
	assert_array(GameVersion.parse("1.2.3")).contains_exactly([1, 2, 3])


func test_parse_returns_empty_for_invalid_version() -> void:
	assert_array(GameVersion.parse("not-a-version")).is_empty()
