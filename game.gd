extends Node3D

var car: CharacterBody3D
var speed_label: Label
var touch := {"left": false, "right": false, "gas": false, "brake": false}

func _ready() -> void:
    _build_world()
    _build_car()
    _build_ui()

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.75, 0.78, 0.82)
    e.ambient_light_energy = 0.8
    env.environment = e
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.25
    add_child(sun)

    _box("Desert", Vector3(0, -0.65, 0), Vector3(260, 1, 420), Color(0.72, 0.57, 0.36))
    _box("Road", Vector3(0, -0.08, 0), Vector3(12, 0.15, 420), Color(0.12, 0.13, 0.14))
    for z in range(-200, 210, 14):
        _box("RoadMark", Vector3(0, 0.015, z), Vector3(0.22, 0.03, 7), Color(0.95, 0.9, 0.72))
    for side in [-1, 1]:
        _box("RoadShoulder", Vector3(side * 7, -0.02, 0), Vector3(1.8, 0.2, 420), Color(0.55, 0.45, 0.34))
        for i in range(18):
            var zpos := -190 + i * 22
            var h := 5.0 + float((i * 7 + int(side * 3)) % 8)
            _box("DistantHill", Vector3(side * (24 + (i % 4) * 8), h * 0.5 - 0.4, zpos), Vector3(18, h, 24), Color(0.58, 0.43, 0.31))
    # Simple roadside buildings to suggest a small Iranian town.
    for i in range(7):
        var zpos := -75 + i * 25
        _box("Building", Vector3(-17, 2.2, zpos), Vector3(8, 4.4, 10), Color(0.77, 0.68, 0.53))
        _box("Building", Vector3(18, 1.8, zpos + 10), Vector3(7, 3.6, 9), Color(0.68, 0.59, 0.47))

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    collision.shape = box
    body.add_child(collision)
    add_child(body)

func _build_car() -> void:
    car = CharacterBody3D.new()
    car.name = "PlayerCar"
    car.position = Vector3(0, 0.9, 20)
    add_child(car)

    var body_mesh := MeshInstance3D.new()
    var body_shape := BoxMesh.new()
    body_shape.size = Vector3(2.1, 0.65, 4.2)
    body_mesh.mesh = body_shape
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color(0.72, 0.08, 0.06)
    body_mesh.material_override = paint
    body_mesh.position.y = 0.1
    car.add_child(body_mesh)

    var cabin := MeshInstance3D.new()
    var cabin_shape := BoxMesh.new()
    cabin_shape.size = Vector3(1.65, 0.7, 1.9)
    cabin.mesh = cabin_shape
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.12, 0.2, 0.26)
    cabin.material_override = glass
    cabin.position = Vector3(0, 0.72, -0.15)
    car.add_child(cabin)

    var collision := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(2.1, 1.5, 4.2)
    collision.shape = box
    collision.position.y = 0.1
    car.add_child(collision)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 5.2, 10)
    camera.rotation_degrees = Vector3(-19, 0, 0)
    camera.current = true
    car.add_child(camera)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := HBoxContainer.new()
    panel.anchor_left = 0.02
    panel.anchor_top = 0.78
    panel.anchor_right = 0.98
    panel.anchor_bottom = 0.98
    panel.add_theme_constant_override("separation", 14)
    layer.add_child(panel)

    _add_control(panel, "◀", "left")
    _add_control(panel, "▶", "right")
    _add_control(panel, "ترمز", "brake")
    _add_control(panel, "گاز", "gas")

    speed_label = Label.new()
    speed_label.position = Vector2(24, 24)
    speed_label.add_theme_font_size_override("font_size", 28)
    layer.add_child(speed_label)

func _add_control(parent: Control, caption: String, key: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(100, 78)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size", 24)
    button.button_down.connect(func(): touch[key] = true)
    button.button_up.connect(func(): touch[key] = false)
    parent.add_child(button)

func _physics_process(delta: float) -> void:
    if car == null:
        return
    var accelerating := touch.gas or Input.is_action_pressed("ui_up")
    var braking := touch.brake or Input.is_action_pressed("ui_down")
    var left := touch.left or Input.is_action_pressed("ui_left")
    var right := touch.right or Input.is_action_pressed("ui_right")

    var forward := -car.global_basis.z
    var current_speed := car.get_meta("speed", 0.0) as float
    if accelerating:
        current_speed = move_toward(current_speed, 32.0, 18.0 * delta)
    elif braking:
        current_speed = move_toward(current_speed, -8.0, 28.0 * delta)
    else:
        current_speed = move_toward(current_speed, 0.0, 7.0 * delta)

    var steer := float(right) - float(left)
    if abs(current_speed) > 0.5:
        car.rotate_y(-steer * 1.25 * delta * sign(current_speed))
    car.velocity = forward * current_speed
    car.velocity.y = -2.0
    car.move_and_slide()
    car.set_meta("speed", current_speed)
    speed_label.text = "سرعت: %d km/h" % int(abs(current_speed) * 3.6)
