extends SceneTree

func _initialize(): call_deferred("run")
func key(g,k):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 g._input(e)

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.interact("入户门",false)
 g.player.position=Vector3(1.6,0,4)
 g.crossing()
 g.interact("我 / 周插b",false)
 key(g,KEY_E)
 for k in 8: g.night(1,true)
 assert(g.roll_call and g.knocks==3 and not g.warden.visible)
 assert(not g.light_states.values().has(true))
 for k in [KEY_B,KEY_J,KEY_L,KEY_K,KEY_T,KEY_Q,KEY_F9,KEY_V]:
  key(g,k)
  assert(g.mode=="night" and not g.third)
 g.night(.25,false,true)
 assert(g.shade.visible and g.lid.visible and g.shade.size.y<360)
 for k in 45:
  if g.mode=="night": g.night(1,true)
 assert(g.mode=="walk" and g.day==2 and g.missing and not g.actors[0].visible)
 assert(g.morning_check and g.stain.visible)
 assert(g.actors[0].find_children("*","StaticBody3D",true,false)[0].collision_layer==0)
 await physics_frame
 await physics_frame
 for i in range(1,5):
  assert(g.actors[i].basis.y.normalized().dot(Vector3.UP)>.99)
 assert(g.actor_visible_from(1,Vector3(3.4,1.59,-3)))
 for k in 320: g.advance(.05)
 assert(g.checked and not g.morning_check and g.morning_findings.has("door"))
 assert(g.actors[4].position.distance_to(Vector3(1.6,0,4.4))<.5 or g.routines[4].destination=="home")
 var eye=Vector3(1.85,1.59,-2.45)
 assert(g.near_trace(eye,eye.direction_to(g.stain.position)))
 g.interact("我 / 周插b",false)
 g.interact("床脚",false)
 g.interact("小猪子睿",false)
 key(g,KEY_E)
 assert(g.morning_hint().contains("第一昼夜结束") and g.notes.size()==4)
 key(g,KEY_L)
 key(g,KEY_1)
 assert(g.day==1 and not g.checked and not g.missing and g.notes.is_empty())
 assert(g.actors[0].visible and not g.stain.visible and g.light_states["客厅灯"])
 g.interact("入户门",false)
 g.interact("我 / 周插b",false)
 key(g,KEY_E)
 g.night(44,true)
 assert(g.missing and not g.morning_check and g.checked)
 key(g,KEY_L)
 key(g,KEY_1)
 g.interact("周插b",false)
 key(g,KEY_H)
 key(g,KEY_E)
 assert(g.warned)
 g.interact("我 / 周插b",false)
 key(g,KEY_E)
 g.night(44,true)
 assert(g.day==2 and not g.missing and not g.morning_check and not g.stain.visible)
 key(g,KEY_L)
 key(g,KEY_1)
 g.minutes=1319.9
 for k in 405: g.advance(.05)
 assert(g.mode=="late" and g.knocks==3)
 g.player.position=Vector3(1.8,0,-1.6)
 key(g,KEY_E)
 assert(g.mode=="night")
 g.night(30,false)
 assert(g.mode=="dead")
 key(g,KEY_R)
 assert(g.mode=="walk" and g.minutes<1380 and g.day==1 and not g.warned)
 print("CYCLE PASS: bedtime, curfew, restricted controls, two door branches, trace, rescue, late arrival, death and retry")
 g.sounds.silence()
 await create_timer(.45).timeout
 quit()
