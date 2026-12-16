extends Node2D
var age: float = 0.0
var rays: Array[Vector2] = []
func _ready() -> void:
    for i in range(24):
        rays.append(Vector2.from_angle(randf()*TAU)*randf_range(150.0,660.0))
func advance(dt: float) -> void:
    age += dt
    if age > 0.45:
        queue_free()
    queue_redraw()
func _draw() -> void:
    var a := maxf(0.0, 1.0-age/0.45)
    for i in rays.size():
        var v := rays[i]
        var p := v*age*exp(-age*2.0)+Vector2(0,200*age*age)
        draw_line(p,p-v*0.02,Color(1.0,0.88 if i%2 else 1.0,0.6,a),maxf(0.1,3.0*a),true)
    if age < 0.22:
        var t := age/0.22
        draw_arc(Vector2.ZERO,12+t*75,0,TAU,48,Color(0.9,1,0.7,1-t),2*(1-t),true)
    if age < 0.085:
        var length := 70*(1-age/0.085)
        draw_colored_polygon(PackedVector2Array([Vector2(-28,-length),Vector2(4,-2),Vector2(28,length),Vector2(-4,2)]),Color(0.95,1,0.8,1-age/0.085))
