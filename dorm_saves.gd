extends RefCounted

# Four independent recent safe points. Loading never starts a new day.
const LABELS=["入住","手动","睡前","清晨"]
const WORLD=["minutes","checked","done","received","mood","stock","selected","notes",
 "allies","taught","gift","light_states","auto_doors","routines","pitch","third",
 "active","hold","lines","timer","caption","speaker","offer","share_offer",
 "chat_pair","chat_time","chat_cooldown","neighbor_turn","warned","roll_call",
 "knocks","evening_time","tip","ttl","msg","phone","stride"]
const SOCIAL=["npc_stock","relation","talk_count","last_talk","request_after","gift_after","offered_today"]
var slots=[{}, {}, {}, {}]
var path=""
var write_error=false
var retry={}

func open_profile():
 const CURRENT="user://room208_080.sav"
 if FileAccess.file_exists(CURRENT):
  open_file(CURRENT)
 else:
  open_file("user://room208_060.sav")
  path=CURRENT

func open_file(filename):
 path=filename
 if not FileAccess.file_exists(path): return
 var file=FileAccess.open(path,FileAccess.READ)
 if not file or file.get_line() not in ["208/060","208/080"]: return
 var data=file.get_var(false)
 if not data is Array or data.size() not in [3,4]: return
 for s in data:
  if not s is Dictionary: return
  if s.is_empty(): continue
  if not s.has_all(["game","social","player","actors","doors","loot"]): return
  if not s.game.has_all(WORLD) or not s.social.has_all(SOCIAL): return
 if data.size()==3: data.append({})
 slots=data

func remember(g,index):
 if not g.inside or g.danger or g.mode!="walk" or g.daylight.preview_index>=0: return false
 slots[index]=snapshot(g)
 write_slots()
 return true

func snapshot(g):
 var s={"game":{},"social":{},"player":g.player.transform,"actors":[],"doors":{},
  "loot":is_instance_valid(g.loot)}
 for key in WORLD: s.game[key]=g.get(key)
 for key in SOCIAL: s.social[key]=g.social.get(key)
 for n in g.actors: s.actors.append(n.transform)
 for id in g.doors: s.doors[id]=g.doors[id].open
 s.chapter=g.chapter.state
 s.day=g.day
 s.findings=g.morning_findings
 s.check=g.morning_check
 s.wait=g.morning_wait
 s.door_open=g.entry.position.y>3
 return s.duplicate(true)

func capture_morning(g):
 retry=snapshot(g)

func reload_morning(g):
 if retry.is_empty(): return
 var s=retry.duplicate(true)
 apply_snapshot(g,s)
 g.msg="又回到了脚步声响起之前。"

func write_slots():
 if path!="":
  var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
  write_error=true
  if file:
   file.store_line("208/080")
   file.store_var(slots,false)
   file.flush()
   var ok=file.get_error()==OK
   file.close()
   if ok: write_error=DirAccess.rename_absolute(path+".tmp",path)!=OK

func listing():
 var text="208     /     安全记录                         L 或 Esc 返回\n\n"
 for i in slots.size():
  var s=slots[i]
  text+="     %d      %s      "%[i+1,LABELS[i]]
  if s.is_empty(): text+="—"
  else:
   var t=int(s.game.minutes)
   text+="第 %d 天    %02d:%02d"%[s.get("day",1),t/60,t%60]
  text+="\n\n"
 return text+"按数字键读取。随身物品、舍友状态和观察记录一起恢复。"

func restore(g,index):
 if slots[index].is_empty() or g.mode not in ["walk","records","dead","escaped"]: return false
 apply_snapshot(g,slots[index].duplicate(true))
 retry.clear()
 return true

func apply_snapshot(g,s):
 for key in WORLD: g.set(key,s.game[key])
 for key in SOCIAL: g.social.set(key,s.social[key])
 g.reset_cycle()
 g.chapter=g.Chapter.new()
 # Older slots have no test readings, rescue reports or search events.
 if s.has("chapter"): g.chapter.state.merge(s.chapter,true)
 g.day=s.get("day",1)
 g.missing=0 in g.chapter.state.gone
 g.morning_findings=s.get("findings",{})
 g.morning_check=s.get("check",false)
 g.morning_wait=s.get("wait",0.0)
 if s.get("door_open",false) and g.chapter.state.unlocked: g.entry.position.y=3.2
 g.hide_missing()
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
