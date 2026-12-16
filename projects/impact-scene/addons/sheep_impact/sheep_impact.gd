extends Node2D
## Add one instance to the gameplay scene. Call hit on a visual-only child.
## Health/damage and physical knockback remain owned by the host game.
signal knockback_requested(visual: Node2D, direction: Vector2, strength: float)
const Burst = preload("res://addons/sheep_impact/impact_burst.gd")
const HEAVY = preload("res://addons/sheep_impact/audio/heavy_hit.wav")
@export_range(0.4,1.6,0.1) var strength: float = 1.6
@export var sound_enabled: bool = true
@export_range(0.0,1.0) var volume: float = 0.55
@export var deformation_enabled: bool = true
@export var hit_stop_enabled: bool = true
@export var shake_enabled: bool = true
@export var sparks_enabled: bool = true
## Disable if your game already owns global time scale (slow motion, replay, multiplayer).
@export var global_hit_stop: bool = true
@export var camera: Camera2D
@export var audio_bus: StringName = &"Master"
var _targets: Dictionary = {}
var _bursts: Array[Node2D] = []
var _voices: Array[AudioStreamPlayer] = []
var _voice: int = 0
var _last_us: int = 0
var _clock: float = 0.0
var _stop_left: float = 0.0
var _saved_scale: float = 1.0
var _owns_time: bool = false
var _trauma: float = 0.0
var _camera_delta := Vector2.ZERO
func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _last_us = Time.get_ticks_usec()
    for i in range(8):
        var player := AudioStreamPlayer.new()
        player.stream = HEAVY
        player.bus = audio_bus if AudioServer.get_bus_index(audio_bus)>=0 else &"Master"
        add_child(player)
        _voices.append(player)
func hit(visual: Node2D, world_point: Vector2, direction: Vector2 = Vector2.RIGHT) -> void:
    if not is_instance_valid(visual) or get_tree().paused:
        return
    var dir := direction.normalized() if direction.length_squared()>0 else Vector2.RIGHT
    if sound_enabled and not _voices.is_empty():
        var player := _voices[_voice]
        _voice = (_voice+1)%_voices.size()
        player.volume_db = linear_to_db(maxf(0.0001,volume*0.65*sqrt(strength)))
        player.play()
    var id := visual.get_instance_id()
    if not _targets.has(id):
        _targets[id] = {"ref":weakref(visual),"pos":visual.position,"scale":visual.scale,"rot":visual.rotation,"age":0.0,"dir":dir}
    var state: Dictionary = _targets[id]
    state.age = 0.0
    state.dir = dir
    if hit_stop_enabled and _stop_left <= 0.0:
        _stop_left = 0.045*strength
        if global_hit_stop:
            _saved_scale = Engine.time_scale
            Engine.time_scale = _saved_scale*0.05
            _owns_time = true
    if shake_enabled:
        _trauma = minf(0.85,_trauma+0.55*strength)
    if sparks_enabled:
        var burst := Node2D.new()
        burst.set_script(Burst)
        add_child(burst)
        burst.set_as_top_level(true)
        burst.scale = Vector2(1.8, 1.8)
        burst.global_position = world_point
        _bursts.append(burst)
    knockback_requested.emit(visual,dir,290.0*strength)
func _restore_time() -> void:
    if _owns_time:
        # Do not overwrite a time-scale change made by the host during this stop.
        if is_equal_approx(Engine.time_scale,_saved_scale*0.05):
            Engine.time_scale = _saved_scale
        _owns_time = false
func _clear_camera() -> void:
    if is_instance_valid(camera):
        camera.offset -= _camera_delta
    _camera_delta = Vector2.ZERO
func _process(_delta: float) -> void:
    var now := Time.get_ticks_usec()
    var real_dt := minf(float(now-_last_us)/1000000.0,0.05)
    _last_us = now
    _clear_camera()
    if get_tree().paused:
        _restore_time()
        _stop_left = 0.0
        return
    _clock += real_dt
    var stopped := _stop_left>0.0
    _stop_left = maxf(0.0,_stop_left-real_dt)
    if _stop_left<=0.0:
        _restore_time()
    var dt := 0.0 if stopped else real_dt
    _trauma = maxf(0.0,_trauma-real_dt*3.8)
    if shake_enabled and is_instance_valid(camera):
        _camera_delta = Vector2(sin(_clock*123),sin(_clock*97)*0.65)*_trauma*_trauma*9
        camera.offset += _camera_delta
    for id in _targets.keys():
        var state: Dictionary = _targets[id]
        var target = state.ref.get_ref()
        if not is_instance_valid(target):
            _targets.erase(id)
            continue
        state.age += dt
        var age: float = state.age
        if deformation_enabled:
            var squash := exp(-age*17)*cos(age*27)*0.27*strength
            target.scale = state.scale*Vector2(1-squash,1+squash)
            target.rotation = state.rot+exp(-age*15)*0.13*strength*signf(state.dir.x)
            var displacement: Vector2 = state.dir*(290.0*strength*age*exp(-age*8))
            var parent := target.get_parent() as Node2D
            if parent:
                displacement = parent.global_transform.basis_xform_inv(displacement)
            target.position = state.pos+displacement
        if age>=0.9 or not deformation_enabled:
            target.position = state.pos
            target.scale = state.scale
            target.rotation = state.rot
            _targets.erase(id)
    for i in range(_bursts.size()-1,-1,-1):
        if not is_instance_valid(_bursts[i]):
            _bursts.remove_at(i)
        else:
            _bursts[i].advance(dt)
func _exit_tree() -> void:
    for player in _voices:
        if is_instance_valid(player):
            player.stop()
            player.stream = null
    _restore_time()
    _clear_camera()
    for state in _targets.values():
        var target = state.ref.get_ref()
        if is_instance_valid(target):
            target.position = state.pos
            target.scale = state.scale
            target.rotation = state.rot
