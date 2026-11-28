extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	if scene.ants.size() != 5:
		printerr("Expected five workers")
		quit(1)
		return
	var initial: float = scene.ants[0].progress
	scene._process(0.1)
	if scene.ants[0].progress == initial:
		printerr("Worker failed to move")
		quit(1)
		return
	for tick in range(1800):
		scene._process(1.0)
		for ant in scene.ants:
			if ant.progress < 0 or ant.progress >= 1 or ant.from == ant.to:
				printerr("Invalid worker route state")
				quit(1)
				return
			var edge := Vector2i(ant.from, ant.to)
			if not scene.EDGES.has(edge) and not scene.EDGES.has(Vector2i(edge.y, edge.x)):
				printerr("Worker left route graph")
				quit(1)
				return
	print("PASS: five workers, movement, 30 simulated minutes of valid routes")
	quit(0)
