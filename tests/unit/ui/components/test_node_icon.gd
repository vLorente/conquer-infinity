extends GdUnitTestSuite
## Tests for NodeIcon (src/ui/components/node_icon.gd).


func test_every_tree_node_has_an_icon_file() -> void:
	for node: PassiveNodeDef in SimFixtures.nodes().values():
		var path: String = NodeIcon.icon_path(node.id)
		assert_str(path).is_not_empty()
		assert_bool(ResourceLoader.exists(path)).is_true()


func test_every_node_kind_has_a_frame_file() -> void:
	for node: PassiveNodeDef in SimFixtures.nodes().values():
		assert_bool(ResourceLoader.exists(NodeIcon.frame_path(node.kind))).is_true()


func test_unknown_kind_falls_back_to_the_minor_frame() -> void:
	assert_str(NodeIcon.frame_path(&"other")).ends_with("marco_menor.aseprite")


func test_icon_sits_centred_in_its_frame() -> void:
	var node: PassiveNodeDef = SimFixtures.nodes()[&"warrior_battle_rhythm"]
	var icon: NodeIcon = auto_free(NodeIcon.new(node))
	var inner: TextureRect = icon.get_child(1)
	assert_vector(inner.position).is_equal(Vector2(12, 12))
