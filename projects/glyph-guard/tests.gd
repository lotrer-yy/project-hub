extends SceneTree

func _initialize():
	var game=load("res://game.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game._process(5.01)
	assert(game.life==4)
	game._process(.7)
	game.press(Vector2(200,600),0)
	game.release(Vector2(320,601),0)
	assert(game.life==3)
	game._process(.7)
	for i in 11:
		var id=game.target()
		var shape=game.Shapes.outline(id)
		if i%2:
			shape.reverse()
		var first=Vector2(270,703)+shape[0]*234
		game.press(first,0)
		for pt in shape:
			game.move_pen(Vector2(270,703)+pt*234,0)
		game.release(first,0)
		assert(game.hit)
		game._process(.7)
	assert(game.state==game.State.WON)
	game.start_game()
	for i in 5:
		game._process(5.01)
		game._process(.7)
	assert(game.state==game.State.LOST)
	print("PASS: 11 hits, timeout, wrong shape, win, restart, loss")
	quit()
