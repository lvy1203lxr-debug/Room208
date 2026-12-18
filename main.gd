extends Node3D
const BUILD_VERSION="V0.4.1d"
const IRON="34464b"
const WHITE="e3e2d0"
const BUNK_SCALE=Vector3(1.04/.9,1.10,2.12/1.94)
const BUNK_SIZE=Vector3(1.04,2.20,2.12)
const UPPER_BED_VIEW=Vector3(.65,2.18*BUNK_SCALE.y,-3.2)
var bunks=[]
const PEOPLE=["周插b","小猪子睿","Riceton","alanfucker","nk喷人王"]
const CHAT=["这题我能算三种解法。英语题？我能蒙四个答案。","你先玩，我这关就差一分。","我放在窗户边那箱吃的，别乱翻。","耳机没开。我就是懒得摘。","明天踢球？你守门，这回别躲球了。"]
const INFO=["他说白天肯定没事。","他每次都说只拿一片，最后连袋子都拿走。","","昨晚我听到床梯响，睁眼就看见他站在那儿。","我闭眼装睡，过了一会儿，那脚步声就远了。"]
var player=CharacterBody3D.new()
var cam=Camera3D.new()
var hud=Label.new()
var shade=ColorRect.new()
var avatar
var actors=[]
var notes=[]
var allies=[]
var lamps=[]
var light_groups={"客厅灯":[],"大房间灯":[],"小房间灯":[],"卫浴灯":[]}
var light_states={"客厅灯":true,"大房间灯":true,"小房间灯":true,"卫浴灯":true}
var light_switches={}
var doorway_spill={}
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

func toggle(id):
 var d=doors[id]
 if d.busy: return
 var local=d.frame.to_local(player.position)
 if abs(local.z-d.leaf.position.z)<.34 and local.x*d.slide>(-1.48 if id=="小房间" else -.85) and local.x*d.slide<1.95:
  msg="先离门板远一点。"
  return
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
 msg=id+("已打开" if d.open else "已关闭")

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
 add_lamp("大房间灯",Vector3(-2.8,2.6,-3.2),3.6)
 add_lamp("小房间灯",Vector3(-6.1,2.6,0),3.6)
 add_lamp("卫浴灯",Vector3(-2.7,2.6,2.44),3.6)
 add_lamp("卫浴灯",Vector3(-.8,2.6,3.3),3.6)
 add_lamp("卫浴灯",Vector3(-2.7,2.6,4.3),3.6)

# Soft spill is a local approximation to room-light bounce through an
# open doorway. Not a corridor fixture and never independently powered.
func setup_doorway_spill():
 for id in ["大房间","小房间","卫浴"]:
  var d=doors[id]
  var outward=-signf(d.leaf.position.z)
  var fill=SpotLight3D.new()
  d.frame.add_child(fill)
  fill.position=Vector3(0,1.72,outward*.19)
  fill.basis=Basis.looking_at(Vector3(0,-.58,outward).normalized())
  fill.spot_range=4.4
  fill.spot_angle=56
  fill.spot_attenuation=1.0
  fill.spot_angle_attenuation=.7
  fill.shadow_enabled=true
  fill.shadow_bias=.08
  fill.light_energy=0.0
  fill.hide()
  doorway_spill[id]=fill

# Read physical panel travel, not the target open flag, so light ramps
# through the moving aperture. This also works while F9 pauses game time.
func doorway_openness(id):
 var d=doors[id]
 if id=="小房间":
  var panels=d.leaf.get_children()
  return clampf((absf(panels[1].position.x-panels[0].position.x)-.55)/1.15,0.0,1.0)
 return clampf(absf(d.leaf.position.x)/1.14,0.0,1.0)

func update_doorway_spill():
 for id in doorway_spill:
  var d=doors[id]
  var fill=doorway_spill[id]
  var openness=doorway_openness(id)
  if openness<.005: openness=0.0
  # Single sliding doors uncover their aperture from the opposite side.
  fill.position.x=-d.slide*.52*(1.0-openness) if id!="小房间" else 0.0
  var source=light_groups[id+"灯"][0]
  fill.light_color=source.light_color
  fill.light_energy=source.light_energy*1.15*pow(openness,1.3)
  fill.visible=source.visible and openness>.005 and fill.light_energy>.001

func _process(_dt):
 update_doorway_spill()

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
 setup_doorway_spill()
 add_light_switch("客厅灯",Vector3(2.56,1.37,4.89),Vector3.FORWARD)
 add_light_switch("大房间灯",Vector3(-.85,1.37,-1.35),Vector3.FORWARD)
 add_light_switch("小房间灯",Vector3(-4.65,1.37,-1.15),Vector3.BACK)
 add_light_switch("卫浴灯",Vector3(-.85,1.37,1.15),Vector3.FORWARD)
 loot=Node3D.new()
 add_child(loot)
 block(loot,Vector3(4.13,.99,4.32),Vector3(.19,.22,.09),"c56937",true,"遗落的钥匙扣")
 tag(loot,Vector3(4.13,1.23,4.32),"钥匙扣")
 # Each route uses surveyed waypoints in one room. Doors remain player-operated.
 var routes=[
  [Vector2(-2.92,-.44),Vector2(-1.3,.5),Vector2(1.24,1.6),Vector2(1.85,-.42)],
  [Vector2(3.1,-3.5),Vector2(1.86,-3.42),Vector2(2.02,-2.02),Vector2(3.05,-2.45)],
  [Vector2(4.05,-2.55),Vector2(4.32,-1.42),Vector2(3.25,-.55),Vector2(3.87,-1.6)],
  [Vector2(-4.18,-2.33),Vector2(-3.65,-3.14),Vector2(-1.85,-2.85),Vector2(-2,-1.91)],
  [Vector2(1.09,2.68),Vector2(2.32,1.38),Vector2(2.41,-.48),Vector2(.63,.14)]]
 for i in range(5):
  routines.append({"route":routes[i],"index":1,"wait":i*.65,"phase":0.0,"blocked":0.0,"path":[]})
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
 update_doorway_spill()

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
  arm.position.z=-.29*sin(arm.rotation.x)
  hand.position.z=-.6*sin(arm.rotation.x)
  if seated:
   leg.rotation.x=-PI/2
   leg.position=Vector3(.11*side,.84,.19)
   leg.scale.y=.53
   shoe.position=Vector3(.11*side,.47,.42)
  else: leg.scale.y=1
 for child in n.get_children():
  if child is MeshInstance3D and child.has_meta("shin"): child.visible=seated

# Grid limited to each roommate's walkable area, 20 cm cells.
func reroute(i,n,pt):
 var areas=[Rect2(-3,-.6,5,2.4),Rect2(1.6,-3.8,1.8,2),Rect2(2.8,-2.8,1.6,2.8),Rect2(-5,-3.2,3.4,1.4),Rect2(.6,-.6,2,3.4)]
 var area=areas[i]
 var grid=AStarGrid2D.new()
 grid.region=Rect2i(Vector2i((area.position*5).round()),Vector2i((area.size*5).round())+Vector2i.ONE)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 if i==0:
  for x in range(-15,3):
   for y in range(4,10): grid.set_point_solid(Vector2i(x,y))
 for body in [player]+actors:
  if not is_instance_valid(body) or body==n: continue
  var center=Vector2(body.position.x,body.position.z)*5
  for x in range(-4,5):
   for y in range(-4,5):
    var tile=Vector2i(center.round())+Vector2i(x,y)
    if grid.region.has_point(tile) and Vector2(tile).distance_to(center)<3.9: grid.set_point_solid(tile)
 var origin=Vector2i((Vector2(n.position.x,n.position.z)*5).round())
 var target=Vector2i((pt*5).round())
 grid.set_point_solid(origin,false)
 var result=[]
 for tile in grid.get_id_path(origin,target):
  if tile!=origin: result.append(Vector3(tile.x*.2,0,tile.y*.2))
 if result.size(): result.append(Vector3(pt.x,0,pt.y))
 return result

func patrol(dt):
 for i in range(actors.size()):
  if i==0 and missing: continue
  var n=actors[i]
  if i in hold:
   pose(n,0,n.position.y<-.1)
   continue
  var r=routines[i]
  var pt=r.route[r.index]
  var delta=Vector3(pt.x,0,pt.y)-Vector3(n.position.x,0,n.position.z)
  if r.wait>0:
   r.wait-=dt
   var sit=i in [0,3] and r.index==3 and Vector2(n.position.x,n.position.z).distance_to(r.route[2])<.05
   n.position.y=-.36 if sit else 0.0
   if sit: n.rotation.y=PI
   pose(n,0,sit)
   continue
  n.position.y=0
  if delta.length()<.035:
   r.path.clear()
   r.wait=(10.0 if i==0 and r.index==0 else 3.0+i*.3)
   r.index=(r.index+1)%4
   continue
  if r.path.is_empty():
   r.path=reroute(i,n,pt)
   if r.path.is_empty():
    r.wait=.45
    pose(n,0)
    continue
  delta=r.path[0]-n.position
  if delta.length()<.025:
   r.path.pop_front()
   continue
  var dir=delta.normalized()
  var gap=player.position-n.position
  if gap.length()<.72 and gap.dot(dir)>0:
   pose(n,0)
   r.path.clear()
   continue
  n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.z),min(1.0,dt*7))
  n.position+=dir*min(delta.length(),dt*.79)
  r.phase+=dt*6
  pose(n,.34*sin(r.phase))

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
  if e.keycode==KEY_F: interact(PEOPLE[talk],true)
  if e.keycode in [KEY_ESCAPE,KEY_Q,KEY_E]: mode="walk"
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
 return {"checked":checked,"inside":inside,"events":done.duplicate(),"received":received.duplicate(true),"mood":mood.duplicate(),"minutes":minutes,"stock":stock.duplicate(),"notes":notes.duplicate()}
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
 msg={"none":"Riceton   行吧，我再问问别人。","refuse":"Riceton   ……行，你留着吧。","leave":"他把伸出来的手收回去了。","give":"Riceton   谢了啊。"}[reason]
 finish()

func near(i,j,r):
 return is_instance_valid(actors[i]) and is_instance_valid(actors[j]) and actors[i].position.distance_to(actors[j].position)<r

func daily(dt):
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

func reply_key(code):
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
  if not share:
   if offer and i==2:
    msg="你带吃的没？给我来点。"
    return
   mode="talk"
   talk=i
   msg=CHAT[i]
  elif id in allies or (i==2 and gift):
   msg="刚刚已经分过了。"
  elif snacks<=0:
   msg="口袋已经空了。"
  else:
   if stock[selected]==0:
    msg="这份已经分完了，换一样吧。"
    return
   received[i][selected]+=1
   stock[selected]-=1

   if i==2:
    gift=true
    msg="Riceton   谢了。那我收着了。"
    if offer: answer("give")
    else: mood.append("give")
   else:
    allies.append(id)
    note(id+"  /  "+INFO[i])
 elif id.begins_with("我"):
  if offer: answer("leave")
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
  for key in doors:
   var d=doors[key]
   var v=d.frame.to_local(eye)
   var dir=d.frame.basis.inverse()*f
   if d.open and abs(v.z)<1.45 and abs(v.x)<.83 and abs(dir.z)>.55 and v.z*dir.z<0:
    focus=key
 if focus in PEOPLE: teach("talk","E 交谈    F 分享选中食物")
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
