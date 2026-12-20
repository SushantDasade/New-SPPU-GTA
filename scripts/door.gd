extends Node3D
## Auto-opening door for the Main Building interior.
## Children named "Pivot*" are the hinged leaves (metadata "open_sign" = +1 or -1
## chooses the swing direction). A child Area3D named "Trigger" detects the player.

@export var open_angle_deg: float = 100.0
@export var move_time: float = 0.5

var _pivots: Array[Node3D] = []
var _inside_count: int = 0
var _tween: Tween

func _ready() -> void:
    for child in get_children():
        if child is Node3D and String(child.name).begins_with("Pivot"):
            _pivots.append(child as Node3D)
    var trigger := get_node_or_null("Trigger") as Area3D
    if trigger == null:
        push_warning("Door '%s' has no Trigger Area3D." % name)
        return
    trigger.body_entered.connect(_on_body_entered)
    trigger.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
    if body.is_in_group("player"):
        _inside_count += 1
        _set_open(true)

func _on_body_exited(body: Node3D) -> void:
    if body.is_in_group("player"):
        _inside_count = maxi(_inside_count - 1, 0)
        if _inside_count == 0:
            _set_open(false)

func _set_open(open: bool) -> void:
    if _tween != null and _tween.is_valid():
        _tween.kill()
    _tween = create_tween()
    _tween.set_parallel(true)
    _tween.set_trans(Tween.TRANS_SINE)
    for pivot in _pivots:
        var dir: float = float(pivot.get_meta("open_sign", 1.0))
        var target: float = deg_to_rad(open_angle_deg) * dir if open else 0.0
        _tween.tween_property(pivot, "rotation:y", target, move_time)
