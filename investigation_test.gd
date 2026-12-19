extends "res://escape_test.gd"

func plan(i):
 await speak(i)
 key(KEY_G)
 key(KEY_Q)
 assert(g.chapter.state.plans==[i])

func start_watch():
 await aim(Vector3(1.8,0,-1.36),Vector3(.65,1.1,-2.6),"我 / 周插b")
 key(KEY_N)
 g._physics_process(.01)
 assert("看到 H" in g.hud.text)
 key(KEY_E)
 assert(g.mode=="night")

# Replay from the manual slot, including when only the final observer remains.
func compare_signal(i):
 key(KEY_K)
 for remind in [true,false]:
  await start_watch()
  var start=g.watch.events[0].at
  g.night(6.5+start-1,true)
  assert("等他起身" in g.hud.text)
  key(KEY_H)
  assert(g.watch.signaled_person<0)
  g.night(1.2,true)
  assert("H  现在敲床" in g.hud.text and g.PEOPLE[i] in g.hud.text)
  if remind:
   key(KEY_H)
   assert(g.watch.signaled_person==i)
   for frame in 150:
    g.night(1.0/60,true)
    assert("已敲床" in g.hud.text)
   assert(not g.watch.can_signal())
  else:
   g.night(2.4,true)
   assert("来不及" in g.hud.text)
   key(KEY_H)
   assert(g.watch.signaled_person<0)
  g.night(40,true)
  assert(g.mode=="walk" and g.actors[i].visible==remind)
  if remind:
   assert("早上他还在" in g.msg and i not in g.chapter.state.gone)
   key(KEY_L)
   key(KEY_2)
   assert(g.chapter.state.plans==[i])
  else:
   assert(i in g.chapter.state.gone)
 print("observer ",i," early / timely / late H checked")

func record_clue(i):
 if i==1:
  await aim(Vector3(3.92,0,-2.95),Vector3(5.72,1.7,-3.12),"小猪子睿 / Riceton")
 else:
  await aim(Vector3(3.85,0,-.65),Vector3(5.72,1.1,-.65),"alanfucker / nk喷人王")
 key(KEY_E)
 key(KEY_J)
 g._physics_process(.01)
 assert(g.chapter.CLUES[i] in g.hud.text)
 key(KEY_J)

func run():
 await start_fresh()
 await aim(Vector3(1.8,0,-1.36),Vector3(.65,1.1,-2.6),"我 / 周插b")
 key(KEY_E)
 key(KEY_E)
 g.night(30,false)
 assert(g.mode=="dead")
 key(KEY_R)
 assert(g.day==1 and g.mode=="walk")
 await sleep_at_bunk()
 await recover_box(2)
 await speak(1)
 key(KEY_G)
 key(KEY_H)
 key(KEY_Q)
 assert(g.chapter.state.plans.is_empty())
 await sleep_at_bunk()
 assert(g.day==3 and g.chapter.state.gone==[0])
 await plan(1)
 # During crying, speaking and tapping are two different actions.
 await start_watch()
 g.night(32.7,true)
 assert(g.watch.can_signal() and "C 轻声安慰" in g.hud.text)
 key(KEY_C)
 assert(g.watch.voice>0 and g.watch.signaled_person<0)
 g.night(4,true)
 assert(g.mode=="dead")
 key(KEY_R)
 assert(g.day==3 and g.chapter.state.plans==[1])
 # Both peeks start eight seconds after lights out on the same planned night.
 for duration in [10.0,.5]:
  await start_watch()
  g.night(14.5,true)
  g.night(duration,false,true)
  if duration>1:
   assert(g.mode=="dead")
   key(KEY_R)
  else:
   assert(g.mode=="night" and "微睁中" in g.hud.text)
   g.night(40,true)
   assert(g.mode=="walk" and g.day==4)
   key(KEY_L)
   key(KEY_3)
  assert(g.day==3 and g.chapter.state.plans==[1])
 await compare_signal(1)
 await record_clue(1)
 await plan(3)
 await compare_signal(3)
 await record_clue(3)
 await collect_tools()
 await plan(4)
 await compare_signal(4)
 await record_clue(4)
 assert(g.day==6 and g.chapter.state.gone==[0,1,3,4])
 await exit_dorm()
 g.latch.stop()
 g.sounds.silence()
 await create_timer(.5).timeout
 print("INVESTIGATION PASS: R, peeks, H, three notes, cabinet reload and day six escape")
 quit()
