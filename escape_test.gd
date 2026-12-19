extends SceneTree

var g
func _initialize(): call_deferred("run")

func key(code):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=code
 g._input(e)

# Position at an interaction, then exercise the game's own camera, ray, keys
# and collision. No direct writes to plot state or the lock sequence.
func aim(from,target,id):
 g.player.position=from
 var dir=(from+Vector3.UP*1.59).direction_to(target)
 g.player.rotation.y=atan2(-dir.x,-dir.z)
 g.pitch=asin(dir.y)
 await physics_frame
 await physics_frame
 g._physics_process(.001)
 if g.focus!=id:
  print("Expected ",id," got ",g.focus," at ",from)
  quit(1)
  return

func speak(i):
 var p=g.actors[i].position
 await aim(Vector3(3.45,0,p.z),p+Vector3.UP,g.PEOPLE[i])
 key(KEY_E)
 assert(g.mode=="talk")

func sleep_at_bunk():
 await aim(Vector3(1.8,0,-1.36),Vector3(.65,1.1,-2.6),"我 / 周插b")
 key(KEY_N if g.day>1 else KEY_E)
 assert(g.mode=="bed")
 key(KEY_E)
 assert(g.mode=="night")
 for i in 440:
  if g.mode=="night": g.night(.1,true)
 assert(g.mode=="walk")

func flip(id):
 var panel=g.light_switches[id].get_parent()
 var p=panel.position+panel.basis.z*.8
 await aim(Vector3(p.x,0,p.z),panel.to_global(Vector3(0,.29,.1)),id)
 assert("E 关闭"+id in g.hud.text)
 var back=panel.position-panel.basis.z*.8
 assert(g.nearby_switch(back,panel.basis.z)=="")
 await aim(Vector3(p.x,0,p.z),panel.position,id)
 key(KEY_E)

func entry():
 await aim(Vector3(1.59,0,4),Vector3(1.59,1.32,5),"入户门")
 key(KEY_E)

func start_fresh():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.saves.path=""
 g.saves.slots=[{},{},{},{}]
 await aim(Vector3(1.59,0,6.7),Vector3(1.59,1.4,5),"入户门")
 key(KEY_E)
 await physics_frame
 g.player.move_and_collide(Vector3.FORWARD*2.6)
 g.crossing()
 assert(g.inside)

func recover_box(witness=3):
 assert(g.day==2 and g.missing)
 for i in 105: g.advance(.05)
 var wake_pos=g.player.position
 await aim(wake_pos,Vector3(.65,.65,-2.05),"我 / 周插b")
 assert("E 查看下铺" in g.hud.text)
 key(KEY_E)
 assert(g.morning_findings.has("bed") and not g.morning_findings.has("trace"))
 await aim(wake_pos,Vector3(1.15,0,-2.02),"床脚")
 assert("右边床柱" in g.hud.text and "E 查看地板" in g.hud.text)
 key(KEY_E)
 assert("舍友" in g.morning_hint())
 await speak(witness)
 key(KEY_Q)
 if not g.checked:
  assert("门把手" in g.morning_hint())
  await entry()
 assert(g.entry.position.y==0 and "蓝箱子" in g.morning_hint())
 key(KEY_N)
 assert(g.mode=="walk")
 await aim(Vector3(3.4,0,-3.65),Vector3(4.69,.32,-3.69),"蓝色零食箱")
 assert("G 打开箱盖" in g.hud.text)
 key(KEY_G)
 assert(g.chapter.state.box and g.danger)
 # The stolen clue cannot be carried back through a failed attempt.
 for i in 120:
  g.advance(.05)
  if i%3==0: await physics_frame
  if g.mode=="dead": break
 assert(g.mode=="dead")
 key(KEY_R)
 assert(g.day==2 and not g.chapter.state.box and g.missing)
 await aim(Vector3(3.4,0,-3.65),Vector3(4.69,.32,-3.69),"蓝色零食箱")
 key(KEY_G)
 g.player.position=Vector3(1.5,0,3.9)
 for i in 150: g.advance(.05)
 assert(not g.danger and g.mode=="walk")

func collect_tools():
 await aim(Vector3(-2,0,-.32),Vector3(-2,1.3,-1.36),"大房间")
 key(KEY_E)
 await create_timer(.5).timeout
 assert(g.doors["大房间"].open)
 await aim(Vector3(-4,0,-2.59),Vector3(-5.1,1.25,-2.59),"Riceton的衣柜")
 key(KEY_E)
 assert("翘起" in g.msg)
 key(KEY_G)
 assert(g.chapter.state.cabinet)
 key(KEY_K)
 key(KEY_L)
 key(KEY_2)
 await aim(Vector3(-4,0,-2.59),Vector3(-5.1,1.25,-2.59),"Riceton的衣柜")
 assert("已搜过" in g.hud.text and "G 检查" not in g.hud.text)
 key(KEY_E)
 assert("已经翻过" in g.msg)
 var sink_pos=Vector3(4.13,0,3.35)
 await aim(sink_pos,Vector3(4.45,.86,4.4),"洗手台")
 key(KEY_E)
 assert(is_instance_valid(g.loot) and "橙色挂件" in g.msg)
 await aim(sink_pos,Vector3(4.13,.99,4.32),"遗落的钥匙扣")
 for i in 45: g._physics_process(.1)
 assert("E 拾取钥匙扣" in g.hud.text)
 key(KEY_E)
 key(KEY_B)
 g._physics_process(.01)
 assert(g.loot==null and "已收好" in g.hud.text)
 key(KEY_B)

func toggle_panel(id):
 var panel=g.light_switches[id].get_parent()
 var p=panel.position+panel.basis.z*.8
 await aim(Vector3(p.x,0,p.z),panel.position,id)
 key(KEY_E)

func inspect_lock():
 await aim(Vector3(1.59,0,4),Vector3(1.59,1.32,5),"入户门")
 key(KEY_G)
 assert(g.chapter.state.panel)

func exit_dorm():
 await aim(Vector3(3.25,0,-3.5),Vector3(3.25,1.5,-5),"阳台窗")
 key(KEY_E)
 assert(g.mode=="window")
 key(KEY_Q)
 if g.chapter.state.tested.is_empty():
  await entry()
  assert(not g.chapter.state.armed)
  await inspect_lock()
  await toggle_panel("客厅灯")
  await inspect_lock()
  assert("客厅灯" in g.chapter.state.tested)
 await entry()
 assert("E 用钥匙扣" in g.hud.text)
 assert(g.chapter.state.armed and g.entry.position.y==0)
 await flip("客厅灯")
 assert("继电器" in g.msg)
 assert(g.chapter.state.sequence==0 and not false in g.light_states.values())
 await flip("大房间灯")
 await entry()
 assert("E 重置" in g.hud.text and g.chapter.state.sequence==0)
 await flip("大房间灯")
 key(KEY_K)
 await flip("小房间灯")
 key(KEY_L)
 key(KEY_2)
 assert(g.chapter.state.sequence==1 and g.chapter.alone())
 assert(g.lock_lights.filter(func(light): return light.visible).size()==3)
 for id in ["小房间灯","卫浴灯","客厅灯"]: await flip(id)
 assert(g.chapter.state.unlocked and g.entry.position.y==0)
 await entry()
 assert("E 推开入户门" in g.hud.text)
 assert(g.mode=="walk" and g.entry.position.y>3)
 await physics_frame
 await physics_frame
 g.player.move_and_collide(Vector3.BACK*1.8)
 g._physics_process(.016)
 assert(g.mode=="escaped" and g.player.position.z>5.36)

func run():
 await start_fresh()
 await sleep_at_bunk()
 await recover_box()
 for i in [3,4]:
  await speak(i)
  key(KEY_G)
  key(KEY_Q)
 assert(g.chapter.state.plans.size()==2)
 await sleep_at_bunk()
 assert(g.day==3 and g.chapter.state.gone==[0,3,4])
 assert(not g.actors[3].visible and not g.actors[4].visible)
 await aim(Vector3(3.85,0,-.65),Vector3(5.72,1.1,-.65),"alanfucker / nk喷人王")
 key(KEY_E)
 key(KEY_E)
 assert(g.chapter.state.evidence.size()==2)
 await speak(1)
 key(KEY_G)
 key(KEY_Q)
 assert(g.chapter.state.plans.is_empty())
 await collect_tools()
 await speak(1)
 key(KEY_G)
 key(KEY_H)
 key(KEY_Q)
 await sleep_at_bunk()
 assert(g.day==4 and g.chapter.survivors()==[1])
 await speak(1)
 key(KEY_G)
 key(KEY_Q)
 await sleep_at_bunk()
 assert(g.chapter.alone() and g.day==5)
 await entry()
 assert(not g.chapter.state.armed)
 await aim(Vector3(3.92,0,-2.95),Vector3(5.72,1.7,-3.12),"小猪子睿 / Riceton")
 key(KEY_E)
 await exit_dorm()
 key(KEY_L)
 key(KEY_3)
 assert(g.day==4 and g.chapter.survivors()==[1] and g.actors[1].visible)
 assert(not g.chapter.state.unlocked and g.entry.position.y==0 and not g.remains.visible)
 g.climb()
 key(KEY_E)
 g.night(30,false)
 assert(g.mode=="dead")
 key(KEY_R)
 assert(g.day==4 and g.chapter.state.plans==[1] and g.mode=="walk")
 await create_timer(.5).timeout
 print("ESCAPE PASS: physical entry, clues, twin loss, prevention, last night, lock, threshold, rollback")
 quit()
