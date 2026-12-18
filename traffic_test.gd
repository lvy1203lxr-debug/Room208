extends SceneTree

func _initialize(): call_deferred("run")

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.inside=true
 Engine.time_scale=5
 g.build_npc_grid()
 for pos in [Vector3(1.24,0,1.6),Vector3(-1.85,0,-2.85)]:
  assert(g.nav_grid.is_point_solid(g.nav_cell(pos)))
 for i in 5:
  var r=g.routines[i]
  g.actors[i].position=Vector3(r.home.x,0,r.home.y)
  g.life.arrive(i,r,g.minutes)
  r.wait=200.0
  g.activity_pose(i)
 await physics_frame
 await physics_frame
 # Actual player capsule can travel from the entry to the window between bunks.
 var player=g.player
 player.position=Vector3(2.9,0,4)
 assert(not player.test_move(player.transform,Vector3.FORWARD*7.5))
 player.move_and_collide(Vector3.FORWARD*7.5)
 assert(player.position.z<-3.4)
 # A player staying at a home point does not stall the return in the aisle.
 var r=g.routines[1]
 var n=g.actors[1]
 n.position=Vector3(2.8,0,0)
 player.position=Vector3(r.home.x,0,r.home.y)
 r.wait=0
 for k in 160:
  g.patrol(.05)
  assert(n.position.distance_to(player.position)>.6)
 assert(g.life.at_home(r) and r.target!=r.home and r.home.distance_to(r.target)<.9)
 # Do not start a trip into a toilet already occupied by the player.
 player.position=Vector3(-2.6,0,4.4)
 var guest=g.routines[2]
 guest.step=3
 guest.wait=.01
 g.patrol(.05)
 assert(guest.destination=="home")
 # An unavailable optional destination must release its reservation.
 g.life.travel(guest,"wash",g.Life.SINK)
 player.position=Vector3(4.4,0,3.6)
 for k in 100: g.patrol(.05)
 assert(g.life.at_home(guest))
 # Meet in a narrow doorway. Back out for the moving player. Keep a
 # manually opened door open and resume the route after the player passes.
 var door=g.doors["小房间"]
 g.interact("小房间",false)
 await create_timer(.5).timeout
 assert(door.open and not door.busy)
 n.position=Vector3(-4,0,0)
 r.wait=0
 g.life.go_home(r)
 player.position=Vector3(-3.4,0,0)
 player.velocity=Vector3.LEFT*2.1
 for k in 45:
  g.patrol(.05)
  assert(n.position.distance_to(player.position)>.55)
 assert(n.position.x< -4.5)
 player.position=Vector3(1.6,0,4)
 player.velocity=Vector3.ZERO
 for k in 400: g.patrol(.05)
 assert(g.life.at_home(r) and r.target==r.home)
 assert(door.open and not g.auto_doors.has("小房间"))
 print("TRAFFIC PASS: capsule passage, occupied bunk, cancelled trips, doorway yield, manual door, recovery")
 quit()
