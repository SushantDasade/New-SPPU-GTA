extends RefCounted

const ROAD_WIDTH := 8.0
const SIDEWALK_WIDTH := 1.8
const CURB_WIDTH := 0.24
const CURB_HEIGHT := 0.18
const ROAD_Y := 0.035
const SIDEWALK_Y := 0.055

static func build(world: Node3D, paths: Array[PackedVector2Array], metres_per_pixel: float, source_origin: Vector2) -> void:
    var root := Node3D.new()
    root.name = "CampusRoadNetwork"
    world.add_child(root)
    var asphalt := _make_asphalt_material()
    var pavement := _make_pavement_material()
    var curb_dark := _flat_material(Color(0.10, 0.11, 0.11))
    var curb_light := _flat_material(Color(0.78, 0.78, 0.72))
    var marking := _flat_material(Color(0.92, 0.92, 0.84))

    for i in range(paths.size()):
        var points := _world_points(paths[i], metres_per_pixel, source_origin)
        var road := MeshInstance3D.new()
        road.name = "Road_%02d" % (i + 1)
        road.mesh = _make_strip(points, -ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5, ROAD_Y, metres_per_pixel / 6.0)
        road.material_override = asphalt
        root.add_child(road)

        for side in [-1.0, 1.0]:
            var inner := ROAD_WIDTH * 0.5 + CURB_WIDTH
            var outer := inner + SIDEWALK_WIDTH
            var sidewalk := MeshInstance3D.new()
            sidewalk.name = "Sidewalk_%02d_%s" % [i + 1, "L" if side < 0.0 else "R"]
            sidewalk.mesh = _make_strip(points, side * inner, side * outer, SIDEWALK_Y, metres_per_pixel / 4.0)
            sidewalk.material_override = pavement
            root.add_child(sidewalk)
            _add_curb_segments(root, points, side, ROAD_WIDTH * 0.5 + CURB_WIDTH * 0.5, curb_dark, curb_light)

        if i in [0, 1, 3, 9]:
            _add_dashed_centerline(root, points, marking, i)

static func _world_points(path: PackedVector2Array, scale: float, origin: Vector2) -> Array[Vector3]:
    var result: Array[Vector3] = []
    for p in path:
        result.append(Vector3((p.x - origin.x) * scale, 0.0, -(p.y - origin.y) * scale))
    return result

static func _make_strip(points: Array[Vector3], inner_offset: float, outer_offset: float, y: float, uv_scale: float) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var distance := 0.0
    for i in range(points.size() - 1):
        var a: Vector3 = points[i]
        var b: Vector3 = points[i + 1]
        var delta := Vector2(b.x - a.x, b.z - a.z)
        var length := delta.length()
        if length < 0.01:
            continue
        var direction := delta / length
        var side := Vector2(-direction.y, direction.x)
        var base := vertices.size()
        var p0 := Vector2(a.x, a.z) + side * inner_offset
        var p1 := Vector2(a.x, a.z) + side * outer_offset
        var p2 := Vector2(b.x, b.z) + side * inner_offset
        var p3 := Vector2(b.x, b.z) + side * outer_offset
        vertices.append(Vector3(p0.x, y, p0.y))
        vertices.append(Vector3(p1.x, y, p1.y))
        vertices.append(Vector3(p2.x, y, p2.y))
        vertices.append(Vector3(p3.x, y, p3.y))
        for j in range(4):
            normals.append(Vector3.UP)
        uvs.append(Vector2(distance * uv_scale, 0.0))
        uvs.append(Vector2(distance * uv_scale, 1.0))
        uvs.append(Vector2((distance + length) * uv_scale, 0.0))
        uvs.append(Vector2((distance + length) * uv_scale, 1.0))
        indices.append_array(PackedInt32Array([base, base + 1, base + 2, base + 2, base + 1, base + 3]))
        distance += length
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

static func _add_curb_segments(root: Node3D, points: Array[Vector3], side: float, offset: float, dark: StandardMaterial3D, light: StandardMaterial3D) -> void:
    for i in range(points.size() - 1):
        var a: Vector3 = points[i]
        var b: Vector3 = points[i + 1]
        var delta := Vector2(b.x - a.x, b.z - a.z)
        var length := delta.length()
        if length < 0.1:
            continue
        var direction := delta / length
        var normal := Vector2(-direction.y, direction.x) * side
        var usable := maxf(0.0, length - 0.15)
        var count := maxi(1, int(ceil(usable / 1.5)))
        for k in range(count):
            var start := (float(k) / float(count)) * usable
            var finish := (float(k + 1) / float(count)) * usable
            var mid := (start + finish) * 0.5
            var pos2 := Vector2(a.x, a.z) + direction * mid + normal * offset
            var block := MeshInstance3D.new()
            block.name = "Curb_%02d_%02d_%02d" % [i, k, int(side)]
            var box := BoxMesh.new()
            box.size = Vector3(finish - start, CURB_HEIGHT, CURB_WIDTH)
            block.mesh = box
            block.position = Vector3(pos2.x, SIDEWALK_Y + CURB_HEIGHT * 0.5, pos2.y)
            block.rotation.y = atan2(-direction.y, direction.x)
            block.material_override = light if k % 2 == 0 else dark
            root.add_child(block)

static func _add_dashed_centerline(root: Node3D, points: Array[Vector3], material: StandardMaterial3D, road_index: int) -> void:
    for i in range(points.size() - 1):
        var a: Vector3 = points[i]
        var b: Vector3 = points[i + 1]
        var delta := Vector2(b.x - a.x, b.z - a.z)
        var length := delta.length()
        if length < 0.1:
            continue
        var direction := delta / length
        var cursor := 1.0
        while cursor < length - 0.5:
            var dash_length := minf(2.8, length - cursor)
            var mid := Vector2(a.x, a.z) + direction * (cursor + dash_length * 0.5)
            var dash := MeshInstance3D.new()
            dash.name = "CentreDash_%02d_%03d" % [road_index + 1, i]
            var box := BoxMesh.new()
            box.size = Vector3(0.14, 0.025, dash_length)
            dash.mesh = box
            dash.position = Vector3(mid.x, ROAD_Y + 0.025, mid.y)
            dash.rotation.y = atan2(-direction.y, direction.x) + PI * 0.5
            dash.material_override = material
            root.add_child(dash)
            cursor += 5.5

static func _make_asphalt_material() -> StandardMaterial3D:
    var image := Image.create(128, 128, false, Image.FORMAT_RGB8)
    for y in range(128):
        for x in range(128):
            var noise := sin(float(x * 19 + y * 7)) * cos(float(y * 13 - x * 5)) * 0.018
            var value := 0.19 + noise
            image.set_pixel(x, y, Color(value, value * 1.02, value * 1.04))
    var material := StandardMaterial3D.new()
    material.albedo_texture = ImageTexture.create_from_image(image)
    material.roughness = 0.96
    return material

static func _make_pavement_material() -> StandardMaterial3D:
    var image := Image.create(64, 64, false, Image.FORMAT_RGB8)
    for y in range(64):
        for x in range(64):
            var seam := (x % 16 == 0 or y % 16 == 0)
            var noise := sin(float(x * 11 + y * 3)) * 0.012
            var base := 0.48 + noise if not seam else 0.34
            image.set_pixel(x, y, Color(base, base * 0.98, base * 0.91))
    var material := StandardMaterial3D.new()
    material.albedo_texture = ImageTexture.create_from_image(image)
    material.roughness = 0.92
    return material

static func _flat_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    return material
