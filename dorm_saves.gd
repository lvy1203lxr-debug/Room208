extends RefCounted

# Three independent recent safe points. Loading never starts a new day.
const LABELS=["入住","手动","睡前"]
const WORLD=["minutes","checked","done","received","mood","stock","selected","notes",
 "allies","taught","gift","light_states","auto_doors","routines","pitch","third",
 "active","hold","lines","timer","caption","speaker","offer","share_offer",
 "chat_pair","chat_time","chat_cooldown","neighbor_turn","warned","roll_call",
 "knocks","evening_time","tip","ttl","msg","phone","stride"]
const SOCIAL=["npc_stock","relation","talk_count","last_talk","request_after","gift_after","offered_today"]
var slots=[{}, {}, {}]
var path=""
var write_error=false

func open_file(filename):
 path=filename
 if not FileAccess.file_exists(path): return
 var file=FileAccess.open(path,FileAccess.READ)
 if not file or file.get_line()!="208/060": return
 var data=file.get_var(false)
 if not data is Array or data.size()!=3: return
 for s in data:
  if not s is Dictionary: return
  if s.is_empty(): continue
  if not s.has_all(["game","social","player","actors","doors","loot"]): return
  if not s.game.has_all(WORLD) or not s.social.has_all(SOCIAL): return
 slots=data

func remember(g,index):
 if not g.inside or g.day!=1 or g.mode!="walk" or g.daylight.preview_index>=0: return false
 var s={"game":{},"social":{},"player":g.player.transform,"actors":[],"doors":{},
  "loot":is_instance_valid(g.loot)}
 for key in WORLD: s.game[key]=g.get(key)
 for key in SOCIAL: s.social[key]=g.social.get(key)
 for n in g.actors: s.actors.append(n.transform)
 for id in g.doors: s.doors[id]=g.doors[id].open
 slots[index]=s.duplicate(true)
 if path!="":
  var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
  write_error=true
  if file:
   file.store_line("208/060")
   file.store_var(slots,false)
   file.flush()
   var ok=file.get_error()==OK
   file.close()
   if ok: write_error=DirAccess.rename_absolute(path+".tmp",path)!=OK
 return true

func listing():
 var text="208     /     安全记录                         L 或 Esc 返回\n\n"
 for i in 3:
  var s=slots[i]
  text+="     %d      %s      "%[i+1,LABELS[i]]
  if s.is_empty(): text+="—"
  else:
   var t=int(s.game.minutes)
   text+="第一天    %02d:%02d"%[t/60,t%60]
  text+="\n\n"
 return text+"按数字键读取。随身物品、舍友状态和观察记录一起恢复。"

func restore(g,index):
 if slots[index].is_empty() or g.mode not in ["walk","records","dead"]: return false
 var s=slots[index].duplicate(true)
 for key in WORLD: g.set(key,s.game[key])
 for key in SOCIAL: g.social.set(key,s.social[key])
 g.reset_cycle()
 g.player.transform=s.player
 g.player.velocity=Vector3.ZERO
 for i in g.actors.size():
  var n=g.actors[i]
  n.transform=s.actors[i]
  g.pose(n,0,n.position.y<-.1)
  if g.routines[i].wait>0 and i not in g.hold: g.activity_pose(i)
  n.transform=s.actors[i]
 for id in g.doors:
  var d=g.doors[id]
  if d.has("motion") and d.motion.is_valid(): d.motion.kill()
  d.busy=false
  d.open=s.doors[id]
  if id=="小房间":
   for panel in d.leaf.get_children():
    panel.position.x=panel.get_meta("side")*(.85 if d.open else .275)
  else: d.leaf.position.x=1.14*d.slide if d.open else 0.0
 if s.loot and not is_instance_valid(g.loot): g.make_loot()
 if not s.loot and is_instance_valid(g.loot):
  g.loot.queue_free()
  g.loot=null
 g.lighting()
 return true
