extends Node3D
const BUILD_VERSION="V0.4.3"
const IRON="34464b"
const WHITE="e3e2d0"
const BUNK_SCALE=Vector3(1.04/.9,1.10,2.12/1.94)
const BUNK_SIZE=Vector3(1.04,2.20,2.12)
const UPPER_BED_VIEW=Vector3(.65,2.18*BUNK_SCALE.y,-3.2)
var bunks=[]
const PEOPLE=["周插b","小猪子睿","Riceton","alanfucker","nk喷人王"]
const CHAT=["这题我能算三种解法。英语题？我能蒙四个答案。","你先玩，我这关就差一分。","我放在窗户边那箱吃的，别乱翻。","耳机没开。我就是懒得摘。","明天踢球？你守门，这回别躲球了。"]

var player=CharacterBody3D.new()
var cam=Camera3D.new()
var hud=Label.new()
var shade=ColorRect.new()
var avatar
var actors=[]
var activity_props=[]
var auto_doors={}
var nav_grid:AStarGrid2D
const NAV_CELL=.2
const NPC_FLOORS=[Rect2(0,-5,6.4,10),Rect2(-5.6,-5,5.6,3.75),Rect2(-8.3,-1.25,4.3,2.5),Rect2(-4,-1.25,4,2.5),Rect2(-4,1.25,4,3.75)]
var notes=[]
var allies=[]
var lamps=[]
var light_groups={"客厅灯":[],"大房间灯":[],"小房间灯":[],"卫浴灯":[]}
var light_states={"客厅灯":true,"大房间灯":true,"小房间灯":true,"卫浴灯":true}
var light_switches={}
var snacks:
 get: return stock[0]+stock[1]+stock[2]
var gift=false
var third=false
var mode="walk"
var pitch=-0.13
var msg="放学后     WASD 移动     鼠标环顾     V 切换视角"
var focus=""
var elapsed=0.0
var day=1
var missing=false
var stain
var face
var checkpoint={}
var font=SystemFont.new()

func block(parent,p,s,c,solid=false,id=""):
 var m=MeshInstance3D.new()
 var b=BoxMesh.new()
 b.size=s
 m.mesh=b
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(c)
 m.material_override=mat
 parent.add_child(m)
 m.position=p
 if solid:
  var body=StaticBody3D.new()
  parent.add_child(body)
  body.position=p
  body.set_meta("id",id)
  var col=CollisionShape3D.new()
  col.shape=BoxShape3D.new()
  col.shape.size=s
  body.add_child(col)
 return m

func tag(parent,p,t):
 var l=Label3D.new()
 l.font=font
 l.text=t
 l.font_size=32
 l.pixel_size=0.0028
 l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 parent.add_child(l)
 l.position=p

# Scale the actual mesh and collision dimensions together without non-uniform
# scale on physics bodies. Existing furniture centers and bed IDs are unchanged.
func bunk_part(parent,p,size,color,solid=false,id=""):
 return block(parent,p*BUNK_SCALE,size*BUNK_SCALE,color,solid,id)

func bunk(x,z,upper="",lower=""):
 var n=Node3D.new()
 add_child(n)
 n.position=Vector3(x,0,z)
 bunks.append(n)
 var id=upper+" / "+lower if upper else "空床"
 bunk_part(n,Vector3(0,1,0),Vector3(.9,2,1.94),IRON,true,id).hide()
 for i in [-1,1]:
  for j in [-1,1]:
   bunk_part(n,Vector3(.43*i,1,.94*j),Vector3(.045,2,.045),IRON)
 for h in [.44,1.56]:
  bunk_part(n,Vector3(0,h,0),Vector3(.9,.09,1.94),IRON)
  bunk_part(n,Vector3(0,h+.09,0),Vector3(.86,.1,1.88),WHITE)
  bunk_part(n,Vector3(0,h+.17,-.7),Vector3(.63,.09,.34),"f6f0d5")
  bunk_part(n,Vector3(0,h+.18,.35),Vector3(.87,.11,1.1),"547586" if upper else "929b91")
 for i in [-1,1]:
  bunk_part(n,Vector3(.43*i,1.91,-.22),Vector3(.045,.05,1.45),IRON)
  bunk_part(n,Vector3(.18*i,.89,.97),Vector3(.035,1.68,.04),IRON)
 for i in range(5):
  bunk_part(n,Vector3(0,.3+i*.29,.97),Vector3(.36,.036,.04),IRON)
 if upper:
  tag(n,Vector3(0,1.5,1)*BUNK_SCALE,upper)
  tag(n,Vector3(0,.47,1)*BUNK_SCALE,lower)

func person(p,c,i):
 var n=Node3D.new()
 add_child(n)
 n.position=p
 for j in [-1,1]:
  block(n,Vector3(.11*j,.41,0),Vector3(.17,.8,.23),"2a3442")
  block(n,Vector3(.11*j,.07,.04),Vector3(.19,.14,.32),"171e24")
  block(n,Vector3(.28*j,1.03,0),Vector3(.12,.59,.18),c)
  block(n,Vector3(.28*j,.71,0),Vector3(.11,.14,.13),"c69172")
 block(n,Vector3(0,1.05,0),Vector3(.44,.64,.28),c)
 block(n,Vector3(0,1.53,0),Vector3(.31,.35,.3),"e2b18b")
 block(n,Vector3(0,1.7,-.02),Vector3(.34,.13,.34),"232022")
 for j in [-1,1]:
  block(n,Vector3(.074*j,1.56,.155),Vector3(.045,.03,.02),IRON)
 for j in [-1,1]:
  var shin=block(n,Vector3(.11*j,.66,.38),Vector3(.15,.39,.16),"2a3442")
  shin.set_meta("shin",true)
  shin.hide()
 if i==3:
  block(n,Vector3(0,1.47,.16),Vector3(.31,.13,.03),"161616")
 if i>=0:
  tag(n,Vector3(0,1.91,0),PEOPLE[i])
  block(n,Vector3(0,.88,0),Vector3(.54,1.76,.39),IRON,true,PEOPLE[i]).hide()
  actors.append(n)
  # Visible temporary props communicate an activity without extra HUD text.
  var props={}
  for kind in ["math","phone","snack"]:
   var prop=Node3D.new()
   n.add_child(prop)
   prop.set_meta("activity_prop",true)
   prop.position=Vector3(0,1.07,.36)
   if kind=="math":
    block(prop,Vector3.ZERO,Vector3(.32,.025,.24),"e7e4ce")
    for j in range(4): block(prop,Vector3(0,.014,-.08+j*.045),Vector3(.24,.002,.008),"66748a")
   elif kind=="phone":
    block(prop,Vector3.ZERO,Vector3(.13,.024,.23),"202a32")
    block(prop,Vector3(0,.014,0),Vector3(.115,.005,.20),"729196")
   else:
    block(prop,Vector3.ZERO,Vector3(.18,.11,.12),"c59347")
   prop.hide()
   props[kind]=prop
  activity_props.append(props)
 return n

func wall(x,z,w,d):
 block(self,Vector3(x,1.45,z),Vector3(w,2.9,d),"ded9c6",true)
 block(self,Vector3(x,.53,z),Vector3(w+.015,1.06,d+.015),"7b9990")

var doors={}

func partition(a,b,z,vertical=false):
 if vertical: wall(z,(a+b)/2.0,.12,b-a)
 else: wall((a+b)/2.0,z,b-a,.12)

func doorway(id,x,z,vertical,side,slide):
 var frame=Node3D.new()
 add_child(frame)
 frame.position=Vector3(x,0,z)
 if vertical: frame.rotation.y=-PI/2
 var leaf=Node3D.new()
 frame.add_child(leaf)
 leaf.position.z=.11*side
 doors[id]={"frame":frame,"leaf":leaf,"open":false,"slide":slide,"busy":false}
 block(frame,Vector3(0,2.55,0),Vector3(1.2,.7,.12),"ded9c6",true)
 for i in [-1,1]:
  block(frame,Vector3(.57*i,1.1,0),Vector3(.06,2.2,.16),IRON,true)
  if id=="小房间": continue
  block(leaf,Vector3(.39*-slide,1,.045*i),Vector3(.035,.31,.04),"d6bc81")
  block(leaf,Vector3(0,1.55,.032*i),Vector3(.7,.22,.01),IRON)
  tag(leaf,Vector3(0,1.55,.049*i),id)
 if id=="小房间":
  for i in [-1,1]:
   var panel=Node3D.new()
   leaf.add_child(panel)
   panel.position.x=.275*i
   panel.set_meta("side",i)
   block(panel,Vector3(0,1.09,0),Vector3(.545,2.18,.055),"916443",true,id)
   block(panel,Vector3(-i*.19,1,0),Vector3(.04,.25,.14),IRON)
   tag(panel,Vector3(0,1.55,.05),id if i==1 else "06")
  return
 block(leaf,Vector3(0,1.09,0),Vector3(1.1,2.18,.055),"916443" if doors.size()<4 else "73979f",true,id)

func toggle(id,automatic=false):
 var d=doors[id]
 if d.busy: return
 var local=d.frame.to_local(player.position)
 if abs(local.z-d.leaf.position.z)<.34 and local.x*d.slide>(-1.48 if id=="小房间" else -.85) and local.x*d.slide<1.95:
  if not automatic: msg="先离门板远一点。"
  return
 if d.open:
  for n in actors:
   var q=d.frame.to_local(n.position)
   if abs(q.z-d.leaf.position.z)<.40 and abs(q.x)<1.35:
    if not automatic: msg="门边有人。"
    return
 if not automatic: auto_doors.erase(id)
 d.open=not d.open
 d.busy=true
 var t=create_tween()
 if id=="小房间":
  t.set_parallel()
  for panel in d.leaf.get_children():
   t.tween_property(panel,"position:x",panel.get_meta("side")*(.85 if d.open else .275),.38).set_trans(Tween.TRANS_SINE)
  t.chain()
 else:
  t.tween_property(d.leaf,"position:x",1.14*d.slide if d.open else 0.0,.38).set_trans(Tween.TRANS_SINE)
 t.tween_callback(func(): d.busy=false)
 if not automatic: msg=id+("已打开" if d.open else "已关闭")

func slab(x,z,w,d,c):
 block(self,Vector3(x,-.06,z),Vector3(w,.12,d),c,true)
 block(self,Vector3(x,2.94,z),Vector3(w,.08,d),WHITE,true)
 for i in range(1,int(w/.6)):
  block(self,Vector3(x-w/2+i*.6,.001,z),Vector3(.008,.001,d),"727773")
 for i in range(1,int(d/.6)):
  block(self,Vector3(x,.001,z-d/2+i*.6),Vector3(w,.001,.008),"727773")

# Build the exterior wall around real window openings. The glazing remains solid.
# Each pair in openings is [center, width] along the wall.
func window_wall(a,b,z,openings,vertical=false):
 var cursor=a
 for bounds in openings:
  var left=bounds[0]-bounds[1]*.5
  var right=bounds[0]+bounds[1]*.5
  if left>cursor: partition(cursor,left,z,vertical)
  var center=bounds[0]
  var pos=Vector3(z,.395,center) if vertical else Vector3(center,.395,z)
  var size=Vector3(.12,.79,bounds[1]) if vertical else Vector3(bounds[1],.79,.12)
  block(self,pos,size,"7b9990",true)
  pos.y=2.735
  size.y=.33
  block(self,pos,size,"ded9c6",true)
  cursor=right
 if cursor<b: partition(cursor,b,z,vertical)

func pane(x,z,w,vertical=false):
 var n=Node3D.new()
 add_child(n)
 n.position=Vector3(x,0,z)
 if vertical: n.rotation.y=-PI/2
 var glass=block(n,Vector3(0,1.68,0),Vector3(w,1.78,.055),"abcadd",true,"阳台窗" if x>0 else "窗户")
 glass.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.material_override.albedo_color=Color(0.67,0.79,0.87,0.10)
 glass.material_override.roughness=0.32
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 glazing.append(glass)
 daylight.add_window(Vector3(x,2.12,z),Vector3.RIGHT if vertical else Vector3.BACK,w)
 for i in range(5):
  block(n,Vector3((i-2)*w/4,1.68,0),Vector3(.04,1.82,.19),IRON)
 block(n,Vector3(0,.79,0),Vector3(w,.08,.37),WHITE)
 block(n,Vector3(0,2.6,0),Vector3(w+.18,.06,.26),IRON)
 for i in [-1,1]:
  for j in range(4):
   block(n,Vector3(i*(w/2-.083*j),1.59,0),Vector3(.09,1.98,.27+.05*(j%2)),"38515e" if j%2 else "455f69")

func apartment():
 slab(3.2,0,6.4,10,"aaa696")
 slab(-2.8,-3.125,5.6,3.75,"ac9a81")
 slab(-6.15,0,4.3,2.5,"ac9a81")
 slab(-2,0,4,2.5,"a7a69d")
 slab(-2,3.125,4,3.75,"93adab")
 window_wall(-5.6,6.4,-5,[[-3.75,3.32],[3.2,5.85]])
 partition(-4,.97,5)
 partition(2.21,6.4,5)
 block(self,Vector3(1.59,2.56,5),Vector3(1.24,.68,.12),WHITE,true)
 slab(1.59,6.6,3.6,3.2,"898583")
 partition(5,8.2,-.21,true)
 partition(5,8.2,3.39,true)
 partition(-.21,3.39,8.2)
 add_child(entry)
 add_child(latch)
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=22050
 var samples=PackedByteArray()
 samples.resize(8800)
 for j in 4400:
  var t=float(j%2400)/22050.0
  samples.encode_s16(j*2,int(9500*exp(-62*t)*(sin(t*1160)+.48*sin(t*3850))))
 clip.data=samples
 latch.stream=clip
 partition(-5,5,6.4,true)
 window_wall(-5,-1.25,-5.6,[[-4.3,1.1]],true)
 partition(-5,-1.25,0,true)
 partition(1.25,5,0,true)
 partition(1.25,5,-4,true)
 window_wall(-1.25,1.25,-8.3,[[-.57,1.05]],true)
 window_wall(-8.3,-2.6,-1.25,[[-7.44,1.4]])
 partition(-1.4,0,-1.25)
 partition(-8.3,-2.7,1.25)
 partition(-1.5,0,1.25)
 partition(-1.25,-.6,-4,true)
 partition(.6,1.25,-4,true)
 doorway("大房间",-2,-1.25,false,-1,-1)
 doorway("小房间",-4,0,true,1,-1)
 doorway("卫浴",-2.1,1.25,false,1,-1)
 partition(-4,-2.85,3.55)
 partition(-1.65,-1.55,3.55)
 partition(1.25,1.56,-1.55,true)
 partition(2.76,3.55,-1.55,true)
 doorway("厕所",-2.25,3.55,false,1,-1)
 doorway("淋浴间",-1.55,2.16,true,-1,1)
 pane(3.2,-5,5.85)
 pane(-3.75,-5,3.32)
 pane(-5.6,-4.3,1.1,true)
 pane(-8.3,-.57,1.05,true)
 pane(-7.44,-1.25,1.4)
 block(self,Vector3(3.2,.35,-4.6),Vector3(6.17,.7,.67),"83969a",true,"阳台窗")
 for p in [Vector3(-5.05,.36,-4.45),Vector3(-7.75,.36,-.7)]:
  block(self,p,Vector3(.9,.72,.9),"93a2a1",true,"高台")
 bunk(.65,-3.1,"我","周插b")
 bunk(5.72,-3.1,"小猪子睿","Riceton")
 bunk(5.72,-.59,"alanfucker","nk喷人王")
 bunk(-.69,-3.17)
 bunk(-3.1,-4.34)
 get_child(get_child_count()-1).rotation.y=PI/2
 bunk(-6.42,.64)
 get_child(get_child_count()-1).rotation.y=PI/2
 block(entry,Vector3(1.59,1.11,5),Vector3(1.24,2.22,.14),"754f39",true,"入户门")
 tag(entry,Vector3(1.59,1.58,4.8),"208")
 block(entry,Vector3(2.01,1,4.78),Vector3(.15,.05,.12),"c3a258")
 tag(entry,Vector3(1.59,1.58,5.09),"208")
 block(entry,Vector3(2.01,1,5.1),Vector3(.15,.05,.12),"c3a258")
 block(self,Vector3(5.04,.43,4.54),Vector3(2.53,.86,.72),WHITE,true,"洗手台")
 block(self,Vector3(5.96,.43,3.52),Vector3(.69,.86,1.47),WHITE,true,"洗手台")
 for x in [4.4,5.31]:
  block(self,Vector3(x,.87,4.52),Vector3(.67,.03,.42),"7d9396")
  block(self,Vector3(x,1,4.78),Vector3(.06,.26,.08),IRON)
  block(self,Vector3(x,1.1,4.66),Vector3(.06,.06,.26),IRON)
 block(self,Vector3(-3.91,1.55,1.99),Vector3(.055,1.1,1.15),"8299a0",true,"镜子")
 block(self,Vector3(-3.51,.49,3.01),Vector3(.72,.98,.71),WHITE,true,"热水器")
 block(self,Vector3(-3.55,.22,4.39),Vector3(.65,.44,.48),WHITE,true,"卫浴")
 block(self,Vector3(-.14,1.31,2.97),Vector3(.08,1.6,.05),IRON)
 block(self,Vector3(-.32,2.11,2.97),Vector3(.42,.06,.25),IRON)
 block(self,Vector3(4.69,.25,-3.69),Vector3(.7,.5,.66),"387899",true,"蓝色零食箱")
 stain=block(self,Vector3(1.17,.007,-2.6),Vector3(.13,.01,.18),"602d23",true,"床脚")
 stain.hide()
 person(Vector3(-2.92,0,-.44),"485887",0)
 person(Vector3(3.1,0,-3.5),"ab8946",1).scale=Vector3(.86,.88,.86)
 person(Vector3(4.05,0,-2.55),"863e36",2)
 person(Vector3(-4.18,0,-2.33),"16191e",3)
 person(Vector3(1.09,0,2.68),"52766a",4)
 # Neither the corridor inside the apartment nor the external landing has a fixture.
 add_lamp("客厅灯",Vector3(2.8,2.6,2.5),5.2)
 add_lamp("客厅灯",Vector3(3,2.6,-2),5.2)
 add_lamp("大房间灯",Vector3(-2.8,2.6,-3.2),4.2)
 add_lamp("小房间灯",Vector3(-6.1,2.6,0),4.2)
 add_lamp("卫浴灯",Vector3(-2.7,2.6,2.44),4.0)
 add_lamp("卫浴灯",Vector3(-.8,2.6,3.3),3.6)
 add_lamp("卫浴灯",Vector3(-2.7,2.6,4.3),3.6)

func add_lamp(id,pos,radius):
 var light=OmniLight3D.new()
 add_child(light)
 light.position=pos
 light.omni_range=radius
 light.shadow_enabled=true
 light.light_energy=1.4
 lamps.append(light)
 light_groups[id].append(light)
 block(self,pos+Vector3(0,.22,0),Vector3(.97,.05,.15),"ffffff")

# Switch plate is solid and ray-pickable; the rocker indicates the circuit state.
func add_light_switch(id,pos,normal):
 var base=Node3D.new()
 add_child(base)
 base.position=pos
 base.basis=Basis.looking_at(-normal)
 block(base,Vector3.ZERO,Vector3(.21,.29,.07),WHITE,true,id)
 var rocker=block(base,Vector3(0,0,.045),Vector3(.13,.15,.035),IRON)
 light_switches[id]=rocker
 tag(base,Vector3(0,.29,.1),id)


const FOOD=["桶装泡面","袋装竹笋","鱼豆腐"]
var stock=[2,1,2]
var selected=2
var talk=-1
var social=preload("res://social.gd").new()
var share_offer={}
var minutes=990.0
var loot
var stride=0.0
var routines=[]
var saved_poses=[]
var daylight = preload("res://daylight.gd").new()
var glazing=[]
var world=WorldEnvironment.new()
const BEDS=[Vector3(.65,.66*BUNK_SCALE.y,-3.1),Vector3(5.72,1.78*BUNK_SCALE.y,-3.1),Vector3(5.72,.66*BUNK_SCALE.y,-3.1),Vector3(5.72,1.78*BUNK_SCALE.y,-.59),Vector3(5.72,.66*BUNK_SCALE.y,-.59)]

func setup_day():
 add_child(world)
 world.environment=Environment.new()
 world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 daylight.setup(world.environment)
 add_light_switch("客厅灯",Vector3(2.56,1.37,4.89),Vector3.FORWARD)
 add_light_switch("大房间灯",Vector3(-.85,1.37,-1.35),Vector3.FORWARD)
 add_light_switch("小房间灯",Vector3(-4.65,1.37,-1.15),Vector3.BACK)
 add_light_switch("卫浴灯",Vector3(-.85,1.37,1.15),Vector3.FORWARD)
 loot=Node3D.new()
 add_child(loot)
 block(loot,Vector3(4.13,.99,4.32),Vector3(.19,.22,.09),"c56937",true,"遗落的钥匙扣")
 tag(loot,Vector3(4.13,1.23,4.32),"钥匙扣")
 # Small deterministic activity loops: duration is real seconds (the game
 # clock still supplies 3 game minutes per second). Bed assignments unchanged.
 var plans=[
  [[-2.92,-.44,"idle",2.0],[-1.3,.5,"idle",2.0],[1.24,1.6,"math",8.0],[1.85,-.42,"idle",2.0]],
  [[3.1,-3.5,"phone",5.0],[1.86,-3.42,"snack",4.0],[2.02,-2.02,"phone",6.0],[3.05,-2.45,"idle",2.0]],
  [[4.05,-2.55,"snack",3.0],[4.32,-1.42,"idle",2.0],[3.25,-.55,"phone",4.0],[3.87,-1.6,"idle",2.0]],
  [[-4.18,-2.33,"phone",3.5],[-3.65,-3.14,"idle",1.5],[-1.85,-2.85,"phone_seated",7.0],[-5.15,-.25,"phone",10.0],[-5.5,.0,"idle",3.0]],
  [[1.09,2.68,"idle",2.5],[2.32,1.38,"idle",2.0],[2.41,-.48,"phone",3.0],[.63,.14,"idle",2.0],[4.4,3.65,"wash",5.0]]]
 for i in range(5):
  var route=[]
  var actions=[]
  for step in plans[i]:
   route.append(Vector2(step[0],step[1]))
   actions.append([step[2],step[3]])
  routines.append({"route":route,"actions":actions,"index":1,"wait":float(actions[0][1]),"activity":actions[0][0],"phase":0.0,"retry":0.0,"blocked":0.0,"path":[]})
 # Seats at two rest points
 for p in [Vector3(1.24,0,1.6),Vector3(-1.85,0,-2.85)]:
  block(self,p+Vector3.UP*.42,Vector3(.43,.07,.43),"89643f",true,"木凳")
  for x in [-.16,.16]:
   for z in [-.16,.16]:
    block(self,p+Vector3(x,.2,z),Vector3(.035,.4,.035),IRON)
 lighting()

func lighting():
 daylight.apply(minutes,mode=="night" or mode=="dead")
 for id in light_groups:
  var on=light_states[id]
  for light in light_groups[id]:
   light.light_energy=(.16 if mode=="night" or mode=="dead" else 1.4) if on else 0.0
   light.visible=on
  if light_switches.has(id):
   light_switches[id].rotation.x=.16 if on else -.16

func pose(n,swing,seated=false):
 for k in range(2):
  var side=k*2-1
  var leg=n.get_child(k*4)
  var shoe=n.get_child(k*4+1)
  var arm=n.get_child(k*4+2)
  var hand=n.get_child(k*4+3)
  var a=swing*side
  leg.rotation.x=-a
  leg.position=Vector3(.11*side,.81-.4*cos(a),.4*sin(a))
  shoe.position=Vector3(.11*side,.81-.74*cos(a),.04+.74*sin(a))
  arm.rotation.x=a*.8
  arm.position=Vector3(.28*side,1.03,-.29*sin(arm.rotation.x))
  hand.position=Vector3(.28*side,.71,-.6*sin(arm.rotation.x))
  if seated:
   leg.rotation.x=-PI/2
   leg.position=Vector3(.11*side,.84,.19)
   leg.scale.y=.53
   shoe.position=Vector3(.11*side,.47,.42)
  else: leg.scale.y=1
 for child in n.get_children():
  if child is MeshInstance3D and child.has_meta("shin"): child.visible=seated
  if child.has_meta("activity_prop"): child.hide()

# Build one walkable grid from the actual collision geometry, not a room
# boundary guessed for each character. Door panels are checked while walking.
func build_npc_grid():
 nav_grid=AStarGrid2D.new()
 nav_grid.region=Rect2i(-42,-25,75,51)
 nav_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 nav_grid.update()
 var excluded:Array[RID]=[player.get_rid()]
 for n in actors:
  for body in n.find_children("*","StaticBody3D",true,false): excluded.append(body.get_rid())
 for d in doors.values():
  for body in d.leaf.find_children("*","StaticBody3D",true,false): excluded.append(body.get_rid())
 # Existing stools are intentional activity destinations.
 for body in get_children():
  if body is StaticBody3D and body.get_meta("id","")=="木凳": excluded.append(body.get_rid())
 var shape=BoxShape3D.new()
 shape.size=Vector3(.52,1.6,.52)
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=shape
 q.exclude=excluded
 for x in range(-42,33):
  for z in range(-25,26):
   var tile=Vector2i(x,z)
   var pos=Vector2(tile)*NAV_CELL
   var on_floor=false
   for floor_area in NPC_FLOORS:
    if floor_area.has_point(pos): on_floor=true; break
   if not on_floor:
    nav_grid.set_point_solid(tile)
    continue
   q.transform=Transform3D(Basis(),Vector3(pos.x,.88,pos.y))
   if not get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():
    nav_grid.set_point_solid(tile)

func nav_cell(p):
 return Vector2i((Vector2(p.x,p.z)/NAV_CELL).round())

func reroute(i,n,pt):
 if nav_grid==null: build_npc_grid()
 var origin=nav_cell(n.position)
 var dest=Vector2i((pt/NAV_CELL).round())
 if not nav_grid.region.has_point(origin) or not nav_grid.region.has_point(dest): return []
 if nav_grid.is_point_solid(origin) or nav_grid.is_point_solid(dest): return []
 # Dynamic occupancy is temporary: restore the static grid after each search.
 var changed=[]
 for body in [player]+actors:
  if body==n or (missing and body==actors[0]): continue
  var center=Vector2(body.position.x,body.position.z)/NAV_CELL
  for x in range(-3,4):
   for z in range(-3,4):
    var tile=Vector2i(center.round())+Vector2i(x,z)
    if tile!=origin and nav_grid.region.has_point(tile) and Vector2(tile).distance_to(center)<3.2 and not nav_grid.is_point_solid(tile):
     nav_grid.set_point_solid(tile)
     changed.append(tile)
 var result=[]
 if not nav_grid.is_point_solid(dest):
  for tile in nav_grid.get_id_path(origin,dest):
   if tile!=origin: result.append(Vector3(tile.x*NAV_CELL,0,tile.y*NAV_CELL))
  if origin==dest or not result.is_empty(): result.append(Vector3(pt.x,0,pt.y))
 for tile in changed: nav_grid.set_point_solid(tile,false)
 return result

func activity_pose(i):
 var n=actors[i]
 var r=routines[i]
 var kind=r.activity
 var seat=kind in ["math","phone_seated"]
 n.position.y=-.36 if seat else 0.
 if seat: n.rotation.y=PI
 pose(n,0,seat)
 var prop_kind="phone" if kind=="phone_seated" else kind
 if kind=="wash":
  n.rotation.y=0.0
 if activity_props[i].has(prop_kind) or kind=="wash":
  for k in range(2):
   var side=k*2-1
   var arm=n.get_child(k*4+2)
   var hand=n.get_child(k*4+3)
   arm.rotation.x=-1.0
   arm.position.z=.22
   hand.position=Vector3(.14*side,1.04,.42)
   if kind=="wash":
    hand.position.x+=.035*sin(r.phase+side*PI/2)
    hand.position.z+=.025*cos(r.phase)
   elif prop_kind=="phone" and k==1:
    hand.position.y+=.012*sin(r.phase)
  if activity_props[i].has(prop_kind): activity_props[i][prop_kind].show()

func npc_door_wait(n,path):
 for id in ["大房间","小房间","卫浴"]:
  var d=doors[id]
  var start=d.frame.to_local(n.position)
  if abs(start.z)>.85 or abs(start.x)>.85: continue
  var a=start
  var crosses=false
  for j in range(mini(path.size(),8)):
   var b=d.frame.to_local(path[j])
   if a.z*b.z<=0 and abs(a.z-b.z)>.001:
    var crossing_x=lerpf(a.x,b.x,a.z/(a.z-b.z))
    if abs(crossing_x)<.56:
     crosses=true
     break
   a=b
  if not crosses: continue
  if not d.open:
   toggle(id,true)
   if d.open: auto_doors[id]=1.0
   return true
  if d.busy: return true
 return false

func close_npc_doors(dt):
 for id in auto_doors.keys():
  var d=doors[id]
  if not d.open:
   auto_doors.erase(id)
   continue
  if d.busy: continue
  var occupied=false
  for n in [player]+actors:
   var local=d.frame.to_local(n.position)
   if abs(local.z)<1.05 and abs(local.x)<1.05:
    occupied=true
    break
  if occupied:
   auto_doors[id]=1.0
   continue
  auto_doors[id]-=dt
  if auto_doors[id]<=0:
   toggle(id,true)
   if not d.open: auto_doors.erase(id)

func patrol(dt):
 for i in range(actors.size()):
  if i==0 and missing: continue
  var n=actors[i]
  var r=routines[i]
  if i in hold or (not share_offer.is_empty() and share_offer.get("person",-1)==i):
   pose(n,0,n.position.y<-.1)
   continue
  if r.wait>0:
   r.wait=maxf(0,r.wait-dt)
   r.phase+=dt*4.0
   activity_pose(i)
   continue
  n.position.y=0
  r.activity="walk"
  var pt=r.route[r.index]
  var target=Vector3(pt.x,0,pt.y)
  if target.distance_to(n.position)<.04:
   r.path.clear()
   var task=r.actions[r.index]
   r.activity=task[0]
   r.wait=float(task[1])*(1.35 if minutes>=1230 and r.activity in ["math","phone","phone_seated","idle"] else 1.0)
   r.index=(r.index+1)%r.route.size()
   r.blocked=0.0
   activity_pose(i)
   continue
  if r.retry>0:
   r.retry=maxf(0,r.retry-dt)
   pose(n,0)
   continue
  if r.path.is_empty():
   r.path=reroute(i,n,pt)
   if r.path.is_empty():
    r.retry=.45
    r.blocked+=.45
    # Temporary congestion cannot freeze a person forever.
    if r.blocked>=5.0:
     r.index=(r.index+1)%r.route.size()
     r.blocked=0.0
    pose(n,0)
    continue
  var next=r.path[0]
  var delta=next-n.position
  if delta.length()<.025:
   r.path.pop_front()
   continue
  if npc_door_wait(n,r.path):
   pose(n,0)
   continue
  var dir=delta.normalized()
  var blocked=false
  for other in [player]+actors:
   if other==n or (missing and other==actors[0]): continue
   var gap=Vector3(other.position.x-n.position.x,0,other.position.z-n.position.z)
   if gap.length()<.65 and gap.dot(dir)>0:
    blocked=true
    break
  if blocked:
   pose(n,0)
   r.path.clear()
   r.retry=.35
   r.blocked+=.35
   if r.blocked>=5:
    r.index=(r.index+1)%r.route.size()
    r.blocked=0.0
   continue
  n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.z),min(1.0,dt*7))
  n.position+=dir*min(delta.length(),dt*(.73+float(i)*.025))
  r.phase+=dt*6
  r.blocked=0.0
  pose(n,.34*sin(r.phase))
 close_npc_doors(dt)

func bedtime():
 saved_poses.clear()
 for i in range(actors.size()):
  if missing and i==0: continue
  var n=actors[i]
  saved_poses.append([n,n.transform])
  pose(n,0)
  n.position=BEDS[i]+Vector3(0,.14,.85*BUNK_SCALE.z)
  n.rotation=Vector3(-PI/2,0,0)
  for child in n.get_children():
   if child is Label3D: child.hide()
 mode="night"
 elapsed=0
 lighting()

func show_inventory():
 var lines="208     /     随身物品                       B   收起\n\n"
 for i in range(3):
  lines+=("%s   %d     %s     × %d\n\n"%[">" if selected==i else "  ",i+1,FOOD[i],stock[i]])
 lines+="钥匙扣    "+("未拾取" if is_instance_valid(loot) else "已收好")
 hud.text=lines+"\n\n按 1 / 2 / 3 选择要分享的食物。"

func menu(e):
 if mode=="night" and not danger:
  if e.keycode==KEY_Q: resume_room()
  if e.keycode==KEY_T:
   danger=true
   elapsed=0
  return true
 if mode=="bed":
  if e.keycode==KEY_E: bedtime()
  if e.keycode in [KEY_Q,KEY_ESCAPE]: resume_room()
  return true
 if mode in ["bag","talk","walk"] and e.keycode in [KEY_1,KEY_2,KEY_3]:
  selected=e.keycode-KEY_1
  return true
 if mode=="talk":
  match e.keycode:
   KEY_C:
    msg=social.chat(talk)
   KEY_R:
    ask_snack(talk)
   KEY_F:
    interact(PEOPLE[talk],true)
   KEY_ESCAPE,KEY_Q,KEY_E:
    mode="walk"
    talk=-1
  return true
 if e.keycode==KEY_B and mode in ["walk","bag"]:
  mode="bag" if mode=="walk" else "walk"
  return true
 if mode in ["book","bag"] and e.keycode==KEY_ESCAPE:
  mode="walk"
  return true
 return false

func _ready():
 get_window().title="208 · 公寓 "+BUILD_VERSION
 font.font_names=PackedStringArray(["Microsoft YaHei","SimHei","Noto Sans CJK SC"])
 add_child(daylight)
 apartment()
 setup_day()
 avatar=person(Vector3.ZERO,"395f61",-1)
 add_child(player)
 player.position=Vector3(1.59,0,6.85)
 var col=CollisionShape3D.new()
 col.shape=CapsuleShape3D.new()
 col.shape.radius=.22
 col.shape.height=1.75
 col.position.y=.88
 player.add_child(col)
 add_child(cam)
 cam.near=.035
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(shade)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 shade.hide()
 layer.add_child(hud)
 hud.position=Vector2(32,28)
 hud.add_theme_font_override("font",font)
 hud.add_theme_font_size_override("font_size",21)
 hud.add_theme_constant_override("outline_size",6)
 hud.add_theme_color_override("font_outline_color",Color("121b21"))
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 var dot=Label.new()
 layer.add_child(dot)
 dot.text="+"
 dot.position=Vector2(635,347)
 layer.move_child(dot,0)
 face=Node3D.new()
 cam.add_child(face)
 face.position=Vector3(0,0,-.68)
 block(face,Vector3.ZERO,Vector3(.49,.56,.33),"944e40")
 block(face,Vector3(0,-.08,.2),Vector3(.27,.16,.13),"de9581")
 for j in [-1,1]:
  block(face,Vector3(.12*j,.07,.17),Vector3(.11,.09,.02),"160e10")
  block(face,Vector3(.06*j,-.08,.27),Vector3(.036,.06,.02),"24151b")
  block(face,Vector3(.2*j,.29,0),Vector3(.12,.16,.15),"a56953")
 face.hide()

func note(s):
 msg=s
 if not notes.has(s): notes.append(s)

var latch=AudioStreamPlayer.new()
var entry=Node3D.new()
var opened=false
var inside=false
var checked=false
var taught={}
var tip=""
var ttl=0.0
var danger=false
func needs_morning_check(first_missing):
 return first_missing and inside and not checked

signal future_action(kind, data)
func window_attempt(action):
 if action in ["observe","tap","break_attempt"]: future_action.emit("window",action)
func phone_local(action):
 future_action.emit("phone_local",action)
func pending_world_state():
 return {"checked":checked,"inside":inside,"events":done.duplicate(),"received":received.duplicate(true),"mood":mood.duplicate(),"minutes":minutes,"stock":stock.duplicate(),"notes":notes.duplicate(),"npc_stock":social.npc_stock.duplicate(true),"relations":social.relation.duplicate(),"share_offer":share_offer.duplicate()}
var phone={"online":false,"signal_state":null,"inbox":[]}
var received=[[0,0,0],[0,0,0],[0,0,0],[0,0,0],[0,0,0]]
var mood=[]
var done={}
var active=""
var lines=[]
var hold=[]
var timer=0.0
var caption=""
var speaker=-1
var offer=false

func play_event(key,participants,script):
 active=key
 done[key]=true
 hold=participants
 lines=script
 timer=0
 caption=""
 if key=="E03": offer=true

func finish():
 active=""
 hold=[]
 lines=[]
 caption=""
 timer=1.2
 speaker=-1

func answer(reason):
 if not offer: return
 offer=false
 mood.append(reason)
 if reason=="refuse": social.change(2,-1)
 elif reason=="none": social.change(2,-1)
 msg={"none":"Riceton   行吧，我再问问别人。","refuse":"Riceton   ……行，你留着吧。","leave":"他把伸出来的手收回去了。","give":"Riceton   谢了啊。"}[reason]
 finish()

func near(i,j,r):
 return is_instance_valid(actors[i]) and is_instance_valid(actors[j]) and actors[i].position.distance_to(actors[j].position)<r

func daily(dt):
 if not share_offer.is_empty():
  if minutes>=share_offer.until or not actor_in_reach(share_offer.person,3.0):
   share_offer.clear()
  else: return
 timer-=dt
 var dist=actors[2].position.distance_to(player.position)
 if offer and dist>3.4:
  answer("leave")
  return
 if timer>0: return
 if active!="":
  if lines.is_empty():
   if offer: answer("leave")
   else: finish()
   return
  if active=="E02" and lines.size()==1:
   actors[2].rotation.y=atan2(actors[4].position.x-actors[2].position.x,actors[4].position.z-actors[2].position.z)
  var line=lines.pop_front()
  speaker=line[0]
  caption=PEOPLE[speaker]+"   "+line[1]
  timer=9 if offer else 2.4
  return
 if minutes>=1320 or day!=1: return
 if not done.has("E03") and not gift and dist<2.3 and player.position.x>0:
  play_event("E03",[2],[[2,"你带吃的没？给我来点。"]])
 elif not done.has("E02") and near(0,4,3) and near(0,2,3.2) and routines[2].wait<=0:
  play_event("E02",[0,4,2],[[0,"我跟你说，他今天在班里……"],[0,"……"],[2,"哎，明天体育课还踢不踢？"]])
 elif not done.has("E01") and near(0,4,2.8):
  play_event("E01",[0,4],[[4,"我了，今天那数学题谁做出来了？"],[0,"那题不纯送分吗？"],[4,"扎啤，你英语考多少来着？"],[0,"滚。"]])
 elif not done.has("E04") and near(1,2,2.4):
  play_event("E04",[1,2],[[2,"子睿，来陪我打会游戏。"],[1,"等一下，我这把还没打完。"],[2,"你箱子里还有啥吃的？给我拿点。"]])
 else:
  maybe_share()

func reply_key(code):
 if not share_offer.is_empty():
  if code==KEY_Y:
   if actor_in_reach(share_offer.person,3.0) and social.accept_offer(share_offer.person,share_offer.item):
    stock[share_offer.item]+=1
    msg="你收下了"+FOOD[share_offer.item]+"。"
   else: msg="他已经走开了。"
   share_offer.clear()
   return true
  if code in [KEY_N,KEY_Q]:
   msg="小猪子睿把零食收回去了。"
   share_offer.clear()
   return true
 if active=="E01" and code==KEY_G and player.position.distance_to(actors[4].position)<4:
  msg="我   别问了，英语卷子还在我书包里压着呢。"
  lines=[[4,"我了，你俩还挺讲义气。"]]
  return true
 if not offer: return false
 match code:
  KEY_F: interact("Riceton",true)
  KEY_N: answer("none")
  KEY_X: answer("refuse")
  KEY_Q: answer("leave")
  _: return false
 return true

func ambient_text():
 if not share_offer.is_empty():
  return "小猪子睿   要不要来一份"+FOOD[share_offer.item]+"？    Y 收下 / N 不用了"
 if speaker<0 or player.position.distance_to(actors[speaker].position)>4.6: return ""
 if offer: return caption+"     F 给  /  N 没有  /  X 拒绝  /  Q 离开"
 return caption+("    G 插话" if active=="E01" and player.position.distance_to(actors[4].position)<4 else "")

func crossing():
 if opened and not inside and player.position.z<4.54:
  inside=true
  opened=false
  entry.position.y=0
  latch.play()
  msg="门在身后合上了。"
  var hello=[[4,"我了，你可算回来了！今天球踢得咋样？"]]
  if near(0,4,4.4) and routines[0].wait>0: hello.append([0,"先把鞋换了啊。"])
  play_event("hello",[4,0] if hello.size()>1 else [4],hello)
  daily(0)

func advance(dt):
 if not inside or mode!="walk" or daylight.preview_index>=0: return
 minutes=min(1379.0,minutes+dt*3.0)
 lighting()
 patrol(dt)
 daily(dt)

func teach(key,line):
 if not taught.has(key):
  taught[key]=true
  tip=line
  ttl=4

func ask_snack(i):
 var result=social.ask(i,selected,minutes,routines[i].activity)
 msg=result.line
 if result.ok:
  stock[selected]+=1
  msg+="（获得 "+FOOD[selected]+"）"

func maybe_share():
 if social.offered_today or minutes<1080 or offer: return
 if not (done.has("E01") and done.has("E02") and done.has("E04")): return
 if routines[1].wait<=0 or social.relation[1]<0 or not actor_in_reach(1,2.4): return
 for item in [2,1,0]:
  if social.npc_stock[1][item]>0:
   social.offered_today=true
   share_offer={"person":1,"item":item,"until":minutes+18.0}
   return

# A small aim assist for nearby characters: seated/short characters are
# targetable without pixel-perfect aim, but walls and doors still block it.
func actor_visible_from(i,eye):
 if missing and i==0: return false
 var n=actors[i]
 for h in [1.35,.9,1.6]:
  var target=n.to_global(Vector3(0,h,0))
  var hit=ray(eye,target)
  if hit and hit.collider.get_meta("id","")==PEOPLE[i]: return true
 return false

func actor_in_reach(i,dist):
 var eye=player.position+Vector3.UP*1.59
 return player.position.distance_to(actors[i].position)<=dist and actor_visible_from(i,eye)

func nearby_npc_focus(eye,forward):
 var best=""
 var best_score=-INF
 for i in range(actors.size()):
  var delta=actors[i].to_global(Vector3(0,1.35,0))-eye
  if delta.length()>2.45 or delta.length()<.1: continue
  var alignment=forward.dot(delta.normalized())
  if alignment<.88 or not actor_visible_from(i,eye): continue
  var score=alignment-delta.length()*.035
  if score>best_score:
   best_score=score
   best=PEOPLE[i]
 return best

func interact(id,share):
 if id=="入户门":
  if inside:
   checked=true
   latch.play()
   msg="咔哒。把手压到底，又弹了回来。"
   entry.position.z=.015
   create_tween().tween_property(entry,"position:z",0.0,.17)
  elif not opened:
   opened=true
   entry.position.y=3.2
   msg="门开了。"
  return
 if not inside: return
 if light_states.has(id):
  if share: return
  light_states[id]=not light_states[id]
  lighting()
  msg=id+("已打开" if light_states[id] else "已关闭")
  return
 if id=="遗落的钥匙扣" and is_instance_valid(loot):
  loot.queue_free()
  loot=null
  note("现场  /  洗手台上捡到一枚褪色的钥匙扣。")
  return
 if doors.has(id):
  if not share: toggle(id)
  return
 if id in PEOPLE:
  var i=PEOPLE.find(id)
  if missing and i==0: return
  if not share:
   if offer and i==2:
    msg="你带吃的没？给我来点。"
    return
   if not share_offer.is_empty() and share_offer.person==i:
    msg="Y 收下零食 / N 不用了"
    return
   pose(actors[i],0,actors[i].position.y<-.1)
   if actors[i].position.y>=-.1:
    var toward=player.position-actors[i].position
    if Vector2(toward.x,toward.z).length()>.1: actors[i].rotation.y=atan2(toward.x,toward.z)
   mode="talk"
   talk=i
   social.reset_chat(i)
   msg=social.greet(i,minutes,routines[i].activity,CHAT[i])
  else:
   var result=social.give(i,selected,minutes,stock[selected]>0)
   msg=result.line
   if not result.ok: return
   received[i][selected]+=1
   stock[selected]-=1
   if i==2:
    gift=true
    if offer: answer("give")
    else: mood.append("give")
 elif id.begins_with("我"):
  if offer: answer("leave")
  share_offer.clear()
  checkpoint={"notes":notes.duplicate(),"p":player.position,"yaw":player.rotation.y,"pitch":pitch,"third":third}
  mode="bed"
  elapsed=0
 elif id=="床脚" and missing: note("现场  /  梯子后面有几滴暗红的东西。")
 elif id=="蓝色零食箱": note("现场  /  透明箱盖下压着一角面膜包装。")
 elif id in ["阳台窗","窗户"]: window_attempt("observe"); msg="隔着玻璃望出去。"
 elif id!="": msg=id

func resume_room():
 for item in saved_poses:
  item[0].transform=item[1]
  for child in item[0].get_children():
   if child is Label3D: child.show()
 saved_poses.clear()
 player.position=checkpoint.p
 player.rotation.y=checkpoint.yaw
 pitch=checkpoint.pitch
 third=checkpoint.third
 face.hide()
 mode="walk"
 lighting()

func _input(e):
 if e is InputEventMouseMotion and mode=="walk" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  player.rotate_y(-e.relative.x*.0025)
  pitch=clamp(pitch-e.relative.y*.0025,-1.35,1.2)
 if e is InputEventMouseButton and e.pressed: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 if not (e is InputEventKey and e.pressed and not e.echo): return
 # Lighting inspection changes neither clock nor story. Movement and existing
 # room-light/door controls remain available for comparison.
 if mode=="walk" and inside and not danger:
  if e.keycode==KEY_F9:
   daylight.next_preview()
   lighting()
   return
  if e.keycode==KEY_F10:
   daylight.end_preview()
   lighting()
   return
  if daylight.preview_index>=0:
   if e.keycode==KEY_V: third=not third
   if e.keycode==KEY_E and (doors.has(focus) or light_states.has(focus)): interact(focus,false)
   if e.keycode==KEY_ESCAPE: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
   return
 if danger and e.keycode in [KEY_B,KEY_J]: return
 if mode=="walk" and reply_key(e.keycode): return
 if menu(e): return
 if e.keycode==KEY_ESCAPE:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if mode=="dead" and e.keycode==KEY_R:
  notes=checkpoint.notes.duplicate()
  resume_room()
  msg="又回到了上床之前。"
  return
 if e.keycode==KEY_J and mode in ["walk","book"]:
  mode="walk" if mode=="book" else "book"
  return
 if mode!="walk": return
 if e.keycode==KEY_V: third=not third
 if e.keycode in [KEY_E,KEY_F]: interact(focus,e.keycode==KEY_F)

func ray(a,b):
 var q=PhysicsRayQueryParameters3D.create(a,b)
 q.exclude=[player.get_rid()]
 return get_world_3d().direct_space_state.intersect_ray(q)

func night(dt,closed):
 elapsed+=dt
 shade.visible=closed
 shade.color=Color.BLACK
 cam.position=UPPER_BED_VIEW-Vector3.UP*.03
 cam.rotation=Vector3(-.14,-PI/2,0)
 avatar.hide()
 hud.text="晚间交接点    /    右键闭眼     Q 返回上床前     T 旧版危险测试"
 if not danger: return
 hud.text="独立测试   /   按住右键闭眼"
 face.visible=elapsed>2.8
 if elapsed>5 and not closed:
  mode="dead"
  danger=false
  return
 if elapsed>8:
  danger=false
  resume_room()

func _physics_process(dt):
 shade.visible=mode in ["book","dead","bag","talk"]
 shade.color=Color("101c24f5")
 if mode=="bed":
  elapsed=min(elapsed+dt,1.0)
  var t=smoothstep(0,1,elapsed)
  avatar.hide()
  cam.position=(checkpoint.p+Vector3.UP*1.59).lerp(UPPER_BED_VIEW,t)
  cam.rotation=Vector3(-.14,-PI/2,0)
  hud.text="208    /    上铺        E  入睡      Q  下床"
  return
 if mode=="bag":
  show_inventory()
  return
 if mode=="talk":
  shade.color=Color("0a141ec5")
  hud.text="\n\n\n\n     208   /   "+PEOPLE[talk]+"\n\n     "+msg+"\n\n     1 2 3   换食物      F   分享  "+FOOD[selected]+"  × "+str(stock[selected])+"         E   离开"
  return
 if mode=="book":
  hud.text="208   /   观察记录                              J   合上\n\n"+("\n\n".join(notes) if notes else "还没写下什么。")
  return
 if mode=="dead":
  shade.color=Color("230f12")
  hud.text="\n\n\n\n\n                23:00    /    床架停止了晃动。\n\n                R    回到上床前"
  return
 if mode=="night":
  night(dt,Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))
  return
 advance(dt)
 ttl-=dt
 var duck=Input.is_key_pressed(KEY_CTRL)
 var axis=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 player.velocity=player.basis*axis.normalized()*(1.1 if duck else (3.7 if Input.is_key_pressed(KEY_SHIFT) else 2.1))
 player.velocity.y=-1
 player.move_and_slide()
 crossing()
 var eye=player.position+Vector3.UP*(1.1 if duck else 1.59)
 cam.rotation=Vector3(pitch,player.rotation.y,0)
 var f=-cam.basis.z
 cam.position=eye
 if third:
  var dest=eye-f*1.65+Vector3.UP*.16+cam.basis.x*.32
  var hit=ray(eye,dest)
  var distance=eye.distance_to(dest)
  for offset in [Vector3.ZERO,cam.basis.x*.12,-cam.basis.x*.12,Vector3.UP*.1]:
   hit=ray(eye,dest+offset)
   if hit: distance=min(distance,max(0,eye.distance_to(hit.position)-.19))
  cam.position=eye.move_toward(dest,distance)
 avatar.visible=third and cam.position.distance_to(eye)>.45
 avatar.position=player.position
 avatar.rotation.y=player.rotation.y+PI
 if axis.length()>0: stride+=dt*player.velocity.length()*3.4
 pose(avatar,.38*sin(stride) if axis.length()>0 else 0.0)
 avatar.scale.y=.69 if duck else 1.0
 # Keep the shoulder camera reticle aligned, while checking reach from the eyes.
 var reach=eye+f*2.4
 if avatar.visible:
  var pick=ray(cam.position,cam.position+f*(2.4+cam.position.distance_to(eye)))
  if pick: reach=eye+eye.direction_to(pick.position)*min(2.4,eye.distance_to(pick.position)+.04)
 var h=ray(eye,reach)
 focus=h.collider.get_meta("id","") if h else ""
 if focus=="":
  focus=nearby_npc_focus(eye,f)
 if focus=="":
  for key in doors:
   var d=doors[key]
   var v=d.frame.to_local(eye)
   var dir=d.frame.basis.inverse()*f
   if d.open and abs(v.z)<1.45 and abs(v.x)<.83 and abs(dir.z)>.55 and v.z*dir.z<0:
    focus=key
 if focus in PEOPLE:
  tip="E 交谈    F 分享选中食物"
  ttl=.2
 elif focus=="遗落的钥匙扣": teach("loot","E 拾取")
 elif focus.begins_with("我"): teach("bed","E 上床")
 elif focus=="入户门" or doors.has(focus): teach("door","E 操作门")
 elif light_states.has(focus): teach("light","E 开关灯")
 elif focus!="": teach("use","E 互动")
 hud.text="208   /   %02d:%02d     %s     B 背包    J 手册\n%s\n%s\n%s"%[int(minutes/60),int(minutes)%60,FOOD[selected],focus,msg,tip if ttl>0 else ""]
 if daylight.preview_index>=0:
  hud.text+="\n\n光照预览 %02d:%02d  |  F9 下一时段  F10 返回正常时间"%[int(daylight.displayed_minutes/60),int(daylight.displayed_minutes)%60]
 else:
  hud.text+="\n\n"+ambient_text()
