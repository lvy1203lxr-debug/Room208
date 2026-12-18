extends Node3D
## Time-driven lighting for the temporary apartment. Minutes are supplied by the game.
## All values describe the provisional art direction, not the story calendar.
const PREVIEW_TIMES = [990.0, 1050.0, 1110.0, 1170.0, 1320.0, 360.0, 420.0]
var preview_index := -1
var sun := DirectionalLight3D.new()
var fills: Array[SpotLight3D] = []
var sky: Environment
var available_daylight := 0.0
var displayed_minutes := 990.0
var last_applied := -1.0

func setup(environment: Environment):
 sky = environment
 sky.background_mode = Environment.BG_COLOR
 sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 add_child(sun)
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 24.0
 sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
 sun.shadow_bias = 0.055
 sun.shadow_normal_bias = 0.65

func add_window(center: Vector3, inward: Vector3, width: float):
 # Local sky bounce, separate from the actual exterior directional light.
 var fill := SpotLight3D.new()
 add_child(fill)
 fill.position = center + inward * 0.18
 fill.basis = Basis.looking_at((inward + Vector3.DOWN * 0.40).normalized())
 fill.spot_range = clampf(3.0 + width * 0.55, 3.0, 6.5)
 fill.spot_angle = 63.0
 fill.spot_attenuation = 1.15
 fill.spot_angle_attenuation = 0.8
 fill.shadow_enabled = true
 fill.shadow_bias = 0.1
 fill.set_meta("strength", clampf(width * 0.25, 0.36, 1.0))
 fills.append(fill)

static func sample(t: float) -> Dictionary:
 t = fposmod(t, 1440.0)
 var dawn := smoothstep(315.0, 450.0, t)
 var dusk := 1.0 - smoothstep(1010.0, 1170.0, t)
 var illumination := dawn * dusk
 var horizon := maxf(1.0 - smoothstep(360.0, 510.0, t), smoothstep(1000.0, 1125.0, t))
 var color := Color("fff4dd").lerp(Color("ffb482"), horizon * 0.82)
 var overhead := sin(clampf((t - 350.0) / 790.0, 0.0, 1.0) * PI)
 # The measured orientation is not available. Use a consistent provisional west/north facade.
 var direction := Vector3(lerpf(0.22, 0.86, smoothstep(700.0, 1150.0, t)), -lerpf(0.28, 1.05, overhead), 0.82).normalized()
 var direct := illumination * smoothstep(350.0, 415.0, t) * (1.0 - smoothstep(1080.0, 1165.0, t))
 var sky_color := Color("0c1422").lerp(Color("9dbcd2").lerp(Color("e4ab8c"), horizon * 0.48), illumination)
 var ambient_color := Color("95afce").lerp(Color("d8dbe0"), illumination * 0.75)
 return {"day": illumination, "direct": direct, "sun_color": color, "direction": direction, "sky": sky_color, "ambient_color": ambient_color}

func apply(game_minutes: float, legacy_night: bool = false):
 displayed_minutes = PREVIEW_TIMES[preview_index] if preview_index >= 0 else (1320.0 if legacy_night else game_minutes)
 if is_equal_approx(last_applied, displayed_minutes): return
 last_applied = displayed_minutes
 var state := sample(displayed_minutes)
 available_daylight = state.day
 sky.background_color = state.sky
 sky.ambient_light_color = state.ambient_color
 sky.ambient_light_energy = 0.035 + 0.38 * state.day
 sun.basis = Basis.looking_at(state.direction)
 sun.light_color = state.sun_color
 sun.light_energy = 1.45 * state.direct
 sun.visible = state.direct > 0.001
 for fill in fills:
  fill.light_color = Color("c5dbef").lerp(Color("f7d6b4"), state.day * 0.36)
  fill.light_energy = state.day * float(fill.get_meta("strength"))
  fill.visible = state.day > 0.001

func next_preview():
 preview_index += 1
 if preview_index >= PREVIEW_TIMES.size(): preview_index = -1

func end_preview():
 preview_index = -1
