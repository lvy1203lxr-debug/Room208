extends SceneTree
func _initialize(): call_deferred("run")
func total(g):
 var count=g.snacks
 for inventory in g.social.npc_stock:
  for amount in inventory: count+=amount
 return count
func key(g,code):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=true
 g._input(e)
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await physics_frame
 await physics_frame
 g.inside=true
 var initial=total(g)
 assert(g.stock==[2,1,2])
 assert(g.social.npc_stock[1].reduce(func(a,b):return a+b,0)>g.social.npc_stock[2].reduce(func(a,b):return a+b,0))
 # Normal dialogue choices and exchange; no alliances/rules automatically awarded.
 g.interact("小猪子睿",false)
 assert(g.mode=="talk")
 var previous=g.msg
 key(g,KEY_C)
 key(g,KEY_C)
 assert(g.msg!=previous)
 key(g,KEY_3)
 key(g,KEY_F)
 assert(g.stock[2]==1 and g.social.npc_stock[1][2]==7 and g.social.relation[1]==1)
 assert(g.allies.is_empty() and g.notes.is_empty())
 key(g,KEY_F)
 assert(g.stock[2]==1)
 key(g,KEY_R)
 assert(g.stock[2]==2 and g.social.npc_stock[1][2]==6)
 key(g,KEY_R)
 assert(g.stock[2]==2 and total(g)==initial)
 key(g,KEY_E)
 assert(g.mode=="walk")
 # Riceton declines before trust. Other roommates may have no requested item.
 g.interact("Riceton",false)
 key(g,KEY_R)
 assert(g.stock[2]==2)
 key(g,KEY_Q)
 g.interact("alanfucker",false)
 key(g,KEY_2)
 key(g,KEY_R)
 assert(g.stock[1]==1)
 key(g,KEY_E)
 # Close seated character can be selected despite horizontal aim.
 g.actors[1].position=Vector3(2.25,-.36,0)
 g.player.position=Vector3(2.25,0,1.5)
 await physics_frame
 await physics_frame
 var eye=g.player.position+Vector3.UP*1.59
 assert(g.nearby_npc_focus(eye,Vector3.FORWARD)=="小猪子睿")
 # Closed door prevents interaction even when an NPC is just behind it.
 g.actors[3].position=Vector3(-2.1,0,-2.2)
 g.player.position=Vector3(-2.1,0,.2)
 await physics_frame
 await physics_frame
 assert(not g.actor_in_reach(3,3.0))
 # Optional unsolicited share: no automatic gain, accepted exactly once.
 g.player.position=Vector3(2.25,0,1.5)
 g.minutes=1100
 g.done={"E01":true,"E02":true,"E03":true,"E04":true,"hello":true}
 g.routines[1].wait=4.0
 g.timer=0
 await physics_frame
 g.daily(0)
 assert(not g.share_offer.is_empty() and g.ambient_text().contains("Y"))
 assert(total(g)==initial and g.stock[2]==2)
 key(g,KEY_Y)
 assert(g.share_offer.is_empty() and g.stock[2]==3 and total(g)==initial)
 key(g,KEY_Y)
 assert(g.stock[2]==3)
 # Declining/letting an offer expire conserves supplies too.
 g.social.offered_today=false
 g.maybe_share()
 assert(not g.share_offer.is_empty())
 key(g,KEY_N)
 assert(g.share_offer.is_empty() and total(g)==initial)
 g.social.offered_today=false
 g.maybe_share()
 assert(not g.share_offer.is_empty())
 g.player.position=Vector3(5,0,3.8)
 g.daily(0)
 assert(g.share_offer.is_empty() and total(g)==initial)
 print("SOCIAL PASS: talk keys, finite bidirectional inventories, spam cooldown, refusal, seated targeting, wall occlusion, optional sharing, no automatic rules")
 quit()
