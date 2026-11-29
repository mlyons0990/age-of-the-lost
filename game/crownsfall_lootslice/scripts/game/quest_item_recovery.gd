extends RefCounted
## Reconstruct required items from persisted guardian deaths and per-quest collection receipts.
## Legacy saves only stored a count: attribute that many dead pages in stable marker order once.
static func pending(record: Dictionary, pages: Array, dead: Dictionary, required: int) -> Array:
	var progress := maxi(0, int(record.get("progress", 0)))
	if not record.get("collected_pages") is Dictionary:
		var receipts := {}
		var remaining := progress
		for p in pages:
			if remaining > 0 and dead.has(p.guardian) and not receipts.has(p.page):
				receipts[p.page] = true
				remaining -= 1
		record["collected_pages"] = receipts
	var out := []
	var seen := {}
	var capacity := maxi(0, required - progress)
	for p in pages:
		if out.size() >= capacity: break
		if not seen.has(p.page) and dead.has(p.guardian) and not record.collected_pages.has(p.page):
			out.append(p)
			seen[p.page] = true
	return out
