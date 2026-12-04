class_name GameVersion
extends RefCounted
## Version information for Conquer Infinity.
##
## The version string follows semantic versioning (MAJOR.MINOR.PATCH) and must
## match `application/config/version` in project.godot.

const SEMVER_PATTERN: String = "^(0|[1-9]\\d*)\\.(0|[1-9]\\d*)\\.(0|[1-9]\\d*)$"


## Returns the version declared in project.godot.
static func current() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0.0.0"))


## Returns true when [param version] is a valid MAJOR.MINOR.PATCH string.
static func is_valid_semver(version: String) -> bool:
	var regex: RegEx = RegEx.new()
	regex.compile(SEMVER_PATTERN)
	return regex.search(version) != null


## Splits a semantic version into its three integer parts.
## Returns an empty array when the string is not valid.
static func parse(version: String) -> PackedInt32Array:
	if not is_valid_semver(version):
		return PackedInt32Array()
	var parts: PackedStringArray = version.split(".")
	return PackedInt32Array([int(parts[0]), int(parts[1]), int(parts[2])])
