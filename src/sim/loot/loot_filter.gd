class_name LootFilter
extends RefCounted
## Loot Filter rules (GDD Loot §7.1): decides whether a dropped item is kept.
##
## An item is kept only when it meets every active rule: the minimum rarity of its
## item type, the item level rule (account max zone minus a margin) and, when the
## player wants affixes, at least one wanted affix at the minimum Tier or better.


## True when [param item] passes [param filter] for an account whose highest zone
## is [param max_zone].
static func keeps(item: Item, filter: LootFilterState, max_zone: int) -> bool:
	if item.rarity < filter.min_rarity_of(item.item_type):
		return false
	if filter.ilvl_rule_enabled and item.ilvl < max_zone - filter.ilvl_margin:
		return false
	return filter.wanted_affixes.is_empty() or has_wanted_affix(item, filter)


## True when [param item] has a wanted affix whose Tier is [member
## LootFilterState.min_tier] or better (a lower Tier number is better).
static func has_wanted_affix(item: Item, filter: LootFilterState) -> bool:
	for affix: Dictionary in item.affixes:
		var affix_id: StringName = StringName(str(affix.get("id", "")))
		if affix_id in filter.wanted_affixes and int(affix.get("tier", 0)) <= filter.min_tier:
			return true
	return false
