extends Node2D

const Shapes = preload("res://shapes.gd")
const WAVES = [[0],[1,2],[3,4,5],[5,0],[1,3,2]]
const NAMES = ["阶梯形","缺角方形","竖条","三角形","长方形","圆形"]
const PAD = Rect2(24,530,492,350)
const MINT = Color("73f9dd")
const PINK = Color("ffa5e5")
const INK = Color("201944")
const SOFT = Color("b7b7e6")
const FONT = preload("res://night.otf")
enum State { READY, PLAY, FEEDBACK, PAUSE, WON, LOST }
var state = State.READY
var life := 5
var wave := 0
var stage := 0
var left := 5.0
var elapsed := 0.0
var enemy_x := 437.0
var stroke := PackedVector2Array()
var pointer := -1
var message := ""
var delay := 0.0
var hit := false
var sky : Texture2D

func _ready():
	var gradient=Gradient.new()
	gradient.colors=PackedColorArray([Color("151536"),Color("493574"),Color("da83af")])
	gradient.offsets=PackedFloat32Array([0,.62,1])
	sky=GradientTexture2D.new()
	sky.gradient=gradient
	sky.fill_to=Vector2(0,1)
	sky.height=440

func target() -> int:
	return WAVES[wave][stage]

func cancel_stroke():
	pointer=-1
	stroke.clear()

func start_game():
	life=5
	wave=0
	stage=0
	left=5
	enemy_x=488
	cancel_stroke()
	state=State.PLAY

func resolve(ok:bool, timeout:=false):
	cancel_stroke()
	hit=ok
	message=("击破！" if stage+1==WAVES[wave].size() else "命中！形态变化") if ok else ("超时  −1" if timeout else "画错了  −1")
	if not ok:
		life-=1
	delay=.68
	state=State.FEEDBACK

func advance():
	if life<=0:
		state=State.LOST
		return
	if hit:
		if stage+1<WAVES[wave].size():
			stage+=1
		elif wave+1<WAVES.size():
			wave+=1
			stage=0
			enemy_x=488
		else:
			state=State.WON
			return
	left=5
	state=State.PLAY

func _process(delta):
	elapsed+=delta
	if state==State.PLAY:
		left=maxf(0,left-delta)
		enemy_x=maxf(175,enemy_x-delta*33)
		if left<=0:
			resolve(false,true)
	elif state==State.FEEDBACK:
		delay-=delta
		if delay<=0:
			advance()
	queue_redraw()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state==State.PLAY:
		cancel_stroke()
		state=State.PAUSE

func press(p:Vector2, finger:int):
	if state in [State.READY,State.PAUSE,State.WON,State.LOST]:
		if Rect2(100,784,340,90).has_point(p):
			if state==State.PAUSE:
				state=State.PLAY
			else:
				start_game()
		return
	if state!=State.PLAY:
		return
	if p.x>455 and p.y<86:
		cancel_stroke()
		state=State.PAUSE
	elif PAD.has_point(p) and pointer==-1:
		pointer=finger
		stroke.append(p)

func move_pen(p:Vector2, finger:int):
	if pointer==finger and stroke[-1].distance_to(p)>3:
		stroke.append(p.clamp(PAD.position,PAD.end))

func release(p:Vector2, finger:int):
	if pointer==finger:
		move_pen(p,finger)
		if stroke.size()<2:
			cancel_stroke()
		else:
			resolve(Shapes.matches(stroke,target()))

func _input(e):
	if e.device==InputEvent.DEVICE_ID_EMULATION:
		return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1):
		var finger=e.index if e is InputEventScreenTouch else 1000
		if e.pressed:
			press(e.position,finger)
		else:
			release(e.position,finger)
	elif e is InputEventScreenDrag:
		move_pen(e.position,e.index)
	elif e is InputEventMouseMotion:
		move_pen(e.position,1000)

func panel(x,y,w,h,r,c):
	var style=StyleBoxFlat.new()
	style.bg_color=c
	style.set_corner_radius_all(r)
	draw_style_box(style,Rect2(x,y,w,h))

func label(s,x,y,size,c=Color.WHITE):
	var width=FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(FONT,Vector2(x-width*.5,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func spark(p,r,c):
	for angle in [0,PI*.5]:
		var v=Vector2.from_angle(angle)*r
		draw_line(p-v,p+v,c,2,true)

func landscape():
	draw_texture_rect(sky,Rect2(0,0,540,448),false)
	var rng=RandomNumberGenerator.new()
	rng.seed=173
	for i in 96:
		var p=Vector2(rng.randf_range(0,540),rng.randf_range(0,320))
		if p.y<80:
			continue
		var col=Color(1,.93,.84,.55+.35*sin(elapsed*2+i))
		if i%9==0:
			spark(p,4,col)
		else:
			draw_circle(p,rng.randf_range(.6,1.8),col)
	var moon=Vector2(144,157)
	for i in 5:
		draw_circle(moon,48+i*12,Color(1,.77,.48,.035))
	draw_circle(moon,42,Color("ffe8b5"),true,-1,true)
	draw_circle(moon+Vector2(-17,-6),7,Color("ffdbab"))
	draw_circle(moon+Vector2(-7,13),4,Color("ffdbab"))
	for layer in 3:
		var hills=PackedVector2Array([Vector2(0,450)])
		for i in 55:
			var y=289+39*layer+25*sin(i*.19+layer*3)+13*cos(i*.35+layer)
			hills.append(Vector2(i*10,y))
		hills.append(Vector2(540,450))
		draw_colored_polygon(hills,[Color("73558e"),Color("503f80"),Color("30295e")][layer])
	for i in 38:
		var x=rng.randf_range(0,540)
		var h=rng.randf_range(18,86)+abs(x-270)*.22
		for j in 3:
			var y=413-h+j*h*.2
			var w=h*(.13+j*.04)
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x-w,y+h*.65),Vector2(x+w,y+h*.65)]),Color("241f50"))
	panel(0,412,540,60,0,Color("161532"))
	for i in 80:
		var p=Vector2(rng.randf_range(0,540),412)
		draw_line(p,p+Vector2(rng.randf_range(-6,6),-rng.randf_range(1,11)),Color("161532"),3)
	for i in 25:
		draw_circle(Vector2(rng.randf_range(0,540),rng.randf_range(344,418)+sin(elapsed+i)*4),1.6,Color("ffc38a"))

func actor(p:Vector2,hero:bool):
	var c=MINT if hero else PINK
	draw_set_transform(Vector2(p.x,408),0,Vector2(1,.19))
	draw_circle(Vector2.ZERO,49,Color("181638"))
	draw_arc(Vector2.ZERO,49,0,TAU,64,c,3,true)
	draw_set_transform(p)
	for i in 4:
		draw_circle(Vector2.ZERO,48+i*7,Color(c,.045))
	if hero:
		panel(-36,-36,72,72,5,Color("d7d7d7"))
		panel(-36,19,72,9,1,MINT)
		draw_colored_polygon(PackedVector2Array([Vector2(-30,20),Vector2(-61,14),Vector2(-53,24),Vector2(-62,33),Vector2(-30,29)]),MINT)
	else:
		var poly=Transform2D(0,Vector2.ZERO).scaled(Vector2(96,96))*Shapes.outline(target())
		draw_colored_polygon(poly,PINK)
		poly.append(poly[0])
		draw_polyline(poly,Color("ffd0f1"),2,true)
	var gap=3 if not hero and target()==2 else 9
	var offset=8 if hero else (0 if target()==2 else (4 if target()==0 else -5))
	for side in [-1,1]:
		panel(offset+side*gap-2,-11,4 if gap==3 else 6,12,3,INK)
	draw_set_transform(Vector2.ZERO)

func _draw():
	landscape()
	panel(20,24,160,51,25,Color("11112c"))
	for i in 5:
		var p=Vector2(43+i*28,49)
		var c=Color("ff82ab") if life>i else Color("494469")
		for side in [-1,1]:
			draw_circle(p+Vector2(5*side,-3),6,c,true,-1,true)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-10,0),p+Vector2(10,0),p+Vector2(0,11)]),c)
	label("第  %02d  /  05  波" % (wave+1),281,57,21)
	draw_circle(Vector2(492,49),25,Color("151433"))
	for x in [484,495]:
		panel(x,39,5,20,2,Color.WHITE)
	var hero=Vector2(88,351)
	var enemy=Vector2(enemy_x,339+sin(elapsed*3)*5)
	if state==State.FEEDBACK:
		var t=1-delay/.68
		var a=hero if hit else enemy
		var b=enemy if hit else hero
		var c=MINT if hit else PINK
		var point=a.lerp(b,minf(1,t*2.4))
		draw_line(a,point,Color(c,.4),8,true)
		draw_circle(point,10,c)
		if t>.4:
			for i in 12:
				spark(b+Vector2.from_angle(i*TAU/12)*110*(t-.4),5,c)
			if not hit:
				hero.x+=sin(t*50)*6
	actor(hero,true)
	if not (state==State.FEEDBACK and hit and delay<.35):
		actor(enemy,false)
	var n=WAVES[wave].size()-stage
	for i in n:
		panel(enemy.x+(i-(n-1)*.5)*22-9,262,18,7,3,PINK)
	panel(0,438,540,540,32,Color("10112b"))
	panel(24,530,492,350,26,Color("393858"))
	panel(26,532,488,346,24,Color("1e2042"))
	for i in 19:
		for j in 13:
			draw_circle(Vector2(45+i*25,555+j*25),1.6,Color("393b61"))
	var active=state==State.PLAY
	var ready=state==State.READY
	var tint=MINT if left>1.5 else PINK
	label("画出 · "+NAMES[target()],117,484,24)
	label("%.1f 秒" % left,467,484,22,tint)
	panel(30,503,480,7,3,Color("343655"))
	panel(30,503,480*left/5,7,3,tint)
	if active or ready:
		var center=Vector2(270,703 if active else 688)
		var size_factor=234 if active else 153
		var shape=Shapes.outline(target())
		for i in shape.size():
			draw_dashed_line(center+shape[i-1]*size_factor,center+shape[i]*size_factor,Color("858ab6"),3,9,true,true)
		draw_circle(center+shape[0]*size_factor,6,MINT)
	if stroke.size()>1:
		draw_polyline(stroke,Color(MINT,.2),16,true)
		draw_polyline(stroke,MINT,6,true)
		draw_circle(stroke[-1],7,Color.WHITE)
	if state==State.FEEDBACK:
		label(message,270,718,36,MINT if hit else PINK)
	elif not active:
		label({State.READY:"星夜画阵",State.PAUSE:"已暂停",State.WON:"守护成功！",State.LOST:"星光熄灭了"}[state],270,596 if ready else 685,34)
		panel(111,792,318,67,33,MINT)
		label("开始守护" if ready else ("继续游戏" if state==State.PAUSE else "再来一局"),270,834,25,INK)
	label("沿虚线一笔画完，松手攻击" if active else "每次限时 5 秒  ·  画错或超时扣一颗心",270,926,18,SOFT)
