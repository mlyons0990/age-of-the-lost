extends RefCounted
## Isolated native resource state; no legacy MP mirroring.
const R := preload("res://scripts/class_resources.gd")
var class_id := ""
var current := 0.0
var maximum := 0.0
var revision := 0
var last_sequence := -1
var active_casts := {}
const MAX_ACTIVE := 32

func configure(id: String, capacity: float, initial: float) -> bool:
	if not class_id.is_empty() or not R.CLASSES.has(id) or not is_finite(capacity) or not is_finite(initial) or capacity<=0.0: return false
	class_id=id
	maximum=capacity
	current=clampf(initial,0.0,maximum)
	revision+=1
	return true

func resize(capacity: float) -> bool:
	if class_id.is_empty() or not is_finite(capacity) or capacity<=0.0: return false
	maximum=capacity
	current=minf(current,maximum)
	revision+=1
	return true

## A monotonically increasing trusted activation ID prevents replay after retirement.
func spend(sequence: int, expected_revision: int, definition: Dictionary, reduction: float, validated: bool) -> Dictionary:
	if not validated or class_id.is_empty() or sequence<=last_sequence or expected_revision!=revision or active_casts.size()>=MAX_ACTIVE: return {}
	var quote := R.quote_cost(definition,current,maximum,reduction)
	if quote.is_empty(): return {}
	current=float(quote.remaining)
	last_sequence=sequence
	revision+=1
	active_casts[sequence]={"events":{},"cost":quote.cost}
	return quote

## Once per authorized event kind per cast; no proc-generated gains.
func grant(sequence: int, event: String, authored_amount: float, bonus: float, proc_depth: int = 0) -> float:
	if not active_casts.has(sequence) or proc_depth!=0: return 0.0
	var ledger: Dictionary = active_casts[sequence].events
	if ledger.has(event): return 0.0
	var gain := R.event_gain(class_id,event,authored_amount,bonus,current,maximum,proc_depth)
	if gain<=0.0: return 0.0
	ledger[event]=true
	current+=gain
	revision+=1
	return gain

func finish(sequence: int) -> void:
	active_casts.erase(sequence)

func advance(regeneration: float, decay: float, delta: float, in_combat: bool) -> void:
	if class_id.is_empty() or not is_finite(regeneration) or not is_finite(decay) or not is_finite(delta) or delta<=0.0: return
	var next := R.tick(class_id,current,maximum,regeneration,decay,delta,in_combat)
	if next!=current:
		current=next
		revision+=1
