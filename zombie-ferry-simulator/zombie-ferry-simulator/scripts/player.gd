extends CharacterBody2D
class_name Player

const PLAYER_SPRITE_PATH: String = "res://assets/player.png"
const TARGET_SPRITE_SIZE: float = 64.0

@export var move_speed: float = 155.0
@export var sprite_scale: float = 0.12
@export var drag_follow_smoothing: float = 14.0
var aura_radius: float = 174.0
var playable_bounds: Rect2 = Rect2(210.0, 170.0, 540.0, 260.0)
var drag_target_position: Vector2 = Vector2.ZERO
var is_dragging: bool = false
var active_touch_index: int = -1

var player_texture: Texture2D = null
var aura_texture: Texture2D = null
var player_visual_time: float = 0.0
var beacon_glow: Sprite2D = null
var shimmer_ring: Line2D = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var aura_glow: Sprite2D = $AuraGlow
@onready var aura_light: PointLight2D = $AuraLight
@onready var body: Polygon2D = $Body
@onready var name_tag: Label = $NameTag

func _ready() -> void:
	sprite.scale = Vector2.ONE * sprite_scale
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(PLAYER_SPRITE_PATH):
		player_texture = load(PLAYER_SPRITE_PATH) as Texture2D
		sprite.texture = player_texture
		if player_texture != null:
			_apply_sprite_scale(player_texture.get_size())
			sprite.visible = true
			body.visible = false
		else:
			sprite.visible = false
			body.visible = true
	else:
		sprite.visible = false
		body.visible = true

	aura_texture = _create_aura_texture()
	aura_glow.texture = aura_texture
	aura_glow.centered = true
	aura_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	aura_glow.modulate = Color(0.5, 1.0, 0.62, 0.055)
	aura_glow.scale = Vector2.ONE * 1.46

	aura_light.texture = aura_texture
	aura_light.color = Color(0.36, 1.0, 0.52, 1.0)
	aura_light.energy = 0.5
	aura_light.texture_scale = 1.62
	_setup_player_visual_fx()

	_update_name_tag_position()
	drag_target_position = global_position

func _process(delta: float) -> void:
	_update_player_visual_fx(delta)

func set_aura_radius(new_radius: float) -> void:
	aura_radius = new_radius
	_update_aura_fx_scale()

func set_playable_bounds(bounds: Rect2) -> void:
	playable_bounds = bounds
	_clamp_to_playable_bounds()
	drag_target_position = _clamp_to_bounds(drag_target_position)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event as InputEventScreenTouch
		if touch_event.pressed:
			active_touch_index = touch_event.index
			is_dragging = true
			drag_target_position = _clamp_to_bounds(_screen_to_world(touch_event.position))
		elif touch_event.index == active_touch_index:
			active_touch_index = -1
			is_dragging = false
		return

	if event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event as InputEventScreenDrag
		if drag_event.index == active_touch_index:
			is_dragging = true
			drag_target_position = _clamp_to_bounds(_screen_to_world(drag_event.position))
		return

	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT:
			is_dragging = mouse_button_event.pressed
			if is_dragging:
				drag_target_position = _clamp_to_bounds(get_global_mouse_position())
		return

	if event is InputEventMouseMotion and is_dragging:
		drag_target_position = _clamp_to_bounds(get_global_mouse_position())

func _create_aura_texture() -> Texture2D:
	var image_size: int = 128
	var image: Image = Image.create(image_size, image_size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(float(image_size - 1) * 0.5, float(image_size - 1) * 0.5)
	for y: int in range(image_size):
		for x: int in range(image_size):
			var distance: float = center.distance_to(Vector2(float(x), float(y))) / center.x
			var alpha: float = clampf(1.0 - pow(distance, 1.8), 0.0, 1.0)
			image.set_pixel(x, y, Color(0.75, 1.0, 0.82, alpha))
	return ImageTexture.create_from_image(image)

func _create_beacon_texture() -> Texture2D:
	var image_size: int = 64
	var image: Image = Image.create(image_size, image_size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(float(image_size - 1) * 0.5, float(image_size - 1) * 0.5)
	for y: int in range(image_size):
		for x: int in range(image_size):
			var distance: float = center.distance_to(Vector2(float(x), float(y))) / center.x
			var alpha: float = clampf(1.0 - pow(distance, 2.15), 0.0, 1.0)
			image.set_pixel(x, y, Color(0.95, 1.0, 0.99, alpha))
	return ImageTexture.create_from_image(image)

func _setup_player_visual_fx() -> void:
	beacon_glow = Sprite2D.new()
	beacon_glow.texture = _create_beacon_texture()
	beacon_glow.centered = true
	beacon_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	beacon_glow.modulate = Color(1.0, 1.0, 1.0, 0.12)
	beacon_glow.scale = Vector2.ONE * 0.52
	beacon_glow.z_index = 5
	beacon_glow.z_as_relative = false
	add_child(beacon_glow)

	shimmer_ring = Line2D.new()
	shimmer_ring.width = 1.8
	shimmer_ring.closed = true
	shimmer_ring.default_color = Color(0.9, 1.0, 0.96, 0.44)
	shimmer_ring.z_index = 5
	shimmer_ring.z_as_relative = false
	var ring_points: PackedVector2Array = PackedVector2Array()
	for segment: int in range(22):
		var angle: float = TAU * float(segment) / 22.0
		ring_points.append(Vector2(cos(angle) * 14.0, sin(angle) * 10.0))
	shimmer_ring.points = ring_points
	add_child(shimmer_ring)

func _update_player_visual_fx(delta: float) -> void:
	player_visual_time += delta
	if beacon_glow != null:
		var pulse: float = 1.0 + sin(player_visual_time * 2.2) * 0.08
		beacon_glow.scale = Vector2.ONE * (0.52 * pulse)
		beacon_glow.modulate.a = 0.1 + (sin(player_visual_time * 2.2) + 1.0) * 0.03
	if shimmer_ring != null:
		var shimmer: float = 0.94 + (sin(player_visual_time * 3.1) + 1.0) * 0.06
		shimmer_ring.scale = Vector2.ONE * shimmer
		shimmer_ring.default_color.a = 0.34 + (sin(player_visual_time * 2.6) + 1.0) * 0.08

func _update_aura_fx_scale() -> void:
	var scale_factor: float = aura_radius / 174.0
	aura_glow.scale = Vector2.ONE * (1.28 * scale_factor)
	aura_light.texture_scale = 1.82 * scale_factor

func _apply_sprite_scale(texture_size: Vector2) -> void:
	var largest_dimension: float = max(texture_size.x, texture_size.y)
	if largest_dimension <= 0.0:
		sprite.scale = Vector2.ONE * sprite_scale
		return

	var computed_scale: float = TARGET_SPRITE_SIZE / largest_dimension
	sprite.scale = Vector2.ONE * computed_scale

func _update_name_tag_position() -> void:
	var visual_half_height: float = 10.0
	if sprite.visible and player_texture != null:
		visual_half_height = player_texture.get_height() * sprite.scale.y * 0.5

	name_tag.position = Vector2(-18.0, -visual_half_height - 18.0)

func _physics_process(delta: float) -> void:
	var clamped_target: Vector2 = _clamp_to_bounds(drag_target_position)
	var follow_alpha: float = 1.0 - exp(-drag_follow_smoothing * delta)
	var next_position: Vector2 = global_position.lerp(clamped_target, follow_alpha)
	var travel: Vector2 = next_position - global_position
	var max_step: float = move_speed * delta
	if travel.length() > max_step and max_step > 0.0:
		next_position = global_position + travel.normalized() * max_step

	velocity = (next_position - global_position) / maxf(delta, 0.0001)
	global_position = next_position
	_clamp_to_playable_bounds()

func _clamp_to_playable_bounds() -> void:
	if playable_bounds.size.x <= 0.0 or playable_bounds.size.y <= 0.0:
		return

	global_position = Vector2(
		clampf(global_position.x, playable_bounds.position.x, playable_bounds.end.x),
		clampf(global_position.y, playable_bounds.position.y, playable_bounds.end.y)
	)

func _clamp_to_bounds(target_position: Vector2) -> Vector2:
	if playable_bounds.size.x <= 0.0 or playable_bounds.size.y <= 0.0:
		return target_position

	return Vector2(
		clampf(target_position.x, playable_bounds.position.x, playable_bounds.end.x),
		clampf(target_position.y, playable_bounds.position.y, playable_bounds.end.y)
	)

func _screen_to_world(screen_position: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * screen_position
