extends SceneTree
const S := preload("res://scripts/resource_state.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	var s := S.new()
	s.configure("warrior",100.0,50.0)
	var rev := s.revision
	var def := {"mode":"flat","flat":20.0}
	if not s.spend(1,rev,def,0.0,false).is_empty() or s.current!=50.0: failures.append("invalid activation")
	if s.spend(1,rev,def,0.0,true).is_empty() or s.current!=30.0: failures.append("valid spend")
	if not s.spend(2,rev,def,0.0,true).is_empty(): failures.append("stale quote")
	if s.grant(1,"attack",10.0,0.0)!=10.0 or s.grant(1,"attack",10.0,0.0)!=0.0: failures.append("duplicate gain")
	s.finish(1)
	if not s.spend(1,s.revision,def,0.0,true).is_empty(): failures.append("replay")
	s.resize(25.0)
	if s.current!=25.0: failures.append("resize clamp")
	print("Resource state checks: ",failures)
	quit(0 if failures.is_empty() else 1)
