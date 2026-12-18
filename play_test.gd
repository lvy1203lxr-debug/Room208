extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.inside=true
 g.set_physics_process(false)
 await physics_frame
 var starts=[]
 for n in g.actors: starts.append(n.position)
 var moved=[false,false,false,false,false]
 var sat=false
 for frame in range(1000):
  g.patrol(.033)
  for i in range(5):
   if g.actors[i].position.distance_to(starts[i])>.7: moved[i]=true
   if g.actors[i].position.y<0: sat=true
 assert(not false in moved and sat)
 g.interact("客厅灯",false)
 assert(g.lamps[0].light_energy==0)
 g.interact("遗落的钥匙扣",false)
 assert(g.loot==null)
 g.interact("小猪子睿",false)
 assert(g.mode=="talk")
 g.interact("小猪子睿",true)
 g.interact("小猪子睿",true)
 assert(g.stock==[2,1,1])
 g.mode="walk"
 var original=g.actors[2].transform
 g.interact("我 / 周插b",false)
 assert(g.mode=="bed")
 g.bedtime()
 g.night(6,false)
 # Let all three overlapping knock playbacks drain before closing the tree.
 await create_timer(1.0).timeout
 g.resume_room()
 assert(g.actors[2].transform.is_equal_approx(original))
 print("PASS routines, sitting, lights, loot, dialogue, inventory, restore")
 quit()
