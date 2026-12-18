extends SceneTree

func _initialize(): call_deferred("run")

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.player.position=Vector3(1.6,0,4)
 g.interact("入户门",false)
 g.crossing()
 Engine.time_scale=6
 var home=[0,0,0,0,0]
 var at_bunk=[{}, {}, {}, {}, {}]
 var visitors={}
 var exchanges=0
 var replies=0
 var before=""
 var was_chatting=false
 var inventory=g.social.npc_stock.duplicate(true)
 var stock=g.stock.duplicate()
 # Exercise the normal clock, opening, offers, conversations and late evening.
 for k in 7800:
  if k==30*60: g.player.position=Vector3(2.8,0,-.5)
  if k==50*60: g.player.position=Vector3(3.32,0,-1.1)
  g.advance(1.0/60)
  if g.doors.values().any(func(d):return d.busy):
   await create_timer(.45).timeout
  for i in 5:
   var r=g.routines[i]
   if g.life.at_home(r):
    home[i]+=1
    at_bunk[i][r.activity]=true
   if r.activity=="visit" and r.wait>0:
    visitors[i]=r.host
  if not g.chat_pair.is_empty():
   assert(g.active=="" and not g.offer and g.share_offer.is_empty())
   var pair=g.chat_pair
   assert(g.near(pair[0],pair[1],1.65))
   if not was_chatting:
    exchanges+=1
    before=g.ambient_text()
    assert(before.begins_with(g.PEOPLE[pair[0]]))
    var remaining=g.chat_time
    g.mode="bag"
    g.advance(3)
    assert(g.chat_time==remaining)
    g.mode="walk"
   elif before!="" and before!=g.ambient_text():
    assert(g.ambient_text().begins_with(g.PEOPLE[pair[1]]))
    replies+=1
    before=""
  was_chatting=not g.chat_pair.is_empty()
 print("Home ticks / 7800 ",home," visitors ",visitors," chats ",exchanges," replies ",replies)
 for i in 5:
  assert(home[i]>3900,g.PEOPLE[i])
  assert(at_bunk[i].has(["math","game","snack","headphones","phone"][i]))
 assert(visitors.get(4)==0 and visitors.get(1)==2)
 assert(exchanges>=2 and replies>=2)
 assert(g.minutes==1380 and g.mode=="late" and g.chat_pair.is_empty())
 for id in ["hello","E01","E02","E03","E04"]: assert(g.done.has(id),id)
 assert(g.done.size()==5 and g.stock==stock and g.social.npc_stock==inventory)
 assert(g.notes.is_empty() and g.allies.is_empty())
 print("LIFE PASS: full afternoon, personality, voluntary visits, local replies, no story or inventory side effects")
 g.sounds.silence()
 g.latch.stop()
 await create_timer(.12).timeout
 quit()
