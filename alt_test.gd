extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 g.interact("入户门",false)
 g.player.position=Vector3(1.6,0,4)
 g.crossing()
 g.player.position=Vector3(3.4,0,-2.35)
 for i in 200:
  g.advance(.05)
  if g.offer: break
 assert(g.offer and not g.done.has("E01"))
 g.player.position=Vector3(2,0,3)
 g.advance(.05)
 assert(g.mood==["leave"])
 g.interact("我 / 周插b",false)
 g.bedtime()
 assert(g.mode=="night" and g.needs_morning_check(true))
 print("ALT PASS")
 await create_timer(.4).timeout
 quit()
