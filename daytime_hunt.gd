extends RefCounted

# The pursuer only follows a visible player or their last seen position.
var elapsed=0.0
var last_seen=Vector2.ZERO
var route=[]
var refresh=0.0
var contact=0.0
var reflection=0.0
var footstep=0.0
var result=""

func start(g):
 g.mode="walk"
 g.talk=-1
 g.saves.capture_morning(g)
 g.danger=true
 g.msg="Riceton    我说了，别再问了。"
 last_seen=Vector2(g.player.position.x,g.player.position.z)
 g.sounds.cue("creak",g.actors[2].position)

func finish(g,outcome):
 result=outcome
 g.danger=false
 if outcome=="caught":
  g.sounds.cue("hit",g.player.position)
  g.mode="dead"
  return
 g.morning_findings["escape"]=true
 var r=g.routines[2]
 g.life.go_home(r)
 r.wait=0
 if outcome=="warden":
  g.note("门口  /  宿管出现的瞬间，Riceton 停下了。")
 elif outcome=="mirror":
  g.note("卫浴  /  他对着镜子站了很久，像是没认出自己。")
 else:
  g.note("走廊  /  脚步声停了。他好像不记得刚才发生了什么。")

func update(g,dt):
 var n=g.actors[2]
 elapsed+=dt
 n.position.y=0
 g.pose(n,0)
 if reflection>0:
  reflection-=dt
  if reflection<=0: finish(g,"mirror")
  return
 if elapsed<2.4: return
 var p=n.position
 var player=g.player.position
 if p.x< -1.85 and p.x> -3.8 and p.z>1.68 and p.z<2.68:
  var mirror=Vector3(-3.91,1.55,1.99)
  var hit=g.ray(p+Vector3.UP*1.5,mirror)
  if hit and hit.collider.get_meta("id","")=="镜子":
   n.rotation.y=atan2(mirror.x-p.x,mirror.z-p.z)
   reflection=3.0
   g.msg="他忽然停住了，眼睛盯着洗手间的镜子。"
   return
 if elapsed>=23:
  finish(g,"timeout")
  return
 var seen=g.actor_visible_from(2,player+Vector3.UP*1.5)
 var gap=Vector2(player.x-p.x,player.z-p.z)
 if seen:
  last_seen=Vector2(player.x,player.z)
 if seen and gap.length()<.87:
  contact+=dt
  if contact>.65: finish(g,"caught")
  return
 contact=0
 refresh-=dt
 if refresh<=0:
  refresh=.32
  route=g.reroute(2,n,last_seen,true)
 if route.is_empty(): return
 var target=route[0]
 var step=p.move_toward(target,dt*1.38)
 # Door leaves are excluded from A*. Check their live positions before moving.
 var dir=p.direction_to(target)
 var hit=g.ray(p+Vector3.UP,step+Vector3.UP+dir*.32)
 if hit and g.doors.has(hit.collider.get_meta("id","")): return
 for i in [1,3,4]:
  if g.absent(i): continue
  var other=g.actors[i].position
  if Vector2(step.x-other.x,step.z-other.z).length()<.55: return
 if dir.length_squared()>.1: n.rotation.y=atan2(dir.x,dir.z)
 n.position=step
 if step.distance_to(target)<.015: route.pop_front()
 g.pose(n,.35*sin(elapsed*9))
 if elapsed>=footstep:
  g.sounds.cue("step",p)
  footstep=elapsed+.48
