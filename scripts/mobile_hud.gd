extends Control

var player: CharacterBody3D
var joystick_touch := -1
var look_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var joystick_radius := 78.0
var look_last := Vector2.ZERO

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    queue_redraw()

func has_touch_input() -> bool:
    return joystick_touch != -1

func _input(event: InputEvent) -> void:
    if not is_instance_valid(player):
        return

    var screen := get_viewport_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < screen.x * 0.42 and event.position.y > screen.y * 0.48 and joystick_touch == -1:
                joystick_touch = event.index
                joystick_origin = event.position
                joystick_vector = Vector2.ZERO
                queue_redraw()
            # Keep the look zone above the action buttons so pressing HUD buttons
            # does not also drag the camera.
            elif event.position.x > screen.x * 0.52 and event.position.y < screen.y * 0.48 and look_touch == -1:
                look_touch = event.index
                look_last = event.position
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                joystick_vector = Vector2.ZERO
                player.call("add_move_input", Vector2.ZERO)
                queue_redraw()
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            var offset: Vector2 = event.position - joystick_origin
            joystick_vector = offset.limit_length(joystick_radius) / joystick_radius
            player.call("add_move_input", joystick_vector)
            queue_redraw()
        elif event.index == look_touch:
            player.call("add_look_input", event.position - look_last)
            look_last = event.position

func _draw() -> void:
    var center := Vector2(145.0, get_viewport_rect().size.y - 145.0)
    if joystick_touch != -1:
        center = joystick_origin
    draw_circle(center, joystick_radius, Color(0.05, 0.07, 0.09, 0.28))
    draw_arc(center, joystick_radius, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.55), 3.0)
    draw_circle(center + joystick_vector * joystick_radius * 0.62, 30.0, Color(0.85, 0.9, 1.0, 0.45))
