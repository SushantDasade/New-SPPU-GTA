extends CharacterBody3D

const WALK_SPEED := 7.0
const SPRINT_SPEED := 12.0
const FLIGHT_SPEED := 9.0
const FLIGHT_BOOST_SPEED := 16.0
const JUMP_VELOCITY := 5.0
const GRAVITY := 18.0
const MOUSE_SENSITIVITY := 0.003
const TOUCH_SENSITIVITY := 0.006

var move_input := Vector2.ZERO
var sprinting := false
var jump_requested := false
var flight_mode := false
var flight_up := false
var flight_down := false
var flight_boost := false
var camera_yaw := 0.0
var camera_pitch := deg_to_rad(-12.0)
var camera_distance := 7.0
var hud: CanvasLayer
var joystick_control: Control
var camera: Camera3D
var flight_toggle_button: Button

func _ready() -> void:
    name = "Player"
    _build_body()
    _build_camera()
    _build_hud()
    add_to_group("player")
    _setup_input_actions()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _setup_input_actions() -> void:
    var mappings := {
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT],
        "move_forward": [KEY_W, KEY_UP],
        "move_back": [KEY_S, KEY_DOWN],
        "jump": [KEY_SPACE]
    }
    for action in mappings:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for keycode in mappings[action]:
            var key_event := InputEventKey.new()
            key_event.physical_keycode = keycode
            InputMap.action_add_event(action, key_event)

func _physics_process(delta: float) -> void:
    var input_2d := move_input
    if not is_instance_valid(joystick_control) or not joystick_control.has_method("has_touch_input") or not joystick_control.has_touch_input():
        input_2d = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

    var direction := Vector3(input_2d.x, 0.0, input_2d.y).rotated(Vector3.UP, camera_yaw).normalized()
    var boosting := sprinting or (flight_boost and flight_mode) or Input.is_key_pressed(KEY_SHIFT)
    var speed := FLIGHT_BOOST_SPEED if flight_mode and boosting else FLIGHT_SPEED if flight_mode else SPRINT_SPEED if boosting else WALK_SPEED

    if direction.length_squared() > 0.0001:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        var target_yaw := atan2(-direction.x, -direction.z)
        $Visual.rotation.y = lerp_angle($Visual.rotation.y, target_yaw, delta * 8.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed * 3.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, speed * 3.0 * delta)

    if flight_mode:
        var vertical := float(flight_up or Input.is_key_pressed(KEY_E)) - float(flight_down or Input.is_key_pressed(KEY_Q))
        velocity.y = vertical * (FLIGHT_BOOST_SPEED if boosting else FLIGHT_SPEED)
        if jump_requested:
            _set_flight_mode(false)
            velocity.y = -2.0
    else:
        if not is_on_floor():
            velocity.y -= GRAVITY * delta
        elif jump_requested:
            velocity.y = JUMP_VELOCITY
        elif Input.is_action_just_pressed("jump"):
            velocity.y = JUMP_VELOCITY

    jump_requested = false
    move_and_slide()

    var target := global_position + Vector3(0.0, 1.35, 0.0)
    var distance := camera_distance + (2.0 if flight_mode else 0.0)
    var camera_offset := Vector3(0.0, 0.0, distance)
    camera_offset = camera_offset.rotated(Vector3.RIGHT, camera_pitch)
    camera_offset = camera_offset.rotated(Vector3.UP, camera_yaw)
    var desired := target + camera_offset
    camera.global_position = camera.global_position.lerp(desired, minf(1.0, delta * 5.0))
    camera.look_at(target, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_yaw -= event.relative.x * MOUSE_SENSITIVITY
        camera_pitch = clampf(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-55.0), deg_to_rad(15.0))
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_body() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

    var visual := Node3D.new()
    visual.name = "Visual"
    add_child(visual)
    var torso := _capsule_mesh(0.32, 0.72, Color(0.12, 0.30, 0.72))
    torso.position.y = 1.05
    visual.add_child(torso)
    var head := _sphere_mesh(0.22, Color(0.78, 0.57, 0.40))
    head.position.y = 1.72
    visual.add_child(head)
    var left_leg := _capsule_mesh(0.12, 0.55, Color(0.12, 0.13, 0.17))
    left_leg.position = Vector3(-0.15, 0.38, 0.0)
    visual.add_child(left_leg)
    var right_leg := _capsule_mesh(0.12, 0.55, Color(0.12, 0.13, 0.17))
    right_leg.position = Vector3(0.15, 0.38, 0.0)
    visual.add_child(right_leg)
    var left_arm := _capsule_mesh(0.10, 0.52, Color(0.78, 0.57, 0.40))
    left_arm.position = Vector3(-0.38, 1.08, 0.0)
    left_arm.rotation.z = deg_to_rad(-12.0)
    visual.add_child(left_arm)
    var right_arm := _capsule_mesh(0.10, 0.52, Color(0.78, 0.57, 0.40))
    right_arm.position = Vector3(0.38, 1.08, 0.0)
    right_arm.rotation.z = deg_to_rad(12.0)
    visual.add_child(right_arm)

func _capsule_mesh(radius: float, height: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 6
    mesh.rings = 3
    node.mesh = mesh
    node.material_override = _mat(color)
    return node

func _sphere_mesh(radius: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 8
    mesh.rings = 4
    node.mesh = mesh
    node.material_override = _mat(color)
    return node

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    return material

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.name = "ThirdPersonCamera"
    camera.current = true
    camera.fov = 70.0
    camera.position = Vector3(0.0, 2.0, camera_distance)
    add_child(camera)

func _build_hud() -> void:
    var hud_script: Script = load("res://scripts/mobile_hud.gd")
    if hud_script == null:
        push_error("Mobile HUD script could not be loaded.")
        return

    hud = CanvasLayer.new()
    hud.name = "MobileHUD"
    add_child(hud)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.add_child(root)

    var joystick_node := hud_script.new() as Control
    if joystick_node == null:
        push_error("Mobile HUD script must extend Control.")
        hud.queue_free()
        hud = null
        return
    joystick_control = joystick_node
    joystick_control.name = "VirtualJoystick"
    joystick_control.set("player", self)
    root.add_child(joystick_control)

    _add_hold_button(root, "SPRINT", Vector2(-150.0, -190.0), func(value: bool): sprinting = value)
    _add_press_button(root, "JUMP", Vector2(-130.0, -95.0), func(): jump_requested = true)
    flight_toggle_button = _add_toggle_button(root, "FLY: OFF", Vector2(-150.0, -265.0))
    _add_hold_button(root, "UP", Vector2(-265.0, -205.0), func(value: bool): flight_up = value)
    _add_hold_button(root, "DOWN", Vector2(-265.0, -140.0), func(value: bool): flight_down = value)
    _add_hold_button(root, "BOOST", Vector2(-150.0, -335.0), func(value: bool): flight_boost = value)

    var hint := Label.new()
    hint.text = "Left: move   |   Right: look   |   E/Q: altitude"
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.anchor_top = 1.0
    hint.anchor_bottom = 1.0
    hint.offset_left = -180.0
    hint.offset_top = -30.0
    hint.offset_right = 180.0
    hint.offset_bottom = -8.0
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_color_override("font_color", Color.WHITE)
    hint.add_theme_color_override("font_shadow_color", Color.BLACK)
    root.add_child(hint)

func _style_button(button: Button, text_value: String, offset: Vector2) -> void:
    button.text = text_value
    button.custom_minimum_size = Vector2(108.0, 48.0)
    button.anchor_left = 1.0
    button.anchor_top = 1.0
    button.anchor_right = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_top = offset.y
    button.offset_right = offset.x + 108.0
    button.offset_bottom = offset.y + 48.0
    button.add_theme_color_override("font_color", Color.WHITE)

func _add_hold_button(root: Control, label: String, offset: Vector2, callback: Callable) -> void:
    var button := Button.new()
    _style_button(button, label, offset)
    button.button_down.connect(func(): callback.call(true))
    button.button_up.connect(func(): callback.call(false))
    root.add_child(button)

func _add_press_button(root: Control, label: String, offset: Vector2, callback: Callable) -> void:
    var button := Button.new()
    _style_button(button, label, offset)
    button.pressed.connect(callback)
    root.add_child(button)

func _add_toggle_button(root: Control, label: String, offset: Vector2) -> Button:
    var button := Button.new()
    _style_button(button, label, offset)
    button.toggle_mode = true
    button.toggled.connect(_set_flight_mode)
    root.add_child(button)
    return button

func _set_flight_mode(enabled: bool) -> void:
    flight_mode = enabled
    if is_instance_valid(flight_toggle_button):
        flight_toggle_button.set_pressed_no_signal(enabled)
        flight_toggle_button.text = "FLY: ON" if enabled else "FLY: OFF"
    if enabled:
        velocity.y = 0.0
    else:
        flight_up = false
        flight_down = false
        flight_boost = false

func add_move_input(value: Vector2) -> void:
    move_input = value

func add_look_input(delta: Vector2) -> void:
    camera_yaw -= delta.x * TOUCH_SENSITIVITY
    camera_pitch = clampf(camera_pitch - delta.y * TOUCH_SENSITIVITY, deg_to_rad(-55.0), deg_to_rad(15.0))
