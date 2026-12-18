extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 var d=g.daylight
 assert(g.glazing.size()==5 and d.fills.size()==5 and d.sun.shadow_enabled)
 # All openings contain glass collision, but no opaque wall behind their center.
 # Rays are in both outward directions, away from furniture.
 for m in g.glazing:
  var pos=m.global_position+Vector3.UP*.65
  var inward=Vector3.RIGHT if abs(m.global_basis.z.x)>.8 else Vector3.BACK
  var q=PhysicsRayQueryParameters3D.create(pos+inward*.29,pos-inward*.4)
  var hit=g.get_world_3d().direct_space_state.intersect_ray(q)
  assert(hit and hit.collider.has_meta("id") and hit.collider.get_meta("id") in ["阳台窗","窗户"])
  q.exclude=[hit.collider.get_rid()]
  assert(g.get_world_3d().direct_space_state.intersect_ray(q).is_empty())
  assert(m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
 # Distinct, smoothly changing daylight.
 g.inside=true
 g.minutes=990
 g.lighting()
 var day_energy=d.sun.light_energy
 var original_state=d.sky.background_color
 assert(day_energy>0 and d.available_daylight>.9)
 g.interact("客厅灯",false)
 assert(g.lamps[0].light_energy==0.0 and d.sun.light_energy==day_energy and d.sky.background_color==original_state)
 assert(g.lamps[2].light_energy>0)
 g.minutes=1080
 g.lighting()
 assert(d.available_daylight<1.0 and d.available_daylight>0.0)
 var late_direction=d.sun.basis
 g.minutes=1320
 g.lighting()
 assert(d.available_daylight==0 and not d.sun.visible and d.sky.ambient_light_energy<.05)
 for l in d.fills: assert(not l.visible)
 g.interact("客厅灯",false)
 assert(g.lamps[0].light_energy>0 and not d.sun.visible)
 g.minutes=360
 g.lighting()
 assert(d.available_daylight>0 and d.available_daylight<1)
 assert(not d.sun.basis.is_equal_approx(late_direction))
 g.minutes=420
 g.lighting()
 assert(d.available_daylight>.8)
 for i in range(1440):
  var a=d.sample(i)
  var b=d.sample(i+1)
  assert(absf(a.day-b.day)<.02)
 # Afternoon, golden hour and blue hour have clearly separated intensity
 # and tint, while live time still progresses without discontinuities.
 var afternoon=d.sample(990)
 var golden=d.sample(1050)
 var twilight=d.sample(1110)
 var dark=d.sample(1170)
 assert(is_equal_approx(afternoon.day,1.0))
 assert(golden.day<.68 and golden.day>.5)
 assert(twilight.day<.15 and twilight.day>.03)
 assert(golden.sun_color.b<afternoon.sun_color.b-.1)
 assert(twilight.ambient_color.b>twilight.ambient_color.r)
 assert(twilight.fill_color.b>twilight.fill_color.r)
 assert(dark.day==0.0 and dark.direct==0.0)
 for i in range(990,1170):
  var a=d.sample(i)
  var b=d.sample(i+1)
  assert(b.day<=a.day and absf(a.direct-b.direct)<.025)
  assert(absf(a.sun_color.b-b.sun_color.b)<.025)
 # No natural sunlight at night, but residual ambient continues fading.
 var evening=d.sample(1170)
 var late=d.sample(1320)
 var deep=d.sample(1380)
 assert(evening.ambient_energy>late.ambient_energy and late.ambient_energy>deep.ambient_energy)
 assert(deep.ambient_energy<=.0061)
 assert(deep.sky.get_luminance()<late.sky.get_luminance())
 assert(is_equal_approx(d.sample(1439).ambient_energy,d.sample(0).ambient_energy))
 for i in range(1170,1380):
  assert(d.sample(i+1).ambient_energy<=d.sample(i).ambient_energy)
 # F9 preview and F10 restore; does not advance the sim.
 g.minutes=1001
 var notes=g.notes.duplicate()
 var stock=g.stock.duplicate()
 var poses=g.actors.map(func(n):return n.transform)
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=KEY_F9
 g._input(e)
 assert(d.displayed_minutes==990)
 for i in range(7): g._input(e)
 assert(d.displayed_minutes==420)
 g.advance(10)
 assert(g.minutes==1001 and g.notes==notes and g.stock==stock)
 assert(g.actors.map(func(n):return n.transform)==poses)
 e.keycode=KEY_F10
 g._input(e)
 assert(d.preview_index==-1 and d.displayed_minutes==1001)
 g.advance(1)
 assert(g.minutes==1004)
 print("DAYLIGHT PASS: five open apertures with solid glass, separate fixtures, smooth timeline, dusk/dawn, non-story preview")
 quit()
