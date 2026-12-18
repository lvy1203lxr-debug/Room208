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
 var small_room=false
 var big_room=false
 var autonomous_open=false
 var autonomous_close=false
 var was_open=false
 var moved=[false,false,false,false,false]
 var starts=g.actors.map(func(n): return n.position)
 for i in range(2500):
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
   if j==3:
    if n.position.x<-4.35 and abs(n.position.z)<1.25: small_room=true
    if n.position.x<0 and n.position.z<-1.6: big_room=true
  if g.doors["小房间"].open: autonomous_open=true; was_open=true
  if was_open and not g.doors["小房间"].open: autonomous_close=true
  # Headless movement is simulated faster than real time; allow real door
  # tweens to complete before advancing again.
  if g.doors.values().any(func(d):return d.busy):
   await create_timer(.45).timeout
 assert(not false in moved)
 print("seen ",seen," small ",small_room," big ",big_room," open ",autonomous_open," close ",autonomous_close)
 assert(small_room and big_room and autonomous_open and autonomous_close)
 for kind in ["math","phone","snack","phone_seated","wash"]: assert(seen.has(kind),kind)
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
 print("ROUTINE PASS: distinct activities, independent movement, room visit, automatic doors and activity resume")
 quit()
