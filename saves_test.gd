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
  assert(g.saves.slots[3].day==2 and g.saves.slots[1].day==1)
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
 assert(g.saves.restore(g,3))
 assert(g.day==2 and not g.missing)
 # V0.8.2 slots can already have a partially solved panel.
 var old_panel=g.saves.slots[3].duplicate(true)
 old_panel.chapter={"gone":[0,1,3,4],"plans":[],"box":true,"cabinet":true,
  "window":true,"armed":true,"sequence":2,"unlocked":false,"evidence":[1,3,4]}
 old_panel.game.light_states={"大房间灯":false,"小房间灯":false,"卫浴灯":true,"客厅灯":true}
 g.saves.apply_snapshot(g,old_panel)
 assert(g.chapter.state.tested.is_empty() and g.chapter.state.sequence==2)
 assert(g.chapter.state.search.is_empty() and g.chapter.conclusions()==3)
 g.interact("卫浴灯",false)
 g.interact("客厅灯",false)
 assert(g.chapter.state.unlocked)
 # Read a three-slot archive without any of the new chapter fields.
 var legacy=g.saves.slots.slice(0,3).duplicate(true)
 for s in legacy:
  for field in ["chapter","day","findings","check","wait","door_open"]: s.erase(field)
 var old_path="res://.godot/legacy_slots.sav"
 var file=FileAccess.open(old_path,FileAccess.WRITE)
 file.store_line("208/060")
 file.store_var(legacy,false)
 file.close()
 g.saves=load("res://dorm_saves.gd").new()
 g.saves.open_file(old_path)
 assert(g.saves.slots.size()==4 and g.saves.slots[3].is_empty())
 assert(g.saves.restore(g,1) and g.chapter.state.gone.is_empty())
 assert(g.day==1 and g.stock==[2,1,1] and g.warned)
 print("SAVES PASS: disk slots, closed entry, scheduler, cooldown, props, stock, diary, doors, lights and warning")
 g.sounds.silence()
 g.latch.stop()
 await create_timer(.12).timeout
 quit()
