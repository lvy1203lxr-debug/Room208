extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.inside=true
 assert(g.lamps.size()==7 and g.light_groups.size()==4)
 var all_omni=g.get_children().filter(func(n): return n is OmniLight3D)
 assert(all_omni.size()==7)
 assert(g.light_groups["客厅灯"].size()==2 and g.light_groups["卫浴灯"].size()==3)
 for l in all_omni:
  assert(l.shadow_enabled)
  assert(not (l.position.x<0 and l.position.x>-4 and abs(l.position.z)<1.25))
  assert(l.position.z<5)
 for id in g.light_states:
  var rocker=g.light_switches[id]
  var origin=rocker.get_parent().global_position
  var normal=rocker.get_parent().global_basis.z
  var hit=g.ray(origin+normal*.8,origin)
  assert(hit and hit.collider.get_meta("id","")==id,"unreachable switch "+id)
  var sun=g.daylight.sun.light_energy
  g.focus=id
  var key=InputEventKey.new()
  key.pressed=true
  key.keycode=KEY_E
  g._input(key)
  for group in g.light_groups:
   for light in g.light_groups[group]:
    assert(light.visible==(group!=id))
    assert(is_equal_approx(light.light_energy,0.0 if group==id else 1.4))
  assert(g.daylight.sun.light_energy==sun)
  key.keycode=KEY_F
  g._input(key)
  assert(not g.light_states[id])
  key.keycode=KEY_F9
  g._input(key)
  key.keycode=KEY_E
  g._input(key)
  assert(g.light_states[id])
  key.keycode=KEY_F10
  g._input(key)
  assert(g.light_states[id])
 # The two bedroom switches must be accessible inside, with the doors open
 # as well as closed; the wall must block interaction from its reverse side.
 for id in ["大房间灯","小房间灯"]:
  var origin=g.light_switches[id].get_parent().global_position
  var normal=g.light_switches[id].get_parent().global_basis.z
  assert(origin.z < -1.25 if id=="大房间灯" else origin.x < -4.0)
  var back_hit=g.ray(origin-normal*.8,origin)
  assert(back_hit and back_hit.collider.get_meta("id","")!=id)
  var door_id=id.trim_suffix("灯")
  var d=g.doors[door_id]
  g.player.position=d.frame.position+d.frame.basis.z*.7
  g.toggle(door_id)
  await create_timer(.5).timeout
  assert(d.open)
  var hit=g.ray(origin+normal*.8,origin)
  assert(hit and hit.collider.get_meta("id","")==id)
 # Independently disabled lamps do not relight on time advance or legacy bedtime.
 for id in g.light_states: g.interact(id,false)
 g.minutes=1320
 g.lighting()
 for l in g.lamps: assert(not l.visible and l.light_energy==0)
 g.mode="night"
 g.lighting()
 for l in g.lamps: assert(not l.visible and l.light_energy==0)
 print("LIGHTS PASS: no corridor fixtures, independent circuits, reachable switches, E controls, preview, time and old night")
 quit()
