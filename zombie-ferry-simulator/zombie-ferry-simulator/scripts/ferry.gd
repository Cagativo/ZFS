extends Node2D
class_name Ferry

const TILE_SIZE: int = 16
const DECK_COLUMNS: int = 39
const DECK_ROWS: int = 21

@onready var deck_layer: TileMapLayer = $DeckLayer
@onready var shadow_layer: TileMapLayer = $ShadowLayer

func _ready() -> void:
	_build_deck_tiles()
	_build_shadow_tiles()
	_populate_deck()

func _build_deck_tiles() -> void:
	deck_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	deck_layer.tile_set = _create_tile_set(_create_deck_atlas_texture(), 4)
	deck_layer.position = Vector2(-float(DECK_COLUMNS * TILE_SIZE) * 0.5, -float(DECK_ROWS * TILE_SIZE) * 0.5)

func _build_shadow_tiles() -> void:
	shadow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow_layer.tile_set = _create_tile_set(_create_shadow_atlas_texture(), 1)
	shadow_layer.position = Vector2(-float(DECK_COLUMNS * TILE_SIZE) * 0.5, -float(DECK_ROWS * TILE_SIZE) * 0.5)

func _populate_deck() -> void:
	for y: int in range(DECK_ROWS):
		for x: int in range(DECK_COLUMNS):
			var variant: int = (x + (y * 2)) % 4
			deck_layer.set_cell(Vector2i(x, y), 0, Vector2i(variant, 0))

	for x: int in range(DECK_COLUMNS):
		shadow_layer.set_cell(Vector2i(x, 0), 0, Vector2i(0, 0))
		shadow_layer.set_cell(Vector2i(x, DECK_ROWS - 1), 0, Vector2i(0, 0))

	for y: int in range(DECK_ROWS):
		shadow_layer.set_cell(Vector2i(0, y), 0, Vector2i(0, 0))
		shadow_layer.set_cell(Vector2i(DECK_COLUMNS - 1, y), 0, Vector2i(0, 0))

	for x: int in range(5, DECK_COLUMNS - 5):
		if x % 2 == 0:
			shadow_layer.set_cell(Vector2i(x, 4), 0, Vector2i(0, 0))
			shadow_layer.set_cell(Vector2i(x, 16), 0, Vector2i(0, 0))

func _create_tile_set(atlas_texture: Texture2D, atlas_columns: int) -> TileSet:
	var tile_set: TileSet = TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)

	var atlas_source: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas_source.texture = atlas_texture
	atlas_source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)

	for tile_index: int in range(atlas_columns):
		atlas_source.create_tile(Vector2i(tile_index, 0))

	tile_set.add_source(atlas_source)
	return tile_set

func _create_deck_atlas_texture() -> Texture2D:
	var image: Image = Image.create(TILE_SIZE * 4, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))

	var base_colors: Array[Color] = [
		Color(0.43, 0.32, 0.2, 1.0),
		Color(0.46, 0.35, 0.22, 1.0),
		Color(0.4, 0.3, 0.18, 1.0),
		Color(0.49, 0.37, 0.24, 1.0)
	]
	var accent_colors: Array[Color] = [
		Color(0.68, 0.52, 0.33, 0.9),
		Color(0.63, 0.48, 0.3, 0.9),
		Color(0.7, 0.54, 0.35, 0.88),
		Color(0.62, 0.46, 0.29, 0.9)
	]
	var shadow_colors: Array[Color] = [
		Color(0.26, 0.19, 0.13, 1.0),
		Color(0.24, 0.18, 0.12, 1.0),
		Color(0.22, 0.16, 0.11, 1.0),
		Color(0.25, 0.19, 0.12, 1.0)
	]

	for tile_index: int in range(4):
		var offset_x: int = tile_index * TILE_SIZE
		for y: int in range(TILE_SIZE):
			for x: int in range(TILE_SIZE):
				var edge_strength: float = 0.0
				if x < 2 or x > TILE_SIZE - 3:
					edge_strength = 0.25
				if y < 2:
					edge_strength = max(edge_strength, 0.18)
				var color: Color = base_colors[tile_index].lerp(shadow_colors[tile_index], edge_strength)
				if y == 5 or y == 11:
					color = color.lerp(accent_colors[tile_index], 0.22)
				if x == 7 or x == 8:
					color = color.lerp(accent_colors[tile_index], 0.12)
				if (x + y + tile_index) % 11 == 0:
					color = color.lightened(0.08)
				image.set_pixel(offset_x + x, y, color)

	return ImageTexture.create_from_image(image)

func _create_shadow_atlas_texture() -> Texture2D:
	var image: Image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	for y: int in range(TILE_SIZE):
		for x: int in range(TILE_SIZE):
			var distance_from_edge: float = min(min(float(x), float(TILE_SIZE - 1 - x)), min(float(y), float(TILE_SIZE - 1 - y)))
			var alpha: float = 0.0
			if distance_from_edge < 5.0:
				alpha = 0.26 - distance_from_edge * 0.035
			elif y in [4, 5, 10, 11]:
				alpha = 0.13
			image.set_pixel(x, y, Color(0.02, 0.03, 0.05, clampf(alpha, 0.0, 0.28)))

	return ImageTexture.create_from_image(image)