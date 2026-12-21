extends RefCounted

static func make_grass_material() -> StandardMaterial3D:
    var image := Image.create(128, 128, false, Image.FORMAT_RGB8)
    for y in range(128):
        for x in range(128):
            var wave := sin(float(x) * 0.19) * 0.012 + cos(float(y) * 0.13) * 0.010
            var fleck := sin(float(x * 17 + y * 31)) * cos(float(x * 7 - y * 13)) * 0.018
            var v := wave + fleck
            image.set_pixel(x, y, Color(0.36 + v, 0.49 + v, 0.20 + v * 0.7))
    var material := StandardMaterial3D.new()
    material.albedo_texture = ImageTexture.create_from_image(image)
    material.roughness = 1.0
    return material
