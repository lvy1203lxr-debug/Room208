extends Control

# A second view of the journal. All contents derive from the current snapshot.
var heading
var situation
var lead
var circuits=[]
var power=[]
var checked=[]
var evidence=[]
var question
var headers=[]
const LOCATIONS=["入户门边","卫浴门外","大房间内","小房间内"]
const INFERENCE={1:"其余的灯熄了，客厅还亮着。",3:"大房间在最前端。",4:"小房间的下一路就是卫浴。"}

func ink(at,size,colour,words=""):
 var label=Label.new()
 add_child(label)
 label.position=at
 label.add_theme_font_size_override("font_size",size)
 label.add_theme_color_override("font_color",Color(colour))
 label.text=words
 return label

func paper(at,extent,colour):
 var rect=ColorRect.new()
 add_child(rect)
 rect.position=at
 rect.size=extent
 rect.color=Color(colour)

func build(font):
 hide()
 theme=Theme.new()
 theme.default_font=font
 paper(Vector2(48,38),Vector2(1184,644),"ece7d6")
 paper(Vector2(468,67),Vector2(2,584),"b9b5a6")
 for y in [155,284,413,542]:
  paper(Vector2(504,y),Vector2(682,1),"c5c2b6")
 heading=ink(Vector2(84,70),36,"222f34")
 situation=ink(Vector2(84,137),21,"4d6061")
 lead=ink(Vector2(84,218),20,"8d462d")
 headers=[ink(Vector2(245,218),20,"8d462d","供电"),ink(Vector2(350,218),20,"8d462d","实测")]
 for i in 4:
  circuits.append(ink(Vector2(84,274+i*51),22,"263e44"))
  power.append(ink(Vector2(254,274+i*51),22,"263e44"))
  checked.append(ink(Vector2(349,274+i*51),22,"263e44"))
 ink(Vector2(504,78),32,"213139","线索比对")
 for i in 3:
  evidence.append(ink(Vector2(504,174+i*129),22,"24393c"))
 question=ink(Vector2(504,563),21,"84412d")
 question.size.x=678
 question.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 ink(Vector2(84,592),20,"46595c","Tab   回到原始记录     J   合上")

func refresh(g):
 var c=g.chapter
 var s=c.state
 heading.text="208    /    第 %d 天"%g.day
 situation.text="宿舍里还有 %d 人"% (6-s.gone.size())
 if s.gone.size()>0: situation.text+="\n下铺空了。他去哪儿了？" if not g.checked else "\n下铺空了。入户门从里面打不开。"
 if s.unlocked: situation.text="门锁已经松开。"
 lead.text="开关位置" if s.panel else "随手记"
 for label in headers: label.visible=s.panel
 for i in 4:
  var id=c.PANEL_LABELS[i]
  circuits[i].text=LOCATIONS[i] if s.panel else ""
  power[i].visible=s.panel
  checked[i].visible=s.panel
  power[i].text="亮" if g.light_states[id] else "灭"
  checked[i].text="已测" if id in s.tested else "  —"
 if not s.panel:
  if s.box: circuits[0].text="蓝箱里的检修单能对上门锁吗？"
  elif g.morning_findings.has("trace"): circuits[0].text="梯子旁有几滴暗红的痕迹。"
  elif s.pencil: circuits[0].text="他叫我早上喊他。笔还没还。" if g.missing else "笔借给了下铺。明早记得喊他。"
  else: circuits[0].text="有什么不对劲的，先记下来。"
 var row=0
 for i in [4,1,3]:
  var sources=[]
  if c.measured(i): sources.append("实测")
  if i in s.reports: sources.append(g.PEOPLE[i]+" 的口述")
  if i in s.evidence: sources.append("床边遗物")
  if sources.is_empty(): continue
  evidence[row].text="  /  ".join(sources)+"\n"+INFERENCE[i]
  row+=1
 for i in range(row,3): evidence[i].text="—"
 question.text="接下来    "+c.hint(g).split("\n")[0] if g.missing else "先听听他们今天在聊什么。"
 if s.armed: question.text="门边还有 %d 盏指示灯亮着。"%(4-s.sequence)
 if not s.plans.is_empty():
  question.text="今晚守夜    "+"、".join(s.plans.map(func(i):return g.PEOPLE[i]))+"    /    可敲床一次"
