extends Node3D

var car: CharacterBody3D
var speed := 0.0

func _ready():
    var ground = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = Vector3(200, 1, 400)
    ground.mesh = mesh
    ground.position.y = -0.6
    add_child(ground)

    var road = MeshInstance3D.new()
    var road_mesh = BoxMesh.new()
    road_mesh.size = Vector3(12, 0.2, 400)
    road.mesh = road_mesh
    road.position.y = 0
    add_child(road)

    car = CharacterBody3D.new()
    car.position = Vector3(0, 1, 15)
    add_child(car)

    var car_mesh = MeshInstance3D.new()
    var car_shape = BoxMesh.new()
    car_shape.size = Vector3(2, 1, 4)
    car_mesh.mesh = car_shape

    var paint = StandardMaterial3D.new()
    paint.albedo_color = Color.RED
    car_mesh.material_override = paint
    car.add_child(car_mesh)

    var camera = Camera3D.new()
    camera.position = Vector3(0, 5, 10)
    camera.rotation_degrees.x = -20
    camera.current = true
    car.add_child(camera)

func _physics_process(delta):
    var direction = Input.get_axis("ui_up", "ui_down")
    var steering = Input.get_axis("ui_left", "ui_right")

    speed = move_toward(speed, direction * 25.0, 15.0 * delta)
    car.rotate_y(-steering * delta)
    car.velocity = -car.global_basis.z * speed
    car.velocity.y = -2
    car.move_and_slide()
