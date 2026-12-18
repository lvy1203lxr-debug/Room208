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
 # Only the 7 physical room fixtures and 5 pre-existing daylight fills.
 assert(g.lamps.size()==7)
 assert(g.find_children("*","OmniLight3D",true,false).size()==7)
 assert(g.find_children("*","SpotLight3D",true,false).size()==5)
 var targets={"大房间":Vector3(-1.75,.04,-.64),"小房间":Vector3(-3.1,.04,.25),"卫浴":Vector3(-1.95,.04,.4)}
 for id in targets:
  var lamp=g.light_groups[id+"灯"][0]
  var door=g.doors[id]
  var target=targets[id]
  var ceiling=Vector3(target.x,2.8,target.z)
  assert(lamp.shadow_enabled and lamp.visible and is_equal_approx(lamp.light_energy,1.4))
  assert(lamp.global_position.distance_to(target)<lamp.omni_range)
  var closed=g.ray(lamp.global_position,target)
  assert(closed and closed.collider.get_meta("id","")==id,"expected closed door "+id)
  g.player.position=door.frame.position-door.frame.basis.z*signf(door.leaf.position.z)*.7
  g.daylight.preview_index=5
  g.lighting()
  g.interact(id,false)
  await create_timer(.5).timeout
  assert(door.open)
  assert(g.ray(lamp.global_position,target).is_empty(),"floor path obstructed "+id)
  assert(g.ray(lamp.global_position,ceiling),"ceiling should be blocked by lintel "+id)
  g.interact(id+"灯",false)
  assert(not lamp.visible and is_zero_approx(lamp.light_energy))
  g.interact(id+"灯",false)
  assert(lamp.visible)
  g.interact(id,false)
  await create_timer(.5).timeout
  assert(not door.open and g.ray(lamp.global_position,target))
  assert(not g.lamps[0].visible)
 g.daylight.end_preview()
 assert(g.minutes==1380)
 print("SPILL PASS: only physical fixtures, open-door floor paths, closed-door and lintel occlusion, lamp switches")
 quit()
