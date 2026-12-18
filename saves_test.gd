extends SceneTree
const PATH="res://.godot/room208_test_060.sav"
func _initialize(): call_deferred("run")

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 if "--read" not in OS.get_cmdline_user_args():
  g.saves.path=PATH
  g.interact("入户门",false)
  g.player.position=Vector3(1.6,0,4)
  g.crossing()
  g.advance(1.2)
  g.interact("大房间",false)
  g.interact("小房间",false)
  g.interact("小猪子睿",true)
  g.interact("遗落的钥匙扣",false)
  g.interact("客厅灯",false)
  g.interact("入户门",false)
  await create_timer(.45).timeout
  g.warned=true
  assert(g.saves.remember(g,1) and not g.saves.write_error)
  g.interact("我 / 周插b",false)
  g.bedtime()
  g.night(44,true)
  assert(not g.saves.remember(g,1))
  if "--write" in OS.get_cmdline_user_args():
   g.sounds.silence()
   g.latch.stop()
   await create_timer(.12).timeout
   print("WRITE PASS")
   quit()
   return
 g.saves=load("res://dorm_saves.gd").new()
 g.saves.open_file(PATH)
 assert(g.saves.listing().contains("16:33"))
 assert(g.saves.restore(g,1))
 assert(g.inside and g.checked and g.warned and not g.opened and g.entry.position.y==0)
 assert(g.day==1 and g.mode=="walk" and is_equal_approx(g.minutes,993.6))
 assert(g.stock==[2,1,1] and g.social.npc_stock[1][2]==7 and g.social.relation[1]==1)
 assert(g.active=="hello" and g.hold.has(4) and g.done.size()==1)
 assert(not g.light_states["客厅灯"] and g.notes.size()==1 and g.loot==null)
 assert(g.doors["大房间"].open and g.doors["小房间"].open)
 g.interact("小猪子睿",true)
 assert(g.stock==[2,1,1])
 assert(g.saves.restore(g,0))
 await physics_frame
 await physics_frame
 assert(g.stock==[2,1,2] and g.notes.is_empty() and is_instance_valid(g.loot))
 assert(not g.doors["小房间"].open and not g.checked and not g.warned)
 assert(g.light_states["客厅灯"] and g.social.relation[1]==0)
 assert(g.player.test_move(g.player.transform,Vector3.BACK*2))
 assert(g.saves.restore(g,2))
 assert(g.notes.size()==1 and g.stock==[2,1,1])
 print("SAVES PASS: disk slots, closed entry, scheduler, cooldown, props, stock, diary, doors, lights and warning")
 g.sounds.silence()
 g.latch.stop()
 await create_timer(.12).timeout
 quit()
