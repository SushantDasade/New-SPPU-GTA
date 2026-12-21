extends RefCounted

const ROAD_WIDTH := 8.0
const SIDEWALK_WIDTH := 1.8
const CURB_WIDTH := 0.24
const CURB_HEIGHT := 0.18
const ROAD_Y := 0.035
const SIDEWALK_Y := 0.055

static func build(world: Node3D, paths: Array[PackedVector2Array], metres_per_pixel: float, source_origin: Vector2) -> void:
    if metres_per_pixel <= 0.0:
        push_error("Road graphics require a positive map scale.")
        return
    var root := Node3D.new()
    root.name = "CampusRoadNetwork"
    world.add_child(root)

    var asphalt := _make_asphalt_material()
    var pavement := _make_pavement_material()
    var curb_material := _flat_material(Color(0.72, 0.72, 0.66))
    var marking := _flat_material(Color(0.92, 0.92, 0.84))

    for i in range(paths.size()):
        var points := _world_points(paths[i], metres_per_pixel, source_origin)
        if points.size() < 2:
            push_warning("Road path %d has fewer than two points and was skipped." % (i + 1))
            continue

        var road := MeshInstance3D.new()
        road.name = "Road_%02d" % (i + 1)
        road.mesh = _make_strip(points, -ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5, ROAD_Y, metres_per_pixel / 6.0)
        road.material_override = asphalt
        root.add_child(road)

        for side in [-1.0, 1.0]:
            var inner := ROAD_WIDTH * 0.5 + CURB_WIDTH
            var outer := inner + SIDEWALK_WIDTH

            var curb := MeshInstance3D.new()
            curb.name = "Curb_%02d_%s" % [i + 1, "L" if side < 0.0 else "R"]
            curb.mesh = _make_curb_mesh(points, side)
            curb.material_override = curb_material
            root.add_child(curb)

            var sidewalk := MeshInstance3D.new()
            sidewalk.name = "Sidewalk_%02d_%s" % [i + 1, "L" if side < 0.0 else "R"]
            sidewalk.mesh = _make_strip(points, side * inner, side * outer, SIDEWALK_Y, metres_per_pixel / 4.0)
            sidewalk.material_override = pavement
            root.add_child(sidewalk)

        if i in [0, 1, 3, 9]:
            _add_dashed_centerline(root, points, marking, i)

static func _world_points(path: PackedVector2Array, scale: float, origin: Vector2) -> Array[Vector3]:
    var result: Array[Vector3] = []
    for p in path:
        result.append(Vector3((p.x - origin.x) * scale, 0.0, -(p.y - origin.y) * scale))
    return result

static func _offset_at(points: Array[Vector3], index: int, offset: float) -> Vector2:
    var point := Vector2(points[index].x, points[index].z)
    if index == 0:
        var first_delta := Vector2(points[1].x - points[0].x, points[1].z - points[0].z).normalized()
        return point + Vector2(-first_delta.y, first_delta.x) * offset
    if index == points.size() - 1:
        var last_delta := Vector2(points[index].x - points[index - 1].x, points[index].z - points[index - 1].z).normalized()
        return point + Vector2(-last_delta.y, last_delta.x) * offset

    var previous_raw := Vector2(points[index].x - points[index - 1].x, points[index].z - points[index - 1].z)
    var next_raw := Vector2(points[index + 1].x - points[index].x, points[index + 1].z - points[index].z)
    if previous_raw.length_squared() < 0.0001 and next_raw.length_squared() < 0.0001:
        return point
    if previous_raw.length_squared() < 0.0001:
        previous_raw = next_raw
    if next_raw.length_squared() < 0.0001:
        next_raw = previous_raw
    var previous_delta := previous_raw.normalized()
    var next_delta := next_raw.normalized()
    var previous_normal := Vector2(-previous_delta.y, previous_delta.x)
    var next_normal := Vector2(-next_delta.y, next_delta.x)
    var miter := previous_normal + next_normal
    if miter.length_squared() < 0.0001:
        return point + next_normal * offset
    miter = miter.normalized()
    var denominator := maxf(absf(miter.dot(next_normal)), 0.25)
    var miter_length := minf(absf(offset) / denominator, absf(offset) * 4.0)
    return point + miter * signf(offset) * miter_length

static func _make_strip(points: Array[Vector3], inner_offset: float, outer_offset: float, y: float, uv_scale: float) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var distance := 0.0

    for i in range(points.size() - 1):
        var segment_length := Vector2(points[i + 1].x - points[i].x, points[i + 1].z - points[i].z).length()
        if segment_length < 0.01:
            continue
        var inner_a := _offset_at(points, i, inner_offset)
        var outer_a := _offset_at(points, i, outer_offset)
        var inner_b := _offset_at(points, i + 1, inner_offset)
        var outer_b := _offset_at(points, i + 1, outer_offset)
        var base := vertices.size()
        vertices.append(Vector3(inner_a.x, y, inner_a.y))
        vertices.append(Vector3(outer_a.x, y, outer_a.y))
        vertices.append(Vector3(inner_b.x, y, inner_b.y))
        vertices.append(Vector3(outer_b.x, y, outer_b.y))
        for j in range(4):
            normals.append(Vector3.UP)
        uvs.append(Vector2(distance * uv_scale, 0.0))
        uvs.append(Vector2(distance * uv_scale, 1.0))
        uvs.append(Vector2((distance + segment_length) * uv_scale, 0.0))
        uvs.append(Vector2((distance + segment_length) * uv_scale, 1.0))
        _append_quad_indices(indices, base, Vector3(inner_a.x, y, inner_a.y), Vector3(outer_a.x, y, outer_a.y), Vector3(inner_b.x, y, inner_b.y), Vector3.UP)
        distance += segment_length

    return _array_mesh(vertices, normals, uvs, indices)

static func _make_curb_mesh(points: Array[Vector3], side: float) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    var inner_offset := side * ROAD_WIDTH * 0.5
    var outer_offset := side * (ROAD_WIDTH * 0.5 + CURB_WIDTH)
    var bottom_y := SIDEWALK_Y
    var top_y := SIDEWALK_Y + CURB_HEIGHT

    for i in range(points.size() - 1):
        var segment_delta := Vector2(points[i + 1].x - points[i].x, points[i + 1].z - points[i].z)
        if segment_delta.length_squared() < 0.0001:
            continue
        var ia := _offset_at(points, i, inner_offset)
        var oa := _offset_at(points, i, outer_offset)
        var ib := _offset_at(points, i + 1, inner_offset)
        var ob := _offset_at(points, i + 1, outer_offset)

        _append_quad(vertices, normals, indices,
            Vector3(ia.x, top_y, ia.y), Vector3(oa.x, top_y, oa.y),
            Vector3(ib.x, top_y, ib.y), Vector3(ob.x, top_y, ob.y), Vector3.UP)

        var direction := Vector2(points[i + 1].x - points[i].x, points[i + 1].z - points[i].z).normalized()
        var side_normal := Vector3(-direction.y * side, 0.0, direction.x * side)
        _append_quad(vertices, normals, indices,
            Vector3(ia.x, bottom_y, ia.y), Vector3(ia.x, top_y, ia.y),
            Vector3(ib.x, bottom_y, ib.y), Vector3(ib.x, top_y, ib.y), -side_normal)
        _append_quad(vertices, normals, indices,
            Vector3(oa.x, top_y, oa.y), Vector3(oa.x, bottom_y, oa.y),
            Vector3(ob.x, top_y, ob.y), Vector3(ob.x, bottom_y, ob.y), side_normal)

    return _array_mesh(vertices, normals, PackedVector2Array(), indices)

static func _append_quad(vertices: PackedVector3Array, normals: PackedVector3Array, indices: PackedInt32Array, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, normal: Vector3) -> void:
    var base := vertices.size()
    vertices.append_array(PackedVector3Array([p0, p1, p2, p3]))
    for j in range(4):
        normals.append(normal)
    _append_quad_indices(indices, base, p0, p1, p2, normal)

static func _append_quad_indices(indices: PackedInt32Array, base: int, p0: Vector3, p1: Vector3, p2: Vector3, desired_normal: Vector3) -> void:
    var face_normal := (p1 - p0).cross(p2 - p0)
    if face_normal.dot(desired_normal) >= 0.0:
        indices.append_array(PackedInt32Array([base, base + 1, base + 2, base + 2, base + 1, base + 3]))
    else:
        indices.append_array(PackedInt32Array([base, base + 2, base + 1, base + 2, base + 3, base + 1]))

static func _array_mesh(vertices: PackedVector3Array, normals: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array) -> ArrayMesh:
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    if not uvs.is_empty():
        arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    if not vertices.is_empty() and not indices.is_empty():
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

static func _add_dashed_centerline(root: Node3D, points: Array[Vector3], material: StandardMaterial3D, road_index: int) -> void:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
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
            var start := Vector2(a.x, a.z) + direction * cursor
            var finish := start + direction * dash_length
            var side := Vector2(-direction.y, direction.x) * 0.07
            var base := vertices.size()
            vertices.append(Vector3(start.x - side.x, ROAD_Y + 0.025, start.y - side.y))
            vertices.append(Vector3(start.x + side.x, ROAD_Y + 0.025, start.y + side.y))
            vertices.append(Vector3(finish.x - side.x, ROAD_Y + 0.025, finish.y - side.y))
            vertices.append(Vector3(finish.x + side.x, ROAD_Y + 0.025, finish.y + side.y))
            for j in range(4):
                normals.append(Vector3.UP)
            indices.append_array(PackedInt32Array([base, base + 1, base + 2, base + 2, base + 1, base + 3]))
            cursor += 5.5
    if vertices.is_empty():
        return
    var line := MeshInstance3D.new()
    line.name = "CentreLine_%02d" % (road_index + 1)
    line.mesh = _array_mesh(vertices, normals, PackedVector2Array(), indices)
    line.material_override = material
    root.add_child(line)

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
