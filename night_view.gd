extends RefCounted
const Night=preload("res://first_night.gd")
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
 if t>=3 and not w.interrupted: move_actor(g,n,w)
 if not w.interrupted:
  while g.cue_index<CUES.size() and t>=CUES[g.cue_index][0]:
   var cue=CUES[g.cue_index]
   g.cue_index+=1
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
 var line=g.night_line if g.night_line_time>0 else ""
 var control="按住右键闭眼     左键微睁     松开睁眼     C 出声"
 if w.crying(): control="按住右键闭眼     左键微睁     C 轻声安慰"
 if g.late: control="C 出声"
 if eyes==Night.SHUT and t>4: control="C 轻声安慰" if w.crying() else ""
 g.hud.text="23:00    /    "+control+"\n\n"+line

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
