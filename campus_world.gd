extends Node3D

# GTA SPPU 2.0 - Version 1.0 campus ground prototype.
# Source: user-provided "Pune University Plan" image.
# Calibration: the printed 0-400 m scale bar measures approximately
# 255 source-image pixels, giving ~1.5686 m per source pixel.
# This is a hand-traced schematic draft, NOT survey-grade GIS geometry.
# Keep every feature in this one shared coordinate system.

const METRES_PER_PIXEL: float = 400.0 / 255.0
const SOURCE_ORIGIN := Vector2(45.0, 39.0)
const GRASS_Y: float = 0.0
const ROAD_Y: float = 0.035
const PLOT_Y: float = 0.02
const ROAD_WIDTH: float = 8.0
const BORDER_WIDTH: float = 3.0
const MAIN_BUILDING_SCENE: PackedScene = preload("res://scenes/buildings/main_building.tscn")

var campus_boundary := PackedVector2Array([
    Vector2(105, 39), Vector2(300, 43), Vector2(490, 47),
    Vector2(670, 53), Vector2(842, 61), Vector2(880, 230),
    Vector2(950, 450), Vector2(1040, 690), Vector2(1115, 850),
    Vector2(1110, 990), Vector2(1060, 1070), Vector2(965, 1120),
    Vector2(850, 1185), Vector2(780, 1150), Vector2(690, 1085),
    Vector2(620, 1000), Vector2(555, 900), Vector2(485, 800),
    Vector2(405, 690), Vector2(330, 585), Vector2(250, 475),
    Vector2(175, 365), Vector2(105, 260), Vector2(48, 175),
    Vector2(45, 120), Vector2(70, 75)
])

# Roads follow the visible dark road centre-lines on the plan.
# Intersections are deliberately shared in this common image coordinate space.
var road_paths: Array[PackedVector2Array] = [
    PackedVector2Array([Vector2(52, 165), Vector2(115, 170), Vector2(205, 165), Vector2(300, 155), Vector2(385, 200), Vector2(470, 235), Vector2(555, 265), Vector2(650, 280), Vector2(750, 300), Vector2(840, 385), Vector2(900, 430)]),
    PackedVector2Array([Vector2(670, 55), Vector2(675, 160), Vector2(675, 255), Vector2(675, 350), Vector2(650, 430), Vector2(610, 475), Vector2(550, 500), Vector2(490, 520), Vector2(455, 565), Vector2(440, 625), Vector2(475, 690), Vector2(540, 770), Vector2(600, 860), Vector2(650, 970), Vector2(700, 1060)]),
    PackedVector2Array([Vector2(310, 315), Vector2(385, 255), Vector2(465, 245), Vector2(555, 265)]),
    PackedVector2Array([Vector2(485, 800), Vector2(545, 755), Vector2(620, 710), Vector2(690, 675), Vector2(765, 650), Vector2(850, 650), Vector2(900, 680)]),
    PackedVector2Array([Vector2(650, 430), Vector2(710, 450), Vector2(770, 485), Vector2(805, 550), Vector2(790, 640)]),
    PackedVector2Array([Vector2(600, 860), Vector2(680, 840), Vector2(760, 825), Vector2(835, 790), Vector2(875, 710)]),
    PackedVector2Array([Vector2(440, 625), Vector2(380, 600), Vector2(320, 555), Vector2(275, 500), Vector2(245, 465)]),
    PackedVector2Array([Vector2(550, 500), Vector2(520, 445), Vector2(530, 380), Vector2(580, 320), Vector2(650, 280)]),
    PackedVector2Array([Vector2(455, 565), Vector2(400, 545), Vector2(365, 500), Vector2(350, 440)]),
    PackedVector2Array([Vector2(700, 1060), Vector2(805, 1080), Vector2(900, 1035), Vector2(990, 970), Vector2(1070, 885)]),
    PackedVector2Array([Vector2(760, 300), Vector2(785, 370), Vector2(790, 450), Vector2(765, 520), Vector2(765, 650)]),
    PackedVector2Array([Vector2(620, 710), Vector2(650, 770), Vector2(690, 825), Vector2(760, 825)])
]

# Pale/white footprints from the plan are represented as empty, flat plots.
# They are placeholders only: no building meshes are created in this version.
var empty_plots: Array[PackedVector2Array] = [
    # North and north-east clusters.
    PackedVector2Array([Vector2(490,58),Vector2(555,62),Vector2(550,105),Vector2(490,102)]),
    PackedVector2Array([Vector2(565,60),Vector2(650,65),Vector2(645,190),Vector2(565,190)]),
    PackedVector2Array([Vector2(490,115),Vector2(535,118),Vector2(530,205),Vector2(485,200)]),
    PackedVector2Array([Vector2(735,120),Vector2(810,145),Vector2(785,245),Vector2(700,225)]),
    PackedVector2Array([Vector2(675,285),Vector2(700,290),Vector2(695,315),Vector2(670,310)]),
    PackedVector2Array([Vector2(720,300),Vector2(745,310),Vector2(738,335),Vector2(713,325)]),
    PackedVector2Array([Vector2(765,325),Vector2(790,338),Vector2(780,360),Vector2(755,348)]),
    PackedVector2Array([Vector2(805,165),Vector2(822,175),Vector2(805,210),Vector2(790,200)]),
    # Central academic and administrative clusters.
    PackedVector2Array([Vector2(485,500),Vector2(550,505),Vector2(540,565),Vector2(470,555)]),
    PackedVector2Array([Vector2(455,585),Vector2(485,590),Vector2(480,620),Vector2(450,615)]),
    PackedVector2Array([Vector2(500,590),Vector2(530,595),Vector2(525,625),Vector2(495,620)]),
    PackedVector2Array([Vector2(545,610),Vector2(575,615),Vector2(570,645),Vector2(540,640)]),
    PackedVector2Array([Vector2(595,600),Vector2(625,605),Vector2(620,635),Vector2(590,630)]),
    PackedVector2Array([Vector2(650,465),Vector2(680,475),Vector2(675,505),Vector2(645,495)]),
    PackedVector2Array([Vector2(700,475),Vector2(730,485),Vector2(725,515),Vector2(695,505)]),
    PackedVector2Array([Vector2(735,520),Vector2(765,530),Vector2(755,560),Vector2(725,550)]),
    # ReservedPlot_10 (central Main Building footprint) is occupied by the Main Building scene.
    # Southern services and residential footprints.
    PackedVector2Array([Vector2(810,680),Vector2(840,690),Vector2(835,720),Vector2(805,710)]),
    PackedVector2Array([Vector2(850,705),Vector2(880,715),Vector2(875,745),Vector2(845,735)]),
    PackedVector2Array([Vector2(820,755),Vector2(850,765),Vector2(845,795),Vector2(815,785)]),
    PackedVector2Array([Vector2(865,770),Vector2(895,780),Vector2(890,810),Vector2(860,800)]),
    PackedVector2Array([Vector2(805,820),Vector2(835,830),Vector2(830,860),Vector2(800,850)]),
    PackedVector2Array([Vector2(850,845),Vector2(880,855),Vector2(875,885),Vector2(845,875)]),
    PackedVector2Array([Vector2(955,790),Vector2(1060,785),Vector2(1095,890),Vector2(1000,920)]),
    PackedVector2Array([Vector2(900,1050),Vector2(970,1060),Vector2(955,1110),Vector2(885,1090)]),
    PackedVector2Array([Vector2(730,1000),Vector2(755,1005),Vector2(750,1035),Vector2(725,1030)]),
    PackedVector2Array([Vector2(765,1050),Vector2(790,1055),Vector2(785,1085),Vector2(760,1080)]),
    PackedVector2Array([Vector2(825,1100),Vector2(850,1105),Vector2(845,1135),Vector2(820,1130)])
]

func _ready() -> void:
    _run_map_audit()
    _build_environment()
    _build_campus_ground()
    _build_empty_plots()
    _build_main_building()
    _build_roads()
    _build_boundary_line()
    _build_player()

func _run_map_audit() -> void:
    # Print measured dimensions from the actual traced boundary. These values
    # deliberately do not rescale the map to force agreement with published acreage.
    var min_x := INF
    var max_x := -INF
    var min_y := INF
    var max_y := -INF
    var twice_area := 0.0
    for i in range(campus_boundary.size()):
        var a: Vector2 = campus_boundary[i]
        var b: Vector2 = campus_boundary[(i + 1) % campus_boundary.size()]
        min_x = minf(min_x, a.x)
        max_x = maxf(max_x, a.x)
        min_y = minf(min_y, a.y)
        max_y = maxf(max_y, a.y)
        twice_area += a.x * b.y - b.x * a.y
    var area_m2 := absf(twice_area) * 0.5 * METRES_PER_PIXEL * METRES_PER_PIXEL
    var acres := area_m2 / 4046.8564224
    print("SPPU MAP AUDIT | scale: ", snappedf(METRES_PER_PIXEL, 0.001), " m/source-px")
    print("SPPU MAP AUDIT | traced bounds: ", snappedf((max_x - min_x) * METRES_PER_PIXEL, 1.0), " m x ", snappedf((max_y - min_y) * METRES_PER_PIXEL, 1.0), " m")
    print("SPPU MAP AUDIT | traced polygon area: ", snappedf(acres, 0.1), " acres")
    print("SPPU MAP AUDIT | official published campus area: about 411 acres; do not auto-scale to this figure.")
    if absf(acres - 411.0) / 411.0 > 0.02:
        push_warning("SPPU map outline differs from the published 411-acre campus area by more than 2%. Recheck boundary tracing and scan calibration before adding buildings.")

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.78, 0.82, 0.72)
    environment.ambient_light_energy = 0.65
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55.0, -25.0, 0.0)
    sun.light_energy = 1.15
    sun.shadow_enabled = false
    add_child(sun)

func _build_campus_ground() -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = "CampusGrass"
    mesh_instance.mesh = _make_polygon_mesh(campus_boundary, GRASS_Y)
    mesh_instance.material_override = _material(Color(0.48, 0.60, 0.24), 1.0)
    add_child(mesh_instance)

    # Walkable collision surface generated from the same campus polygon.
    var ground_body := StaticBody3D.new()
    ground_body.name = "CampusGroundCollision"
    var ground_collision := CollisionShape3D.new()
    ground_collision.shape = mesh_instance.mesh.create_trimesh_shape()
    ground_body.add_child(ground_collision)
    add_child(ground_body)

func _build_empty_plots() -> void:
    var parent := Node3D.new()
    parent.name = "EmptyBuildingPlots"
    add_child(parent)
    for i in range(empty_plots.size()):
        var plot := MeshInstance3D.new()
        plot.name = "ReservedPlot_%02d" % (i + 1)
        plot.mesh = _make_polygon_mesh(empty_plots[i], PLOT_Y)
        plot.material_override = _material(Color(0.86, 0.87, 0.80), 1.0)
        parent.add_child(plot)

func _build_main_building() -> void:
    # Main Building is landmark 9 on the supplied Pune University Campus plan.
    # The plan places it just south-west of the central road junction, not in the
    # large eastern plot used by the earlier provisional placement.
    # Approximate source-plan centre: (605, 545). Keep the model's 91.4 m
    # north-south axis and face the entrance east toward the internal approach.
    var building := MAIN_BUILDING_SCENE.instantiate() as Node3D
    if building == null:
        push_error("Main Building scene could not be instantiated as Node3D.")
        return
    building.name = "SPPU_Main_Building"
    var world_centre := _to_world_point(Vector2(605.0, 545.0))
    building.position = Vector3(world_centre.x, 0.0, world_centre.y)
    building.rotation.y = deg_to_rad(90.0)
    add_child(building)

func _build_roads() -> void:
    var parent := Node3D.new()
    parent.name = "CampusRoadNetwork"
    add_child(parent)
    for i in range(road_paths.size()):
        var road := MeshInstance3D.new()
        road.name = "Road_%02d" % (i + 1)
        road.mesh = _make_road_mesh(road_paths[i], ROAD_WIDTH, ROAD_Y)
        road.material_override = _material(Color(0.24, 0.25, 0.23), 0.98)
        parent.add_child(road)

        # Rounded junctions/corners prevent visible gaps between road segments.
        for point in road_paths[i]:
            var cap := MeshInstance3D.new()
            cap.name = "RoadJoin_%02d_%03d" % [i + 1, parent.get_child_count()]
            var disc := CylinderMesh.new()
            disc.top_radius = ROAD_WIDTH * 0.5
            disc.bottom_radius = ROAD_WIDTH * 0.5
            disc.height = 0.045
            disc.radial_segments = 12
            cap.mesh = disc
            var world_point := _to_world_point(point)
            cap.position = Vector3(world_point.x, ROAD_Y, world_point.y)
            cap.material_override = road.material_override
            parent.add_child(cap)

func _build_boundary_line() -> void:
    var parent := Node3D.new()
    parent.name = "CampusBoundary"
    add_child(parent)
    var points := _to_world(campus_boundary)
    for i in range(points.size()):
        var a: Vector3 = points[i]
        var b: Vector3 = points[(i + 1) % points.size()]
        var segment := MeshInstance3D.new()
        segment.name = "BoundarySegment_%02d" % i
        segment.mesh = _make_strip(a, b, BORDER_WIDTH, 0.08)
        segment.material_override = _material(Color(0.18, 0.22, 0.13), 1.0)
        parent.add_child(segment)

        # Low invisible boundary barrier keeps the player inside the campus.
        var wall := StaticBody3D.new()
        wall.name = "BoundaryCollider_%02d" % i
        var wall_shape := CollisionShape3D.new()
        var box := BoxShape3D.new()
        var length := Vector2(b.x - a.x, b.z - a.z).length()
        box.size = Vector3(length + 1.0, 3.0, 1.2)
        wall_shape.shape = box
        wall.add_child(wall_shape)
        wall.position = (a + b) * 0.5 + Vector3(0.0, 1.5, 0.0)
        wall.rotation.y = atan2(-(b.z - a.z), b.x - a.x)
        parent.add_child(wall)

func _build_player() -> void:
    var player_script := load("res://scripts/player_controller.gd") as Script
    if player_script == null:
        push_error("Player controller script could not be loaded.")
        return
    var player := CharacterBody3D.new()
    player.set_script(player_script)
    var spawn := _to_world_point(Vector2(550.0, 600.0))
    player.position = Vector3(spawn.x, 0.15, spawn.y)
    add_child(player)

func _build_camera() -> void:
    var camera := Camera3D.new()
    camera.name = "OverviewCamera"
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 2050.0
    camera.position = Vector3(835.0, 2300.0, -900.0)
    add_child(camera)
    camera.look_at(Vector3(835.0, 0.0, -900.0), Vector3(0.0, 0.0, -1.0))
    camera.current = true

func _make_polygon_mesh(points: PackedVector2Array, height: float) -> ArrayMesh:
    var vertices_2d := PackedVector2Array()
    for p in points:
        vertices_2d.append(_to_world_point(p))
    var triangles := Geometry2D.triangulate_polygon(vertices_2d)
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    for p in vertices_2d:
        vertices.append(Vector3(p.x, height, p.y))
        normals.append(Vector3.UP)
    for index in triangles:
        indices.append(index)
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _make_road_mesh(path: PackedVector2Array, width: float, height: float) -> ArrayMesh:
    var points := _to_world(path)
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    for i in range(points.size() - 1):
        var a: Vector3 = points[i]
        var b: Vector3 = points[i + 1]
        var direction := Vector2(b.x - a.x, b.z - a.z).normalized()
        var side := Vector2(-direction.y, direction.x) * width * 0.5
        var base := vertices.size()
        vertices.append(Vector3(a.x + side.x, height, a.z + side.y))
        vertices.append(Vector3(a.x - side.x, height, a.z - side.y))
        vertices.append(Vector3(b.x + side.x, height, b.z + side.y))
        vertices.append(Vector3(b.x - side.x, height, b.z - side.y))
        for j in range(4):
            normals.append(Vector3.UP)
        indices.append_array(PackedInt32Array([base, base + 1, base + 2, base + 2, base + 1, base + 3]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _make_strip(a: Vector3, b: Vector3, width: float, height: float) -> ArrayMesh:
    var d := Vector2(b.x - a.x, b.z - a.z).normalized()
    var side := Vector2(-d.y, d.x) * width * 0.5
    var vertices := PackedVector3Array([
        Vector3(a.x + side.x, height, a.z + side.y),
        Vector3(a.x - side.x, height, a.z - side.y),
        Vector3(b.x + side.x, height, b.z + side.y),
        Vector3(b.x - side.x, height, b.z - side.y)
    ])
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
    arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 2, 1, 3])
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _to_world(points: PackedVector2Array) -> Array[Vector3]:
    var result: Array[Vector3] = []
    for p in points:
        var q := _to_world_point(p)
        result.append(Vector3(q.x, 0.0, q.y))
    return result

func _to_world_point(source: Vector2) -> Vector2:
    return Vector2(
        (source.x - SOURCE_ORIGIN.x) * METRES_PER_PIXEL,
        -(source.y - SOURCE_ORIGIN.y) * METRES_PER_PIXEL
    )

func _material(color: Color, roughness: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material
