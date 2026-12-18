extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 assert(g.bunks.size()==6)
 for bed in g.bunks:
  var body=bed.get_children().filter(func(n): return n is StaticBody3D)[0]
  var shape=body.get_child(0).shape
  assert(shape.size.is_equal_approx(Vector3(1.04,2.2,2.12)))
  # Shrink a little to exclude mere surface contacts, then check the full
  # volume against other furniture, walls, doors and importantly other beds.
  var probe=BoxShape3D.new()
  probe.size=shape.size-Vector3(.025,.04,.025)
  var query=PhysicsShapeQueryParameters3D.new()
  query.shape=probe
  query.transform=body.global_transform
  query.exclude=[body.get_rid(),g.player.get_rid()]
  var hits=g.get_world_3d().direct_space_state.intersect_shape(query)
  assert(hits.is_empty(),"bed intersects other object at "+str(bed.position))
 # Upper-bed camera is above mattress and below ceiling.
 assert(g.UPPER_BED_VIEW.y>1.56*1.1+.22 and g.UPPER_BED_VIEW.y<2.90)
 g.inside=true
 g.interact("我 / 周插b",false)
 assert(g.mode=="bed")
 g.bedtime()
 for i in range(g.actors.size()):
  assert(is_equal_approx(g.actors[i].position.y,g.BEDS[i].y+.14))
 g.night(0,false)
 assert(g.cam.position.is_equal_approx(g.UPPER_BED_VIEW-Vector3.UP*.03))
 g.resume_room()
 assert(g.mode=="walk")
 print("BEDS PASS: six enlarged solid beds, no geometric overlaps, raised sleeping anchors and camera, return to room")
 quit()
