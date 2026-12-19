extends RefCounted

# All mutable chapter state travels with a safe snapshot. No calendar kills.
var state={
 "gone":[], "plans":[], "box":false, "cabinet":false,
 "window":false, "armed":false, "sequence":0, "unlocked":false, "evidence":[]
}
const ORDER=["大房间灯","小房间灯","卫浴灯","客厅灯"]
const LEADS={
 1:"小猪子睿   他一哭就喊我。上回喊到一半，灯灭了。我想问问他看见了什么。",
 3:"alanfucker   门上那块玻璃能反光。今晚我只看一眼，看清第一盏灭的是哪间。",
 4:"nk喷人王   我了，我听见他报房间名了。他要是再喊我，我就接一句，听他往下报。"
}
const LAST={
 1:"就差最后一下了。他哭成那样，我总不能一直装睡吧？你别下来，我跟他说。",
 3:"我知道他会看回来。可窗上那排倒影只有我这张床看得到。你听着，别跟着看。",
 4:"叫你名字你也别答。让我来，以前他犯浑，我说两句他就能听进去。"
}
const CLUES={
 1:"子睿的上铺  /  掌机背面用铅笔写着「客厅最后」。",
 3:"耳机线下的演算纸  /  「第一声，大房间。」旁边画了四个方框。",
 4:"球鞋旁的草稿  /  「小房间一灭，紧跟着就是卫浴。」"
}

func survivors():
 return [1,3,4].filter(func(i): return i not in state.gone)

func alone():
 return state.gone.size()==4

func ready_for_last(g):
 return state.cabinet and not is_instance_valid(g.loot)

func can_plan(g,i):
 return state.box and i in survivors() and (survivors().size()>1 or ready_for_last(g))

func discuss(g,i,stop):
 if not can_plan(g,i): return
 if stop:
  state.plans.erase(i)
  g.msg=g.PEOPLE[i]+"   行，今晚不试了。你也别出声。"
 elif i not in state.plans and state.plans.size()>=maxi(1,survivors().size()-1):
  g.msg="已经有人守夜了。得留个人明早核对结果。"
 else:
  if i not in state.plans: state.plans.append(i)
  g.msg=LEADS[i]
  if survivors().size()==1:
   var trust="上回你分我吃的，我记得。" if g.social.relation[i]>0 else ""
   g.msg=g.PEOPLE[i]+"   "+trust+LAST[i]

func after_night(g,losses,signaled):
 state.plans.clear()
 for i in losses:
  if i not in state.gone: state.gone.append(i)
 if losses.is_empty():
  g.msg="天亮了。挨张床数过去，跟昨晚一样。"
 else:
  g.msg="晨光照在空床上。"+g.PEOPLE[losses.back()]+" 没有回来。"
  for i in losses: g.notes.append("第 %d 天  /  %s 的床空了。"%[g.day,g.PEOPLE[i]])
  if alone(): g.msg="只有两个人的呼吸声。Riceton 背对着我，一直看着阳台窗。"
 if signaled>=0 and signaled not in state.gone:
  g.msg="昨晚敲床后，"+g.PEOPLE[signaled]+" 没再起身。早上他还在。"
  if not losses.is_empty(): g.msg+="  "+g.PEOPLE[losses.back()]+" 的床却空了。"

func riceton():
 return ["","我昨晚睡得挺死的。怎么了？","有个人一直在叫我。醒了就想不起来是谁。",
  "我记得你们说过，熄灯以后别看。可我明明睡着了。",
  "你昨晚也听到了吧。最后关灯的人……是你。"][state.gone.size()]

func examine_bunk(g,id):
 for i in state.gone:
  if i!=0 and g.PEOPLE[i] in id:
   if i not in state.evidence:
    state.evidence.append(i)
    g.note(CLUES[i])
    return
 g.msg="被子还是昨晚的样子。"

func can_open_box(g):
 return g.morning_findings.has_all(["door","bed","talk","trace"])

func investigate(g):
 if not g.missing: return
 if g.focus=="蓝色零食箱" and not state.box:
  if not can_open_box(g):
   g.msg=g.morning_hint()
   return
  var caught=not g.morning_findings.has("escape") and g.actor_in_reach(2,3.2)
  if caught: g.start_theft_hunt()
  state.box=true
  g.note("箱盖夹层  /  半张检修单写着「四路断电，门锁释放」。背面是几个床号。")
  if caught: g.msg="Riceton    谁让你翻我箱子的？"
 elif g.focus=="Riceton的衣柜" and state.box and not state.cabinet:
  var caught=g.actor_in_reach(2,3.2)
  if caught: g.start_theft_hunt()
  state.cabinet=true
  g.note("衣柜内衬  /  另一半检修单和铜片。铜片能装进洗手台的钥匙扣。")
  if caught: g.msg="Riceton    把铜片放回去。"

func door_prompt(g):
 if state.unlocked: return "走出 208" if g.entry.position.y>3 else "E 推开入户门"
 if state.armed: return "E 重置四路灯光"
 if state.window and state.evidence.size()==3 and ready_for_last(g):
  return "E 用钥匙扣夹住铜片，插进入户门检修孔"
 return "E 查看门锁"

func door(g):
 if not alone(): return false
 if state.unlocked:
  g.entry.position.y=3.2
  g.msg="门开了。走出去。"
 elif not state.window:
  g.msg="身后传来一声闷响。去阳台窗看看。"
 elif state.evidence.size()<3:
  g.msg="还没弄清楚灯的先后顺序。再看看他们的床铺。"
 elif not ready_for_last(g):
  g.msg="检修孔还缺一把能插进去的钥匙。"
 elif state.armed:
  power_reset(g)
  g.display_lock()
  g.msg="按下门把手，四盏指示灯又全亮了。"
 else:
  power_reset(g)
  g.display_lock()
  g.note("门锁  /  钥匙扣夹住铜片，插进检修孔。四盏指示灯全亮了。")
 return true

func power_reset(g):
 state.armed=true
 state.sequence=0
 for id in ORDER: g.light_states[id]=true
 g.lighting()
 g.latch.play()

func switch(g,id):
 if not state.armed: return
 if id!=ORDER[state.sequence] or g.light_states[id]:
  power_reset(g)
  g.msg="继电器弹了一下，四路重新通电。再核对一下 J 里的记录。"
  return
 state.sequence+=1
 g.sounds.cue("knock",g.player.position+Vector3.UP)
 g.msg="门边的指示灯熄了 %d 盏。"%state.sequence
 if state.sequence==4:
  state.armed=false
  state.unlocked=true
  g.latch.play()
  g.msg="门锁里传来很轻的一声，像有人在外面把钥匙拔了。"

func hint(g):
 if not g.missing: return "六个人都在。今晚还要提醒下铺吗？"
 if not state.box: return g.morning_hint()
 for i in state.gone:
  if i!=0 and i not in state.evidence: return "对准右侧床架按 E 检查 "+g.PEOPLE[i]+" 留下的东西。"
 if alone():
  if not state.window: return "去客厅阳台窗边，按 E 往下看。"
  if state.unlocked: return "门开了，跨过门槛。" if g.entry.position.y>3 else "回到入户门，按 E 推开它，走出 208。"
  if state.armed:
   return "已熄灭 %d / 4    J 翻看床边记录，按顺序关灯。\n开关在门边。两间卧室的在屋内，卫浴的在过道，客厅的在入户门旁。"%state.sequence
  return "带上铜片和钥匙扣，靠近入户门按 E 插入检修孔。"
 if survivors().size()==1:
  if not state.cabinet: return "大房间里还有 Riceton 的衣柜。找到后按 G 检查内衬。"
  if is_instance_valid(g.loot): return "去洗手台捡起那枚钥匙扣。"
 if not state.plans.is_empty():
  var names=[]
  for i in state.plans: names.append(g.PEOPLE[i])
  return "今晚留意动静的人  /  "+"、".join(names)+"     交谈时 H 可劝阻。"
 return "找 "+g.PEOPLE[survivors()[0]]+(" 等舍友" if survivors().size()>1 else "")+" 交谈，G 商量怎么查断电顺序。"
