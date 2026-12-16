extends RefCounted

# Coordinates use the longest dimension as one unit.
static func outline(id:int) -> PackedVector2Array:
	match id:
		0: return PackedVector2Array([Vector2(-.13,-.5),Vector2(.26,-.5),Vector2(.26,.2),Vector2(.03,.2),Vector2(.03,.5),Vector2(-.26,.5),Vector2(-.26,.04),Vector2(-.13,.04)])
		1: return PackedVector2Array([Vector2(-.5,-.48),Vector2(.2,-.48),Vector2(.2,-.28),Vector2(.5,-.28),Vector2(.5,.48),Vector2(-.5,.48)])
		2: return PackedVector2Array([Vector2(-.08,-.5),Vector2(.08,-.5),Vector2(.08,.5),Vector2(-.08,.5)])
		3: return PackedVector2Array([Vector2(0,-.45),Vector2(.5,.45),Vector2(-.5,.45)])
		4: return PackedVector2Array([Vector2(-.5,-.32),Vector2(.5,-.32),Vector2(.5,.32),Vector2(-.5,.32)])
	var circle := PackedVector2Array()
	for i in 48:
		circle.append(Vector2.from_angle(i*TAU/48)*.5)
	return circle

static func sample_loop(p:PackedVector2Array) -> PackedVector2Array:
	p=p.duplicate()
	p.append(p[0])
	var curve := Curve2D.new()
	for pt in p:
		curve.add_point(pt)
	var result := PackedVector2Array()
	for i in 64:
		result.append(curve.sample_baked(curve.get_baked_length()*i/64.0))
	return result

# Compare equidistant points for either winding and any starting corner.
static func matches(points:PackedVector2Array, id:int) -> bool:
	if points.size()<2:
		return false
	var box := Rect2(points[0],Vector2.ZERO)
	var length := 0.0
	for i in points.size():
		box=box.expand(points[i])
		if i>0:
			length+=points[i].distance_to(points[i-1])
	var span := maxf(box.size.x,box.size.y)
	if span<56 or length>span*5.3:
		return false
	if id==2 and box.size.x<span*.17 and length<span*1.5:
		return absf(points[-1].y-points[0].y)>.8*span
	if points[0].distance_to(points[-1])>.32*span or length<span*1.8:
		return false
	var input := sample_loop(points)
	for i in input.size():
		input[i]=(input[i]-box.get_center())/span
	var best := INF
	var winner := -1
	for shape in 6:
		var target := sample_loop(Transform2D(0,Vector2.ZERO).scaled(Vector2(240,240))*outline(shape))
		for shift in 64:
			for direction in [-1,1]:
				var error := 0.0
				for i in 64:
					error+=input[i].distance_squared_to(target[(shift+i*direction+64)%64]/240.0)
					if error>=best:
						break
				if error<best:
					best=error
					winner=shape
	return winner==id and best<1.15
