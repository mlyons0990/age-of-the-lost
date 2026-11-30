extends Node2D
const Fx := preload("res://scripts/fx.gd")
const Schools := preload("res://scripts/damage_schools.gd")
var fx: Node2D
var camera: Camera2D
var elapsed := 0.0
var wave := 0
func _ready() -> void:
	camera=Camera2D.new()
	add_child(camera)
	camera.position=Vector2(640,360)
	camera.make_current()
	fx=Fx.new()
	fx.mode=Fx.TEXT
	add_child(fx)
func _process(delta: float) -> void:
	elapsed+=delta
	if elapsed<1.5: return
	elapsed=0.0
	wave+=1
	var zoom_value: float = [0.75,1.0,1.5][wave%3]
	camera.zoom=Vector2.ONE*zoom_value
	for i in range(Schools.SCHOOLS.size()):
		var at:=Vector2(360+(i%4)*180,340+floori(i/4.0)*190)
		var color:=Schools.color_for(Schools.SCHOOLS[i])
		fx.damage_text(at,str(123+i*17),color,false)
		fx.damage_text(at,str(456+i*31),color,true)
	if wave%4==0:
		for i in range(24):
			fx.damage_text(Vector2(640,480),str(100+i),Schools.color_for("fire"),i%5==0)
