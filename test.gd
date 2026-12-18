extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 g.player.position=Vector3(1.6,0,4)
 g.interact("入户门",false)
 g.crossing()
 assert(g.active=="hello")
 g.advance(1)
 g.crossing()
 assert(g.timer<2.4)
 for i in 2000:
  g.advance(.05)
  if i==1000: g.player.position=Vector3(3.32,0,-1.1)
 print(g.done)
 for id in ["E01","E02","E03","E04"]: assert(g.done.has(id),id)
 for code in [KEY_N,KEY_X,KEY_Q,KEY_F]:
  g.play_event("E03",[2],[])
  g.reply_key(code)
  assert(not g.offer and g.mode=="walk")
 assert(g.snacks==4 and g.received[2][2]==1)
 g.stock=[0,0,0]
 g.gift=false
 g.play_event("E03",[2],[])
 g.reply_key(KEY_F)
 assert(g.snacks==0 and g.offer)
 g.reply_key(KEY_N)
 g.interact("我 / 周插b",false)
 g.bedtime()
 g.night(10,false)
 assert(g.mode=="night" and not g.missing)
 g.danger=true
 g.night(6,false)
 assert(g.mode=="dead")
 var e=InputEventKey.new()
 e.keycode=KEY_R
 e.pressed=true
 g._input(e)
 assert(g.mode=="walk" and g.inside and g.done.size()==5)
 print("DAY PASS")
 await create_timer(.4).timeout
 quit()
