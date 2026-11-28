extends Node2D

const SKY = Color("b8dce3")
const SOIL = Color("916343")
const TUNNEL = Color("503522")
const INK = Color("241c17")
const GRASS = Color("72934a")
const CREAM = Color("f5e6c9")
const NODES = [Vector2(640,168), Vector2(640,280), Vector2(420,330), Vector2(260,330), Vector2(860,330), Vector2(1020,330), Vector2(640,510), Vector2(420,510), Vector2(860,510), Vector2(180,155), Vector2(1100,155)]
const EDGES = [Vector2i(0,1),Vector2i(1,2),Vector2i(2,3),Vector2i(1,4),Vector2i(4,5),Vector2i(1,6),Vector2i(6,7),Vector2i(6,8),Vector2i(0,9),Vector2i(0,10)]
var ants: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var specks: PackedVector2Array = []
var elapsed := 0.0

func _ready() -> void:
	rng.seed = 101
	for i in range(1800):
		specks.append(Vector2(rng.randf_range(0,1280),rng.randf_range(180,680)))
	for i in range(5):
		var edge: Vector2i = EDGES[i * 2]
		ants.append({"from":edge.x,"to":edge.y,"progress":rng.randf_range(0.0,0.9),"speed":rng.randf_range(32,52)})
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	for ant in ants:
		var a: Vector2 = NODES[ant.from]
		var b: Vector2 = NODES[ant.to]
		ant.progress += delta * float(ant.speed) / a.distance_to(b)
		while ant.progress >= 1.0:
			var overflow: float = (ant.progress - 1.0) * a.distance_to(b)
			var previous: int = ant.from
			ant.from = ant.to
			var choices: Array[int] = []
			for edge in EDGES:
				if edge.x == ant.from: choices.append(edge.y)
				elif edge.y == ant.from: choices.append(edge.x)
			if choices.size() > 1: choices.erase(previous)
			ant.to = choices[rng.randi_range(0,choices.size()-1)]
			a = NODES[ant.from]
			b = NODES[ant.to]
			ant.progress = overflow / a.distance_to(b)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),SOIL)
	draw_rect(Rect2(0,0,1280,168),SKY)
	draw_circle(Vector2(1130,83),34,Color("f7d88a"))
	draw_rect(Rect2(0,168,1280,12),GRASS)
	for p in specks:
		draw_rect(Rect2(p,Vector2(4,3)),Color("a77550"))
	for edge in EDGES:
		if edge.y >= 9: continue
		draw_line(NODES[edge.x],NODES[edge.y],TUNNEL,32,true)
		draw_circle(NODES[edge.x],16,TUNNEL)
		draw_circle(NODES[edge.y],16,TUNNEL)
	for index in [3,5,6,7,8]:
		var center: Vector2 = NODES[index]
		draw_set_transform(center,0,Vector2(1.5,0.75))
		draw_circle(Vector2.ZERO,67,TUNNEL)
		draw_set_transform(Vector2.ZERO)
	for i in range(7):
		draw_circle(Vector2(232+(i%4)*14,340+floori(i/4.0)*9),5,Color("91ad59"))
	for i in range(8):
		draw_circle(Vector2(985+(i%4)*18,340+floori(i/4.0)*13),5,CREAM)
	_draw_ant(NODES[6]+Vector2(0,16),0.0,2.0,0.0)
	for ant in ants:
		var a: Vector2 = NODES[ant.from]
		var b: Vector2 = NODES[ant.to]
		_draw_ant(a.lerp(b,ant.progress),(b-a).angle(),1.0,elapsed*15)
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(20,18,390,76),Color("28332b"))
	draw_string(font,Vector2(36,45),"ANT COLONY LIVE",HORIZONTAL_ALIGNMENT_LEFT,-1,23,CREAM)
	draw_string(font,Vector2(36,75),"Workers: 5   |   Queen: 1",HORIZONTAL_ALIGNMENT_LEFT,-1,19,CREAM)
	draw_rect(Rect2(0,680,1280,40),Color("35271e"))
	draw_string(font,Vector2(24,706),"v0.1A  /  Visual prototype  /  Autonomous movement",HORIZONTAL_ALIGNMENT_LEFT,-1,18,CREAM)
	for entry in [[3,"Food storage"],[5,"Nursery"],[6,"Queen chamber"]]:
		var pos: Vector2 = NODES[entry[0]]
		var label_text: String = entry[1]
		var text_width := font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		draw_string(font,pos+Vector2(-text_width/2,75),label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,17,CREAM)

func _draw_ant(pos: Vector2, angle: float, size: float, phase: float) -> void:
	draw_set_transform(pos,angle,Vector2(size,size))
	for i in range(3):
		var x := -5.0 + i*5.0
		var swing := sin(phase+i*PI)*3.0
		for side in [-1,1]:
			draw_polyline(PackedVector2Array([Vector2(x,0),Vector2(x-2,side*6),Vector2(x+swing,side*10)]),INK,2,true)
	draw_circle(Vector2(-7,0),6,INK)
	draw_circle(Vector2(0,0),4,INK)
	draw_circle(Vector2(6,0),4.5,INK)
	for side in [-1,1]:
		draw_line(Vector2(8,side*2),Vector2(13,side*6),INK,1.5,true)
	draw_set_transform(Vector2.ZERO)
