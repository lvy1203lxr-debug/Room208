extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 var p=g.player
 assert(p.position.z>5 and p.test_move(p.transform,Vector3.FORWARD*3))
 g.interact("入户门",false)
 await physics_frame
 assert(not p.test_move(p.transform,Vector3.FORWARD*3))
 p.move_and_collide(Vector3.FORWARD*3)
 g.crossing()
 await physics_frame
 assert(g.needs_morning_check(true))
 for i in 4: g.interact("入户门",false)
 assert(not g.needs_morning_check(true) and p.test_move(p.transform,Vector3.BACK*3))
 var t=g.minutes
 g.mode="bag"
 g.advance(2)
 assert(t==g.minutes)
 g.mode="walk"
 g.advance(2)
 assert(t<g.minutes)
 assert(p.test_move(Transform3D(Basis(),Vector3(2,0,-3)),Vector3.FORWARD*3))
 print("ENTRY PASS")
 g.latch.stop()
 g.sounds.silence()
 await create_timer(.4).timeout
 quit()
