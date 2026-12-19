extends RefCounted

# Captions follow real arrivals. No cutscene or forced camera. A blocked
# outing can yield to the player without holding up the investigation.
func start(g):
 g.chapter.state.search={"day":g.day,"queue":[],"seen":{},"line":"","left":0.0}
 var s=g.chapter.state.search
 for i in [1,3]:
  var r=g.routines[i]
  r.activity="listen"
  r.wait=7
  g.activity_pose(i)
 enqueue(s,"shoes","小猪子睿    周插b？……他鞋还在我这儿啊。")
 if g.checked:
  enqueue(s,"door","nk喷人王    昨天就打不开了？那他怎么出去的？")
  enqueue(s,"reply","Riceton    你们挨间找过了没？")
 else:
  enqueue(s,"call","nk喷人王    我去楼道喊一声。你们看看另外两间。")
 enqueue(s,"alan","alanfucker    等等。你们听见水声没？我去卫浴看一眼。")
 if g.chapter.state.pencil:
  enqueue(s,"paper","我    他说过，早上踹两下床板就能叫醒他。")

func enqueue(s,id,line):
 if s.seen.has(id): return
 s.seen[id]=true
 s.queue.append(line)

func send(g,i,target):
 var r=g.routines[i]
 g.life.travel(r,"search",target)
 r.wait=0

func update(g,dt):
 var s=g.chapter.state.search
 if s.is_empty() or g.danger: return
 if g.morning_wait>=6 and not s.has("sent"):
  s.sent=true
  send(g,1,Vector2(1.8,-2.6))
  send(g,3,Vector2(-2.2,2.1))
 if g.morning_findings.has("door"):
  enqueue(s,"door","nk喷人王    都让开，我再拧一次。……谁在外面顶着门？")
  enqueue(s,"reply","Riceton    别撞了。门把手都快掉了。")
 if g.morning_findings.has("trace"):
  enqueue(s,"trace","小猪子睿    ……你脚边那个，是不是血？")
  enqueue(s,"answer","nk喷人王    先别踩！周插b！听见了回一声！")
 if g.routines[1].activity=="search":
  enqueue(s,"bed","小猪子睿    被子里面还有点热。他刚才还在这儿的。")
 if g.routines[3].activity=="search":
  enqueue(s,"wash","alanfucker    卫浴没人。是龙头在滴水。")
 s.left-=dt
 if s.left<=0:
  s.line="" if s.queue.is_empty() else s.queue.pop_front()
  s.left=3.0

func response(g,i):
 var found=g.morning_findings
 if g.chapter.state.gone.size()>1:
  if i==4: return "……又少一个。昨晚谁最后睡的？"
  if i==1: return "我把声音都关了，还是能听见他们翻身。"
  if i==3: return "别一个人乱走。有什么发现就记下来。"
 if i==1:
  if found.has("trace"): return "你手上别碰那个。……要不咱们再喊他一声？"
  return "他早上起来都要借我充电线。今天线还绕在我手上呢。"
 if i==3:
  if found.has("trace"): return "先别擦。看清楚了，只有梯子边上有。"
  if g.routines[i].activity=="search": return "里面没人。你昨晚几点睡的？"
  return "我听见有人拖着鞋走。以为是他去洗脸。"
 if i==4:
  if found.has("door"): return "这把锁昨天还好好的！你来拧，我从下面推。"
  return "我去开门。你帮我看看他是不是换床睡了？"
 return "我刚醒。你们都围在那儿干吗？"
