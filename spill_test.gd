extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.inside=true
 g.minutes=1380
 g.lighting()
 g.interact("客厅灯",false)
 assert(g.doorway_spill.size()==3 and g.lamps.size()==7)
 for id in g.doorway_spill:
  var light=g.doorway_spill[id]
  assert(light is OmniLight3D and not light.visible and light.light_energy==0.0 and light.shadow_enabled)
  assert(light.light_specular==0.0 and light.omni_attenuation>=2.0)
 for id in ["大房间","小房间","卫浴"]:
  var light=g.doorway_spill[id]
  var d=g.doors[id]
  var outside=-signf(d.leaf.position.z)
  assert(light.position.z*outside<-.5)
  var fixed_position=light.position
  g.player.position=d.frame.position+d.frame.basis.z*outside*.7
  # Preview stops clock, but not door movement or the linked light.
  g.daylight.preview_index=5
  g.lighting()
  g.interact(id,false)
  await create_timer(.19).timeout
  assert(g.doorway_openness(id)>0.0 and g.doorway_openness(id)<1.0)
  var partial=light.light_energy
  assert(light.visible and partial>0)
  await create_timer(.4).timeout
  assert(g.doorway_openness(id)>.99 and light.light_energy>partial and light.visible)
  assert(is_equal_approx(light.light_energy,1.4*.13) and light.position==fixed_position)
  for other in g.doorway_spill:
   if other!=id: assert(not g.doorway_spill[other].visible)
  g.interact(id+"灯",false)
  assert(not light.visible and light.light_energy==0.0)
  g.interact(id+"灯",false)
  assert(light.visible)
  g.interact(id,false)
  await create_timer(.19).timeout
  assert(light.light_energy>0 and light.light_energy<1.4*.13)
  await create_timer(.4).timeout
  assert(not light.visible and is_zero_approx(light.light_energy))
  assert(not g.lamps[0].visible)
 g.daylight.end_preview()
 assert(g.minutes==1380)
 print("SPILL PASS: three weak diffuse emitters inside rooms, smooth aperture ramp, lamp linkage, closed-door isolation, preview")
 quit()
