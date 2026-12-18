extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.inside=true
 g.player.position=Vector3(1.6,0,4)
 var seen={}
 var home_ticks=[0,0,0,0,0]
 var returns=[false,false,false,false,false]
 var visited=[false,false,false,false,false]
 var opened={}
 var closed={}
 var privacy=false
 Engine.time_scale=6.0
 var moved=[false,false,false,false,false]
 var starts=g.actors.map(func(n): return n.position)
 for i in range(2500):
  g.minutes=minf(1379,g.minutes+.15)
  g.patrol(.05)
  for j in range(5):
   var n=g.actors[j]
   var r=g.routines[j]
   if n.position.distance_to(starts[j])>.7: moved[j]=true
   assert(not g.nav_grid.is_point_solid(g.nav_cell(n.position)) if g.nav_grid!=null else true,"NPC entered static obstacle "+str(j))
   for k in range(j):
    var other=g.actors[k].position
    assert(Vector2(n.position.x-other.x,n.position.z-other.z).length()>.44,"NPC bodies overlapped")
   if r.wait>0:
    seen[r.activity]=true
   if g.life.at_home(r):
    var bed=g.BEDS[j]
    var pos=Vector2(n.position.x,n.position.z)
    assert(pos.distance_to(Vector2(bed.x,bed.z))<1.5)
    assert(pos.distance_to(r.home)<.05)
    home_ticks[j]+=1
    if visited[j]: returns[j]=true
   if r.wait>0 and r.activity in ["visit","wash","toilet"]:
    visited[j]=true
    if r.activity=="visit":
     assert(g.near(j,r.host,1.65))
    if r.activity=="toilet":
     assert(n.position.z>4 and n.position.x<-1.65)
     if not g.doors["厕所"].open: privacy=true
   if n.position.z>3.55 and n.position.x<-1.55:
    assert(r.destination=="toilet" or r.destination=="home")
  assert(g.routines.filter(func(r):return r.destination=="toilet").size()<=1)
  for id in ["大房间","卫浴","厕所"]:
   if g.doors[id].open: opened[id]=true
   elif opened.has(id): closed[id]=true
  # Headless movement is simulated faster than real time; allow real door
  # tweens to complete before advancing again.
  if g.doors.values().any(func(d):return d.busy):
   await create_timer(.45).timeout
 assert(not false in moved)
 print("Home ticks / 2500 ",home_ticks," activities ",seen," doors ",closed," privacy ",privacy," open ",g.auto_doors," returned ",returns)
 for count in home_ticks: assert(count>1250)
 assert(privacy and closed.size()==3 and g.auto_doors.is_empty())
 assert(returns[2] and returns[4])
 for kind in ["math","game","headphones","phone","snack","phone_seated","wash","toilet","visit","rest"]:
  assert(seen.has(kind),kind)
 # Interaction pauses ongoing activity and resumes the same task.
 var r=g.routines[1]
 r.activity="phone"
 r.wait=4.0
 g.activity_pose(1)
 assert(g.activity_props[1]["phone"].visible)
 g.interact("小猪子睿",false)
 assert(g.mode=="talk" and not g.activity_props[1]["phone"].visible)
 g.advance(.5)
 assert(is_equal_approx(r.wait,4.0))
 var key=InputEventKey.new()
 key.pressed=true
 key.keycode=KEY_E
 g._input(key)
 assert(g.mode=="walk")
 g.patrol(.05)
 assert(r.wait<4.0 and r.activity=="phone" and g.activity_props[1]["phone"].visible)
 # A held scripted conversation does not consume a participant's task.
 g.play_event("test_only",[1],[])
 var before=r.wait
 g.patrol(.5)
 assert(r.wait==before)
 g.finish()
 g.patrol(.05)
 assert(r.wait<before)
 print("ROUTINE PASS: bunk occupancy, distinct activities, visits, toilet, automatic doors and activity resume")
 quit()
