extends RefCounted

# All mutable chapter state travels with a safe snapshot. No calendar kills.
var state={
 "gone":[], "plans":[], "box":false, "cabinet":false,
 "window":false, "armed":false, "sequence":0, "unlocked":false, "evidence":[],
 "panel":false, "tested":[], "rescued":[], "reports":[], "search":{}, "pencil":false
}
const ORDER=["大房间灯","小房间灯","卫浴灯","客厅灯"]
const PANEL_LABELS=["客厅灯","卫浴灯","大房间灯","小房间灯"]
const LEADS={
 1:"小猪子睿   他一哭就喊我。上回喊到一半，灯灭了。我想问问他看见了什么。",
 3:"alanfucker   门上那块玻璃能反光。今晚我只看一眼，看清第一盏灭的是哪间。",
 4:"nk喷人王   我了，我听见他报房间名了。他要是再喊我，我就接一句，听他往下报。"
}
const FOLLOW_UP={
 1:"灯的事我知道了。可他为什么哭啊？今晚我想再听一次。",
 3:"顺序对上了，门还是打不开。今晚我盯着玻璃，看谁动过门把手。",
 4:"我了，灯咱们都查过了，还得弄清谁在门边叫我。今晚换我听。"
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
const REPORTS={
 1:"你敲那两下，我就钻回被窝了。那时候只有客厅的灯还亮着。",
 3:"听见你敲了。玻璃上先黑掉的那一块，是大房间。",
 4:"我都要答他了。还好你敲了两下。小房间刚暗，卫浴就跟着灭了。"
}
const READINGS={
 "大房间灯":"大房间单独通电，起动触点吸合。它接在最前端。",
 "客厅灯":"客厅单独通电，只有末端触点吸合。",
 "小房间灯":"小房间的出线绕到背面，线头上有两道蓝漆。",
 "卫浴灯":"卫浴的进线有两道蓝漆，接在另一组开关后面。"
}

# Each inference can be made from physical evidence, a survivor or a test.
# Never count two accounts of the same thing as independent deductions.
func measured(i):
 match i:
  1: return "客厅灯" in state.tested
  3: return "大房间灯" in state.tested
  4: return "小房间灯" in state.tested and "卫浴灯" in state.tested
 return false

func knows(i):
 return measured(i) or i in state.reports or i in state.evidence

func conclusions():
 return [1,3,4].filter(knows).size()

func testing():
 return state.box and not state.armed and not state.unlocked

func test_hint():
 if not state.panel: return "拿检修单到入户门，按 G 对照指示灯。"
 return "只开一组灯，回入户门按 G 试电。J → Tab 看各路通断。"

func probe(g):
 if not testing(): return
 if not state.panel:
  state.panel=true
  g.note("门板  /  检修单上的四个孔正好对上。试电时只能接通一路。")
  g.display_lock()
  return
 var live=g.light_states.keys().filter(func(id): return g.light_states[id])
 if live.size()!=1:
  g.msg="亮了 %d 盏。只留一路通电，再试一次。"%live.size()
  return
 var id=live[0]
 if id in state.tested:
  g.msg="这一路测过了。"+READINGS[id]
  return
 state.tested.append(id)
 g.latch.play()
 g.note("实测  /  "+READINGS[id])
 if id in ["小房间灯","卫浴灯"] and measured(4):
  g.note("比对  /  两道蓝漆正好接上。小房间断开后紧跟着卫浴。")

func take_report(g,i):
 if i not in state.rescued or i in state.reports: return false
 state.reports.append(i)
 g.note("口述  /  "+g.PEOPLE[i]+"    "+REPORTS[i])
 return true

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
  g.msg=g.PEOPLE[i]+"   "+FOLLOW_UP[i] if knows(i) else LEADS[i]
  if survivors().size()==1:
   var trust="上回你分我吃的，我记得。" if g.social.relation[i]>0 else ""
   g.msg=g.PEOPLE[i]+"   "+trust+LAST[i]

func after_night(g,losses,signaled):
 state.search.clear()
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
  if signaled not in state.rescued: state.rescued.append(signaled)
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
 if state.window and conclusions()==3 and ready_for_last(g) and not state.tested.is_empty():
  return "E 用钥匙扣夹住铜片，插进入户门检修孔"
 if testing(): return "E 试门     "+("G 读取单路信号" if state.panel else "G 对照检修单")
 return "E 查看门锁"

func door(g):
 if not alone(): return false
 if state.unlocked:
  g.entry.position.y=3.2
  g.msg="门开了。走出去。"
 elif not state.window:
  g.msg="身后传来一声闷响。去阳台窗看看。"
 elif state.tested.is_empty() and not state.armed:
  g.msg=test_hint()
 elif conclusions()<3:
  g.msg="还有线索没对上。可以试别的灯路，或查看空床。"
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
 for i in state.rescued:
  if i in survivors() and i not in state.reports: return "去找 "+g.PEOPLE[i]+" 按 E，听听他昨晚发现了什么。"
 if testing() and state.tested.is_empty():
  return test_hint()+("" if alone() else "\n也可以找舍友交谈，按 G 商量守夜。")
 for i in state.gone:
  if i!=0 and not knows(i): return "按 E 检查 "+g.PEOPLE[i]+" 的床铺，也可以自己试电。"
 if alone():
  if not state.window: return "去客厅阳台窗边，按 E 往下看。"
  if state.unlocked: return "门开了，跨过门槛。" if g.entry.position.y>3 else "回到入户门，按 E 推开它，走出 208。"
  if state.armed:
   return "已熄灭 %d / 4    J → Tab 核对线索，按顺序关灯。\n开关在门边。两间卧室的在屋内，卫浴的在过道，客厅的在入户门旁。"%state.sequence
  return "带上铜片和钥匙扣，靠近入户门按 E 插入检修孔。"
 if survivors().size()==1:
  if not state.cabinet: return "大房间里还有 Riceton 的衣柜。找到后按 G 检查内衬。"
  if is_instance_valid(g.loot): return "去洗手台捡起那枚钥匙扣。"
 if not state.plans.is_empty():
  var names=[]
  for i in state.plans: names.append(g.PEOPLE[i])
  return "今晚留意动静的人  /  "+"、".join(names)+"     交谈时 H 可劝阻。"
 if conclusions()==3: return "灯路已经对上，门却还锁着。找舍友商量今晚谁留意动静。"
 return "找 "+g.PEOPLE[survivors()[0]]+(" 等舍友" if survivors().size()>1 else "")+" 交谈，G 商量怎么查断电顺序。"
