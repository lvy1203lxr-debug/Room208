extends SceneTree
func _initialize(): call_deferred("run")
func key(g,code):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=true
 g._input(e)

func start(g):
 g.interact("Riceton",false)
 assert(g.can_question())
 key(g,KEY_G)
 assert(g.pressing and not g.danger)
 key(g,KEY_G)
 assert(g.mode=="walk" and g.danger)

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.player.position=Vector3(1.6,0,4)
 g.interact("入户门",false)
 g.crossing()
 key(g,KEY_G)
 assert(g.caption.contains("传给你"))
 g.daily(2)
 assert(g.caption.contains("隔壁操场"))
 g.finish()
 g.focus="阳台窗"
 key(g,KEY_G)
 g.interact("镜子",false)
 g.interact("蓝色零食箱",false)
 assert(g.notes.size()==3)
 g.checked=true
 g.interact("我 / 周插b",false)
 g.bedtime()
 g.night(44,true)
 g.player.position=Vector3(3.3,0,-2.2)
 await physics_frame
 await physics_frame
 g.interact("Riceton",false)
 key(g,KEY_G)
 key(g,KEY_Q)
 assert(not g.danger)
 start(g)
 for code in [KEY_J,KEY_F9,KEY_B,KEY_L,KEY_K]:
  key(g,code)
  assert(g.mode=="walk" and g.daylight.preview_index<0)
 for i in 120:
  g.advance(.05)
  if i%3==0: await physics_frame
  if g.mode=="dead": break
 assert(g.mode=="dead")
 key(g,KEY_R)
 assert(g.day==2 and g.missing and g.stain.visible and not g.danger and g.mode=="walk")
 start(g)
 g.player.position=Vector3(-2.2,0,2.4)
 g.actors[2].position=Vector3(-2.2,0,.6)
 g.hunt.last_seen=Vector2(-2.2,2.4)
 await physics_frame
 await physics_frame
 for i in 480:
  g.advance(.05)
  if not g.danger: break
  assert(g.actors[2].position.z<1.25)
 assert(g.hunt.result=="timeout")
 g.saves.reload_morning(g)
 start(g)
 g.toggle("卫浴")
 await create_timer(.5).timeout
 # Lead the pursuer all the way from the blue box, around the corner.
 for waypoint in [Vector3(.6,0,.1),Vector3(-2.2,0,.1),Vector3(-2.2,0,2.6)]:
  for i in 200:
   var distance=g.player.position.distance_to(g.actors[2].position)
   if distance<2.55:
    g.player.position=g.player.position.move_toward(waypoint,.105)
   g.advance(.05)
   if i%3==0: await physics_frame
   if g.player.position.distance_to(waypoint)<.01 or not g.danger: break
 for i in 200:
  if not g.danger: break
  g.advance(.05)
  if i%3==0: await physics_frame
 print(g.hunt.result," ",g.actors[2].position," ",g.player.position)
 assert(g.hunt.result=="mirror" and g.morning_findings.has("escape"))
 assert(not g.can_question() and g.notes.back().contains("镜子"))
 print("PURSUIT PASS: response, exploration, refusal, pursuit, retry, closed door and mirror")
 quit()
