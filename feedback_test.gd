extends "res://escape_test.gd"

func hold_eyes(closed):
 var button=InputEventMouseButton.new()
 button.button_index=MOUSE_BUTTON_RIGHT
 button.pressed=closed
 Input.parse_input_event(button)
 Input.flush_buffered_events()
 assert(Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)==closed)

func begin_night():
 await aim(Vector3(1.8,0,-1.36),Vector3(.65,1.1,-2.6),"我 / 周插b")
 key(KEY_N if g.day>1 else KEY_E)
 key(KEY_E)
 assert(g.mode=="night")
 hold_eyes(true)

func quiet_night():
 var day=g.day
 await begin_night()
 var gap=0
 var longest=0
 for frame in 450:
  g._physics_process(.1)
  if g.mode!="night": break
  if g.watch.time<0: continue
  assert("闭眼中" in g.hud.text and g.shade.visible)
  gap=gap+1 if g.hud.text.ends_with("\n\n") else 0
  longest=maxi(longest,gap)
 hold_eyes(false)
 print("night ",day," longest caption gap ",longest*.1,"s")
 assert(longest<=30 and g.mode=="walk" and g.day==day+1)

func run():
 await start_fresh()
 assert(root.title.begins_with(ProjectSettings.get_setting("application/config/name")))
 # No investigation or chapter prerequisite for taking the keychain.
 var sink=Vector3(4.13,0,3.35)
 await aim(sink,Vector3(4.13,.99,4.32),"遗落的钥匙扣")
 await aim(sink,Vector3(4.45,.86,4.4),"洗手台")
 await aim(sink,Vector3(4.13,1.23,4.32),"遗落的钥匙扣")
 assert("E 拾取钥匙扣" in g.hud.text)
 key(KEY_E)
 assert(g.loot==null)
 key(KEY_L)
 key(KEY_1)
 assert(is_instance_valid(g.loot) and g.day==1)
 await begin_night()
 key(KEY_C)
 assert(g.watch.voice==0)
 for frame in 315: g._physics_process(.1)
 assert(g.watch.crying() and "轻声安慰" in g.hud.text)
 key(KEY_C)
 assert(g.watch.voice>0 and g.mode=="night")
 for frame in 40:
  g._physics_process(.1)
  if g.mode=="dead": break
 hold_eyes(false)
 assert(g.mode=="dead")
 key(KEY_R)
 assert(g.mode=="walk" and g.day==1 and not g.missing)
 await quiet_night()
 assert(g.missing)
 await entry()
 await speak(3)
 key(KEY_Q)
 while g.day<6: await quiet_night()
 var pos=g.player.position
 var blocked=Vector3(.6,1.59,-4.65)
 assert(not g.near_trace(blocked,blocked.direction_to(g.stain.position)))
 await aim(pos,Vector3(.65,.65,-2.05),"我 / 周插b")
 key(KEY_E)
 key(KEY_E)
 assert(not g.morning_findings.has("trace") and "右边床柱" in g.morning_hint())
 await aim(pos,Vector3(.65,0,-2.03),"床脚")
 key(KEY_E)
 assert(g.chapter.can_open_box(g))
 var count=g.notes.size()
 key(KEY_E)
 assert(g.notes.size()==count)
 key(KEY_K)
 await begin_night()
 hold_eyes(false)
 for frame in 250:
  g._physics_process(.1)
  if g.mode=="dead": break
 assert(g.mode=="dead")
 key(KEY_L)
 key(KEY_4)
 assert(g.mode=="walk" and g.day==6 and not g.morning_findings.has("trace"))
 key(KEY_L)
 key(KEY_2)
 assert(g.chapter.can_open_box(g) and g.notes.size()==count)
 g.sounds.silence()
 await create_timer(.5).timeout
 print("FEEDBACK PASS: pickup, closed eyes, C, R, day 6 trace, L and journal rollback")
 quit()
