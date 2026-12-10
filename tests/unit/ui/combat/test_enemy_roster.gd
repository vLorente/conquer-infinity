extends GdUnitTestSuite
## Tests for the enemy, biome and barrier choice of EnemyRoster (src/ui/combat/enemy_roster.gd).


func test_zones_up_to_100_are_biome_one() -> void:
	assert_int(EnemyRoster.biome(1)).is_equal(1)
	assert_int(EnemyRoster.biome(100)).is_equal(1)


func test_zone_101_switches_to_biome_two() -> void:
	assert_int(EnemyRoster.biome(101)).is_equal(2)
	assert_int(EnemyRoster.biome(200)).is_equal(2)


func test_zone_201_starts_over_at_biome_one() -> void:
	assert_int(EnemyRoster.biome(201)).is_equal(1)


func test_standard_enemies_come_from_the_zone_biome() -> void:
	assert_str(EnemyRoster.standard_path(5, 0)).starts_with("res://assets/enemies/bioma_1/")
	assert_str(EnemyRoster.standard_path(105, 0)).starts_with("res://assets/enemies/bioma_2/")


func test_a_wave_shows_every_standard_enemy_of_its_biome() -> void:
	var seen: Dictionary[String, bool] = {}
	for index: int in 10:
		seen[EnemyRoster.standard_path(7, index)] = true
	assert_int(seen.size()).is_equal(4)


func test_minibosses_follow_the_art_zones() -> void:
	var path: String = "res://assets/enemies/bioma_%d/%s.aseprite"
	assert_str(EnemyRoster.miniboss_path(10)).is_equal(path % [1, "centurion_hueco"])
	assert_str(EnemyRoster.miniboss_path(40)).is_equal(path % [1, "portaestandarte_maldito"])
	assert_str(EnemyRoster.miniboss_path(130)).is_equal(path % [2, "reina_de_la_colmena"])


func test_second_miniboss_appearance_uses_its_palette_variant() -> void:
	var path: String = "res://assets/enemies/bioma_%d/%s.aseprite"
	assert_str(EnemyRoster.miniboss_path(60)).is_equal(path % [1, "centurion_hueco_variante"])
	assert_str(EnemyRoster.miniboss_path(190)).is_equal(path % [2, "druida_podrido_variante"])


func test_area_bosses_and_their_barriers() -> void:
	assert_str(EnemyRoster.boss_path(50)).is_equal(
		"res://assets/bosses/senor_de_la_carrona.aseprite"
	)
	assert_str(EnemyRoster.boss_path(200)).is_equal("res://assets/bosses/rey_ahogado.aseprite")
	assert_str(EnemyRoster.barrier_kind(100)).is_equal("runica")
	assert_str(EnemyRoster.barrier_kind(150)).is_equal("cristales")


func test_every_roster_sprite_exists() -> void:
	var paths: PackedStringArray = []
	for zone: int in range(1, 201):
		paths.append(EnemyRoster.standard_path(zone, 0))
		if zone % 10 == 0 and zone % 50 != 0:
			paths.append(EnemyRoster.miniboss_path(zone))
		if zone % 50 == 0:
			paths.append(EnemyRoster.boss_path(zone))
		paths.append(EnemyRoster.background_path(zone, "far"))
	for path: String in paths:
		assert_bool(FileAccess.file_exists(path)).override_failure_message(path).is_true()
