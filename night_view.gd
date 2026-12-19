extends RefCounted
const Night=preload("res://first_night.gd")
const FIRST_CUES=[
 [0.0,"paper","周插b    等一下，我把卷子收了。"],
 [2.9,"creak","小猪子睿    啊？谁把我充电线拔了……"],
 [5.6,"step","一双拖鞋从窗边蹭过来。"],
 [8.2,"breath","我屏住气。那口呼吸还在。"],
 [10.6,"creak","下铺翻了个身。"],
 [12.9,"paper","一页纸沿着墙滑了下去。"],
 [15.9,"step","又是那双拖鞋。这次从梯子边绕了回来。"],
 [18.7,"breath","枕头旁边，有人吸了一口气。"],
 [21.6,"creak","压在床沿的重量慢慢松了。"],
 [24.8,"sob","客厅有人在哭。声音压得很低。"],
 [29.0,"breath","我把被子往上拉了一点。"],
 [33.0,"bird","隔着窗子，听见第一声鸟叫。"]
]
const CUES=[
 [0.0,"creak","咯吱。床架轻轻晃了一下。"],
 [3.0,"step","窗边传来拖鞋擦过地面的声音。"],
 [7.5,"breath","脚步停了一下。"],
 [10.6,"creak","下铺的弹簧响了。"],
 [14.3,"step","脚步声又响了。"],
 [17.6,"breath","枕头旁边，是谁的呼吸声？"],
 [21.5,"creak","床沿慢慢松开了。"],
 [24.8,"sob","客厅里传来断断续续的抽泣声。"],
 [32.5,"breath","远处传来风声。"]
]
var previous=Night.QUIET
const VOICES={
 3:"一侧耳机滑到地上。有人从枕头上撑起了身子。",
 4:"nk喷人王    哎，我在。你刚叫的是哪间？",
 1:"小猪子睿    你别哭了。我听着呢，慢慢说。"
}

func draw_night(g,dt,eyes):
 var w=g.watch
 var t=w.time
 if not g.late:
  g.cam.position=g.UPPER_BED_VIEW-Vector3.UP*.03
  g.cam.rotation=Vector3(-.14+g.night_look.y,-PI/2+g.night_look.x,0)
  g.avatar.hide()
  var size=g.get_viewport().get_visible_rect().size
  var slit=eyes==Night.PEEK
  g.shade.visible=eyes!=Night.OPEN
  g.shade.color=Color.BLACK
  g.shade.size=Vector2(size.x,size.y*.445) if slit else size
  g.lid.visible=slit
  g.lid.size=g.shade.size
  g.lid.position=Vector2(0,size.y*.555)
 if t<0:
  g.hud.text="22:00      /      "+("咚。   ".repeat(g.knocks) if g.knocks<3 else "宿管    熄灯了，十一点前都上床。")
  if g.day==1 and t> -3.7:
   g.hud.text+="\n\nnk喷人王    行了行了。谁手机还亮着？"
  return
 # Lift only the exposure of the dark-adapted view. No additional fixtures.
 g.world.environment.ambient_light_energy=.105
 var window=g.daylight.fills[0]
 window.light_color=Color("7390bd")
 window.light_energy=.42
 window.visible=true
 g.world.environment.ambient_light_color=Color("7286a7")
 g.night_line_time-=dt
 var n=g.actors[2]
 g.mask.visible=t>=3 and not w.interrupted
 if t>=3 and not w.interrupted: move_actor(g,n,w)
 if not w.interrupted:
  var cues=FIRST_CUES if g.day==1 else CUES
  while g.cue_index<cues.size() and t>=cues[g.cue_index][0]:
   var cue=cues[g.cue_index]
   g.cue_index+=1
   if w.later and cue[0] in [7.5,10.6,14.3,17.6,21.5]: continue
   if g.day==1:
    first_cue(g,w,cue,n)
   else:
    g.sounds.cue(cue[1],n.position+Vector3.UP)
    g.say_night(cue[2],2.3)
  if t>=g.next_sound:
   if (t>3 and t<9) or (t>21 and t<24):
    g.sounds.cue("step",n.position)
    g.next_sound=t+.71
   elif w.crying() and t>26:
    g.sounds.cue("sob",n.position+Vector3.UP)
    g.next_sound=t+2.7
  if w.state!=previous:
   if w.state==Night.LISTENING:
    g.say_night("……声音突然停了。")
    g.sounds.cue("breath",n.position+Vector3.UP)
   if w.state==Night.FOUND:
    g.say_night("床架猛地往下一沉。")
    g.sounds.cue("creak",g.cam.position+Vector3.DOWN)
   previous=w.state
  if w.later: show_investigation(g,n,w)
 var line=g.night_line if g.night_line_time>0 else quiet_caption(w)
 var control="按住右键闭眼     左键微睁     松开睁眼     C 出声"
 if w.crying(): control="按住右键闭眼     左键微睁     C 轻声安慰"
 if g.late: control="C 出声"
 if eyes==Night.SHUT:
  control="闭眼中    ·    松开右键睁眼"
  if w.crying(): control+="     C 轻声安慰（会出声）"
  elif t<=4: control+="     C 出声"
 if eyes==Night.PEEK:
  control="微睁中    ·    按住右键闭眼     "+("C 轻声安慰（会出声）" if w.crying() else "C 出声")
 if w.state>=Night.FOUND or w.interrupted: control=""
 g.hud.text="23:00    /    "+control+"\n\n"+line
 if not g.late:
  var prompt=signal_prompt(g,w)
  if prompt!="": g.hud.text+="\n\n"+prompt

func first_cue(g,w,cue,n):
 var origin=n.position+Vector3.UP
 var line=cue[2]
 var sound=cue[1]
 match cue[0]:
  0.0:
   origin=g.BEDS[0]
   if g.chapter.state.pencil: line="周插b    你的笔……算了，明早还你。"
  2.9: origin=g.BEDS[1]
  10.6:
   origin=g.BEDS[0]
   if w.lower_alert: line="下铺没起身。被角擦了一下铁架。"
  12.9:
   origin=g.BEDS[0]
   if w.lower_missing:
    sound="pencil"
    line="咚。底下突然一轻，一支笔顺着梯子滚了下去。"
   elif w.lower_alert: line="纸翻了一角。下面的呼吸声还是那么匀。"
  29.0:
   if w.lower_missing: line="我等着下铺像往常一样骂一句。什么都没听见。"
  33.0: origin=Vector3(2.8,2,-4.8)
 g.sounds.cue(sound,origin)
 g.say_night(line,2.3)

# This line stays separate from the sound subtitles. Suspicion can rise
# almost immediately after a knock, while its confirmation is still visible.
func signal_prompt(g,w):
 if w.signaled_person>=0 and w.time-w.signaled_at<2.8:
  return "已敲床两下。"+g.PEOPLE[w.signaled_person]+" 那边安静了。"
 if w.interrupted or w.state>=Night.FOUND: return ""
 for event in w.events:
  var who=g.PEOPLE[event.person]
  if event.phase==1:
   if w.can_signal(): return "H  现在敲床提醒 "+who+"（会出声，仅一次）"
   return "今晚已经敲过一次了。"
  if event.phase==0 and event.at-w.time<=2.0 and w.signaled_person<0:
   return who+" 那边的被子动了。等他起身再敲床。"
  if event.phase==2: return "已经来不及提醒 "+who+" 了。"
 return ""

# Fill pauses without replacing a voice, a knock or an encounter.
func quiet_caption(w):
 if w.interrupted or w.responding or w.state!=Night.QUIET: return ""
 var t=w.time
 if t>=28.5 and t<31.5 and w.crying(): return "抽泣声隔一会儿才响一声。"
 if not w.later: return ""
 if t>=7 and t<10: return "拖鞋声近了。"
 if t>=11 and t<14:
  if w.events.is_empty(): return "今晚没人说要起来。我还是把手搭在了床沿。"
  if w.last_night: return "我摸到床沿，想起了我们约好的暗号。"
  return "我把手缩进了被子里。"
 if t>=15 and t<18: return "枕头底下，自己的心跳听得一清二楚。"
 if t>=19 and t<21.5: return "我忍着没翻身。"
 if t>=22 and t<24.5: return "脚步声朝客厅那头去了。"
 return ""

func move_actor(g,n,w):
 var t=w.time
 var start=Vector3(4.8,0,-2.4)
 var bedside=Vector3(1.62,0,-2.83)
 var p=start.lerp(bedside,smoothstep(3,10,t))
 p.y=.62*smoothstep(14,18,t)*(1.0-smoothstep(20,22,t))
 var walk=(t<10 or (t>21 and t<24))
 if t>21: p=p.lerp(Vector3(3,0,-.9),smoothstep(21,24,t))
 if w.state>=Night.FOUND and not g.late:
  p=p.lerp(Vector3(1.33,.81,-3.16),smoothstep(0,1.9,w.committed))
 if w.crying(): p.y=-.23+.035*sin(t*12)
 n.position=p
 n.rotation=Vector3(0,-PI/2 if t<21 or w.state>=Night.FOUND else 1.05,0)
 g.pose(n,.27*sin(t*8) if walk else 0)
 if w.crying() or (t>15 and t<21):
  for k in 2:
   var side=k*2-1
   n.get_child(k*4+2).rotation.x=-1.65
   n.get_child(k*4+2).position=Vector3(.26*side,1.24,.24)
   n.get_child(k*4+3).position=Vector3(.15*side,1.43 if w.crying() else 1.24,.28 if w.crying() else .52)

func show_investigation(g,n,w):
 while not w.notices.is_empty():
  var notice=w.notices.pop_front()
  var i=notice[0]
  var pos=g.BEDS[i]
  match notice[1]:
   1:
    g.sounds.cue("creak",pos)
    g.say_night(VOICES[i],2.0)
   2:
    g.sounds.cue("breath",pos)
    g.say_night("脚步转了个方向。",1.3)
   3:
    g.sounds.cue("hit",pos)
    g.say_night("有什么撞在床板上。再没有人接话。",2.6)
    g.actors[i].hide()
    for body in g.actors[i].get_children():
     if body is StaticBody3D: body.collision_layer=0
 for event in w.events:
  var age=w.time-event.at
  if event.phase==0 or age>5.7: continue
  var i=event.person
  var victim=g.actors[i]
  var pos=g.BEDS[i]
  var rise=0.0 if event.phase==4 else smoothstep(0,.85,age)
  victim.rotation.x=lerpf(-PI/2,-1.32,rise)
  victim.position.z=pos.z+lerpf(.85*g.BUNK_SCALE.z,.78,rise)
  if event.phase==4: continue
  var attention=smoothstep(0,1.7,age)*(1.0-smoothstep(4,5.7,age))
  if w.state>=Night.FOUND: continue
  n.position=n.position.lerp(Vector3(4.79,.55 if pos.y>1 else 0,pos.z),attention)
  n.rotation.y=lerp_angle(n.rotation.y,PI/2,attention)
  if event.phase==2:
   victim.rotation.x-=.055*sin(age*11)
   g.pose(n,.72*sin(age*9))
