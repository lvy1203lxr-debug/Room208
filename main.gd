extends Node3D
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
const Chapter=preload("res://chapter.gd")
var chapter=Chapter.new()
var death_in_day=false
var journal_page=0
var field_book=preload("res://field_book.gd").new()
var search=preload("res://first_morning.gd").new()
var escape_time=0.0
var closing=Control.new()
var closing_day=Label.new()
var fallen

var mask=Node3D.new()
var remains=Node3D.new()
var lock_lights=[]
var theft=false

func absent(i):
 return i in chapter.state.gone or (i==0 and missing)

var stain
const Night=preload("res://first_night.gd")
var watch=Night.new()
var saves=preload("res://dorm_saves.gd").new()
var sounds=preload("res://dorm_audio.gd").new()
var warden
var warned=false
var roll_call=false
var knocks=0
var evening_time=0.0
var morning_check=false
var morning_wait=0.0
var morning_findings={}
var return_mode="walk"
var lid=ColorRect.new()
var reticle=Label.new()
var night_line=""
var night_line_time=0.0
var next_sound=0.0
var night_look=Vector2.ZERO
var performance=preload("res://night_view.gd").new()
var late=false
var cue_index=0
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
  # The temporary folding seat follows the seated pose, inside the NPC body.
  var seat=Node3D.new()
  n.add_child(seat)
  block(seat,Vector3(0,.76,0),Vector3(.39,.06,.36),"89643f")
  for x in [-.15,.15]:
   for z in [-.13,.13]:
    block(seat,Vector3(x,.55,z),Vector3(.03,.38,.03),IRON)
  seat.set_meta("seat",true)
  seat.hide()
  if i==3:
   for side in [-1,1]:
    block(n,Vector3(.17*side,1.51,0),Vector3(.06,.17,.15),"30343f")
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
   if not n.visible: continue
   var q=d.frame.to_local(n.position)
   if abs(q.z-d.leaf.position.z)<.40 and abs(q.x)<1.35:
    if not automatic: msg="门边有人。"
    return
 if not automatic: auto_doors.erase(id)
 d.open=not d.open
 d.busy=true
 var t=create_tween()
 d.motion=t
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
 stain=Node3D.new()
 add_child(stain)
 # Just outside the right front post, visible from both the ladder and aisle.
 stain.position=Vector3(1.22,.009,-1.96)
 var pencil=block(stain,Vector3(.17,.002,-.04),Vector3(.018,.016,.16),"294475")
 pencil.rotation.y=.68
 block(pencil,Vector3(0,0,.051),Vector3(.02,.018,.012),"dcdfdf")
 block(stain,Vector3.ZERO,Vector3(.18,.01,.22),"602d23",true,"床脚").hide()
 for drop in [Vector3(0,.029,0),Vector3(.034,.013,.047),Vector3(-.022,.01,-.051)]:
  var mark=MeshInstance3D.new()
  var shape=CylinderMesh.new()
  shape.height=.003
  shape.top_radius=drop.y
  shape.bottom_radius=drop.y
  mark.mesh=shape
  mark.position=Vector3(drop.x,0,drop.z)
  mark.scale.z=1.28
  mark.material_override=StandardMaterial3D.new()
  mark.material_override.albedo_color=Color("54251b")
  stain.add_child(mark)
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
const KEYCHAIN_POS=Vector3(4.13,.99,4.32)
var stride=0.0
const Life=preload("res://dorm_life.gd")
var life=Life.new()
var routines=[]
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
 make_loot()
 for i in range(actors.size()):
  routines.append(life.create(i,BEDS[i]))
 # Keep both original stools as solid furniture.
 var sheet=block(self,Vector3(1.24,.458,1.6),Vector3(.24,.005,.33),"efe9d6")
 sheet.rotation.y=.17
 for row in 7:
  var width=.17 if row<6 else .07
  block(sheet,Vector3(-.09+width*.5,.004,row*.032-.093),Vector3(width,.002,.004),"627492")
 for p in [Vector3(1.24,0,1.6),Vector3(-1.85,0,-2.85)]:
  block(self,p+Vector3.UP*.42,Vector3(.43,.07,.43),"89643f",true,"木凳")
  for x in [-.16,.16]:
   for z in [-.16,.16]:
    block(self,p+Vector3(x,.2,z),Vector3(.035,.4,.035),IRON)
 lighting()

func make_loot():
 loot=Node3D.new()
 add_child(loot)
 block(loot,KEYCHAIN_POS,Vector3(.19,.22,.09),"c56937",true,"遗落的钥匙扣")
 tag(loot,KEYCHAIN_POS+Vector3.UP*.24,"钥匙扣")

func lighting():
 daylight.apply(minutes)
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
  if child.has_meta("seat"): child.visible=seated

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

func reroute(i,n,pt,pursuing=false):
 if nav_grid==null: build_npc_grid()
 var origin=nav_cell(n.position)
 var dest=Vector2i((pt/NAV_CELL).round())
 if not nav_grid.region.has_point(origin) or not nav_grid.region.has_point(dest): return []
 if pursuing and nav_grid.is_point_solid(dest):
  for offset in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
   if nav_grid.region.has_point(dest+offset) and not nav_grid.is_point_solid(dest+offset):
    dest+=offset
    pt=Vector2(dest)*NAV_CELL
    break
 if nav_grid.is_point_solid(origin) or nav_grid.is_point_solid(dest): return []
 # Dynamic occupancy is temporary: restore the static grid after each search.
 var changed=[]
 for body in [player]+actors:
  if (pursuing and body==player) or body==n or not body.visible and body!=player: continue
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
  if origin==dest or (not result.is_empty() and result.back().distance_to(Vector3(pt.x,0,pt.y))>.01):
   result.append(Vector3(pt.x,0,pt.y))
 for tile in changed: nav_grid.set_point_solid(tile,false)
 return result

func activity_pose(i):
 var n=actors[i]
 var r=routines[i]
 var kind=r.activity
 var seat=kind in Life.SEATED
 n.position.y=-.36*n.scale.y if seat else 0.
 if r.destination=="home" and r.step>0:
  n.rotation.y=PI/2 if i==0 else -PI/2
 elif kind=="visit":
  var toward=actors[r.host].position-n.position
  n.rotation.y=atan2(toward.x,toward.z)
 elif kind=="toilet": n.rotation.y=-PI/2
 elif kind=="search": n.rotation.y=-PI/2 if i==1 else PI
 pose(n,0,seat)
 var prop_kind="phone" if kind in ["phone_seated","game"] else kind
 activity_props[i].phone.rotation.y=PI/2 if kind=="game" else 0.0
 if kind=="headphones":
  n.rotation.y+=.08*sin(r.phase*.6)
  n.get_child(2).rotation.x=-2.65
  n.get_child(2).position=Vector3(-.28,1.36,.07)
  n.get_child(3).position=Vector3(-.21,1.50,.04)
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
   elif kind=="game":
    hand.position=Vector3(.11*side,1.09+.016*sin(r.phase*3+side),.36)
   elif prop_kind=="phone" and k==1:
    hand.position.y+=.012*sin(r.phase)
  if activity_props[i].has(prop_kind): activity_props[i][prop_kind].show()

func npc_door_wait(n,path):
 for id in doors:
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
   if n!=player and not n.visible: continue
   var local=d.frame.to_local(n.position)
   if abs(local.z)<(.78 if id=="厕所" else 1.05) and abs(local.x)<1.05:
    occupied=true
    break
  if occupied:
   auto_doors[id]=1.0
   continue
  auto_doors[id]-=dt
  if auto_doors[id]<=0:
   toggle(id,true)
   if not d.open: auto_doors.erase(id)

func player_in_toilet():
 return player.position.x<-1.55 and player.position.z>3.55

# A blocked trip is optional. Going home is not. In a narrow passage, back
# out toward a free cell instead of repeatedly planning through the player.
func wait_for_space(i,n,r,delay):
 r.path.clear()
 r.retry=delay
 r.blocked+=delay
 pose(n,0)
 if r.blocked>=3.0 and r.destination!="home":
  life.go_home(r)
  return
 if r.blocked<.6 or n.position.distance_to(player.position)>1.45: return
 var away=n.position-player.position
 away.y=0
 for angle in [0.0,PI/4,-PI/4,PI/2,-PI/2]:
  var tile=nav_cell(n.position+away.normalized().rotated(Vector3.UP,angle)*.8)
  var escape=reroute(i,n,Vector2(tile)*NAV_CELL)
  if not escape.is_empty() and (escape[0]-n.position).dot(away)>=0:
   r.path=escape
   return

# If the player is standing at a bunk, use a nearby point on the same
# side of the aisle. Keep the original anchor for the next return trip.
func home_path(i,n,r):
 var side=1 if i==0 else -1
 for offset in [Vector2.ZERO,Vector2(.8*side,0),Vector2(.6*side,.6),Vector2(.6*side,-.6)]:
  var point=r.home+offset
  var route=reroute(i,n,point)
  if not route.is_empty():
   r.target=point
   return route
 return []

func patrol(dt):
 for i in range(actors.size()):
  if absent(i): continue
  if danger and day>=2 and i==2: continue
  var n=actors[i]
  var r=routines[i]
  if i in hold or (not share_offer.is_empty() and share_offer.person==i):
   pose(n,0,n.position.y<-.1)
   continue
  if i in chat_pair:
   var other=chat_pair[1] if i==chat_pair[0] else chat_pair[0]
   var face_other=actors[other].position-n.position
   if n.position.y>=-.1: n.rotation.y=atan2(face_other.x,face_other.z)
   pose(n,0,n.position.y<-.1)
   continue
  if r.wait>0:
   r.wait=maxf(0,r.wait-dt)
   r.phase+=dt*4.0
   activity_pose(i)
   if r.wait<=0:
    life.next_task(i,r,routines,minutes,player_in_toilet())
   continue
  n.position.y=0
  r.activity="walk"
  if r.destination=="toilet" and player_in_toilet(): life.go_home(r)
  if r.host>=0 and (absent(r.host) or (r.step>0 and not life.at_home(routines[r.host]))):
   life.go_home(r)
  var target=Vector3(r.target.x,0,r.target.y)
  if target.distance_to(n.position)<.04:
   life.arrive(i,r,minutes)
   activity_pose(i)
   continue
  if r.retry>0:
   r.retry=maxf(0,r.retry-dt)
   pose(n,0)
   continue
  if r.path.is_empty():
   r.path=home_path(i,n,r) if r.destination=="home" else reroute(i,n,r.target)
   if r.path.is_empty():
    wait_for_space(i,n,r,.4)
    continue
  var next=r.path[0]
  var delta=next-n.position
  if delta.length()<.025:
   r.path.pop_front()
   continue
  if npc_door_wait(n,r.path):
   pose(n,0)
   if not doors.values().any(func(d):return d.busy):
    wait_for_space(i,n,r,.4)
   continue
  var dir=delta.normalized()
  var step=dir*min(delta.length(),dt*(.85+float(i)*.025))
  var blocked=false
  for other in [player]+actors:
   if other==n or not other.visible and other!=player: continue
   var gap=Vector3(other.position.x-n.position.x,0,other.position.z-n.position.z)
   var clearance=.62
   if other==player:
    var velocity=Vector3(player.velocity.x,0,player.velocity.z)
    if gap.dot(velocity)<0: clearance=.95
   if (gap-step).length()<clearance and gap.dot(dir)>0:
    blocked=true
    break
  if blocked:
   wait_for_space(i,n,r,.35)
   continue
  n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.z),min(1.0,dt*7))
  n.position+=step
  if n.position.distance_to(next)<.001: r.path.pop_front()
  r.phase+=dt*6
  r.blocked=0.0
  pose(n,.34*sin(r.phase))
 close_npc_doors(dt)

func bedtime(on_foot=false):
 performance.previous=Night.QUIET
 late=on_foot
 danger=true
 watch=Night.new()
 watch.start(warned,snacks==0,social.relation[2])
 watch.prepare(chapter)
 death_in_day=false
 watch.time=0.0 if roll_call else evening_time-6.5
 minutes=1380.0 if roll_call else 1320.0
 night_look=Vector2.ZERO
 cue_index=0
 next_sound=0
 night_line=""
 night_line_time=0
 third=false
 share_offer.clear()
 chat_pair.clear()
 offer=false
 finish()
 if roll_call: lights_out()
 for i in range(actors.size()):
  if absent(i): continue
  var n=actors[i]
  pose(n,0)
  n.position=BEDS[i]+Vector3(0,.14,.85*BUNK_SCALE.z)
  n.rotation=Vector3(-PI/2,0,0)
  for child in n.get_children():
   if child is Label3D: child.hide()
 mode="late" if late else "night"
 elapsed=0
 lighting()

func show_inventory():
 var lines="208     /     随身物品                       B   收起\n\n"
 for i in range(3):
  lines+=("%s   %d     %s     × %d\n\n"%[">" if selected==i else "  ",i+1,FOOD[i],stock[i]])
 lines+="钥匙扣    "+("未拾取" if is_instance_valid(loot) else "已收好")
 if chapter.state.box: lines+="    ·    检修单"
 if chapter.state.cabinet: lines+="    ·    铜片"
 hud.text=lines+"\n\n按 1 / 2 / 3 选择要分享的食物。"

func menu(e):
 if mode=="records":
  if e.keycode in [KEY_L,KEY_ESCAPE]: mode=return_mode
  elif e.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]: saves.restore(self,e.keycode-KEY_1)
  return true
 if mode in ["walk","dead","escaped"] and e.keycode==KEY_L:
  return_mode=mode
  mode="records"
  return true
 if mode=="walk" and inside and e.keycode==KEY_K:
  if saves.remember(self,1):
   msg="已保存手动记录。" if not saves.write_error else "写盘失败，记录仅在本次运行有效。"
  else: msg="现在不能保存。"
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
   KEY_G:
    if day==1 and talk==0 and not chapter.state.pencil:
     chapter.state.pencil=true
     msg="周插b    正好，笔借我。明早你别睡死啊，喊我起来交卷子。"
    elif chapter.can_plan(self,talk): chapter.discuss(self,talk,false)
    elif can_question():
     if pressing:
      pressing=false
      hunt=Hunt.new()
      hunt.start(self)
     else:
      pressing=true
      msg="Riceton    ……你翻我箱子了？我说了，我昨晚没起来。"
   KEY_H:
    if chapter.can_plan(self,talk): chapter.discuss(self,talk,true)
    elif talk==0:
     warned=social.relation[0]>=0
     msg="周插b   行，今晚我不起来看了。你也早点睡。" if warned else "周插b   管好你自己吧。"
   KEY_C:
    pressing=false
    if day>=2:
     morning_talk(talk)
    else: msg=social.chat(talk)
   KEY_R:
    pressing=false
    ask_snack(talk)
   KEY_F:
    pressing=false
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
 font.font_names=PackedStringArray(["Microsoft YaHei","SimHei","Noto Sans CJK SC"])
 add_child(daylight)
 apartment()
 build_chapter_props()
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
 shade.size=get_viewport().get_visible_rect().size
 shade.hide()
 layer.add_child(hud)
 hud.position=Vector2(32,28)
 hud.add_theme_font_override("font",font)
 hud.add_theme_font_size_override("font_size",24)
 hud.add_theme_constant_override("outline_size",6)
 hud.add_theme_color_override("font_outline_color",Color("121b21"))
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 add_child(sounds)
 if DisplayServer.get_name()!="headless": saves.open_profile()
 warden=person(Vector3(1.59,0,4.8),"57615d",-1)
 warden.hide()
 layer.add_child(lid)
 layer.move_child(lid,1)
 lid.color=Color.BLACK
 lid.hide()
 var dot=reticle
 layer.add_child(dot)
 dot.text="+"
 dot.add_theme_font_size_override("font_size",22)
 dot.add_theme_constant_override("outline_size",4)
 dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_MINSIZE)
 layer.move_child(dot,0)
 layer.add_child(field_book)
 field_book.build(font)
 build_closing(layer)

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
const Hunt=preload("res://daytime_hunt.gd")
var hunt=Hunt.new()
var pressing=false
const BOX_CLUE="窗边  /  透明箱盖下压着一角面膜包装。"
const MIRROR_CLUE="卫浴  /  站在门里，左边的镜子正好照到门口。"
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
 chat_pair.clear()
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

# Ambient exchanges have no story keys, rewards or choice state. The original
# events and optional snack offer always take priority over them.
var chat_pair=[]
var chat_time=0.0
var chat_cooldown=32.0
var neighbor_turn=0
const EXCHANGES={
 Vector2i(1,2):["你看，这关得从边上走。","等下，我看看。"],
 Vector2i(2,1):["还在打这关？","就差最后一下！"],
 Vector2i(3,4):["你刚才叫我？","我还以为你没听见。"],
 Vector2i(4,3):["戴着耳机听啥呢？","没放歌，歇会儿。"],
 Vector2i(0,4):["那题最后一步看懂没？","等会儿，再讲一遍。"],
 Vector2i(4,0):["这题你写完啦？","嗯，你看这一步。"]
}

func update_chat(dt):
 chat_cooldown=maxf(0,chat_cooldown-dt)
 if active!="" or offer or not share_offer.is_empty() or day!=1 or minutes>=1320:
  chat_pair.clear()
  return
 if not chat_pair.is_empty():
  chat_time-=dt
  if chat_time<=0: chat_pair.clear()
  return
 if timer>0 or chat_cooldown>0: return
 var pair=[1,2] if neighbor_turn%2==0 else [4,3]
 for i in range(routines.size()):
  if routines[i].activity=="visit" and routines[i].wait>0:
   pair=[i,routines[i].host]
   break
 var a=pair[0]
 var b=pair[1]
 if missing and 0 in pair: return
 if not life.at_home(routines[b]) or routines[a].wait<=0 or not near(a,b,1.65): return
 if not EXCHANGES.has(Vector2i(a,b)): return
 if routines[a].activity!="visit":
  if not life.at_home(routines[a]): return
  neighbor_turn+=1
 chat_pair=pair
 chat_time=4.8
 chat_cooldown=19.0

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
  timer=9 if offer else (2.4 if active=="hello" else clampf(.98+line[1].length()*.092,1.55,3.0))
  return
 if minutes>=1320 or day!=1: return
 if not done.has("E03") and not gift and dist<2.3 and player.position.x>0:
  play_event("E03",[2],[[2,"你书包里那袋吃的，拆了没？给我尝口呗。"]])
 elif not done.has("E02") and near(0,4,3) and near(0,2,3.2) and routines[2].wait<=0:
  play_event("E02",[0,4,2],[[0,"哎，他今天下课把我那支笔……"],[4,"哪支？你接着说啊。"],[0,"……没事。你让一下，我拿卷子。"],[2,"哎，明儿踢球你带球啊。"]])
 elif not done.has("E01") and near(0,4,2.8):
  play_event("E01",[0,4],[[4,"扎啤，最后一题借我瞄一眼。"],[0,"卷子给你。别连我名字也抄了。"],[4,"行啊。那你英语卷子也给我瞄一眼？"],[0,"……数学卷子还我。"]])
 elif not done.has("E04") and near(1,2,2.4):
  play_event("E04",[1,2],[[2,"子睿，拉我一下。"],[1,"等下，我还剩一条命。"],[2,"那我先拆你一袋脆笋啊。"],[1,"哎！……行了行了，进吧。"]])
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
 if active=="hello" and code==KEY_G and not done.has("kick_reply"):
  done["kick_reply"]=true
  caption="我    传给你的。谁让你跑那么快。"
  timer=1.9
  lines.push_front([4,"我跑的是边线，你传的是隔壁操场！"])
  return true
 if active=="E01" and code==KEY_G and not done.has("english_reply") and player.position.distance_to(actors[4].position)<4:
  done["english_reply"]=true
  caption="我    别问了，英语卷子还在我书包里压着呢。"
  timer=2.2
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
 if day>=2: return chapter.state.search.get("line","")
 if not share_offer.is_empty():
  return "小猪子睿   要不要来一份"+FOOD[share_offer.item]+"？    Y 收下 / N 不用了"
 if not chat_pair.is_empty() and active=="":
  var turn=0 if chat_time>2.4 else 1
  var who=chat_pair[turn]
  if player.position.distance_to(actors[who].position)>4.6: return ""
  return PEOPLE[who]+"   "+EXCHANGES[Vector2i(chat_pair[0],chat_pair[1])][turn]
 if speaker<0 or player.position.distance_to(actors[speaker].position)>4.6: return ""
 if active=="hello" and not done.has("kick_reply"): return caption+"    G 回嘴"
 if offer: return caption+"     F 给  /  N 没有  /  X 拒绝  /  Q 离开"
 return caption+("    G 插话" if active=="E01" and not done.has("english_reply") and player.position.distance_to(actors[4].position)<4 else "")

func crossing():
 if opened and not inside and player.position.z<4.54:
  inside=true
  opened=false
  entry.position.y=0
  latch.play()
  msg="门在身后合上了。"
  var hello=[[4,"我了，我在门前等了半天。你最后那脚给谁的？"]]
  if near(0,4,4.4) and routines[0].wait>0: hello.append([0,"哎，鞋底蹭两下！刚拖的。"])
  play_event("hello",[4,0] if hello.size()>1 else [4],hello)
  daily(0)
  saves.remember(self,0)

func advance(dt):
 if not inside or mode!="walk" or daylight.preview_index>=0: return
 if day>=2:
  morning(dt)
  return
 minutes=min(1380.0,minutes+dt*3.0)
 if minutes>=1320:
  if knocks==0: saves.remember(self,2)
  reminder(dt)
 if minutes>=1379.99999:
  checkpoint={"p":player.position,"yaw":player.rotation.y,"pitch":pitch,"third":third}
  bedtime(true)
  return
 lighting()
 patrol(dt)
 daily(dt)
 update_chat(dt)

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
 if absent(i): return false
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
   if chapter.door(self): return
   if day>=2 and missing:
    morning_check=false
    record_finding("door","门把手能压下去，门仍然打不开。")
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
  if chapter.state.armed:
   chapter.switch(self,id)
  display_lock()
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
  if absent(i): return
  if not share:
   if offer and i==2:
    msg="你书包里那袋吃的，拆了没？给我尝口呗。"
    return
   if not share_offer.is_empty() and share_offer.person==i:
    msg="Y 收下零食 / N 不用了"
    return
   pose(actors[i],0,actors[i].position.y<-.1)
   if actors[i].position.y>=-.1:
    var toward=player.position-actors[i].position
    if Vector2(toward.x,toward.z).length()>.1: actors[i].rotation.y=atan2(toward.x,toward.z)
   pressing=false
   mode="talk"
   talk=i
   social.reset_chat(i)
   if day>=2: morning_talk(i)
   elif i==0 and chapter.state.pencil: msg="周插b    蓝的也行，写得出来就行。明早还你啊。"
   else: msg=social.greet(i,minutes,routines[i].activity,CHAT[i])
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
  if day>=2:
   if missing:
    record_finding("bed","下铺的被褥还在。梯子右边有一股淡淡的血腥味。")
    if not morning_findings.has("trace"): msg+="  低头看看右边床柱外的地板。"
   else: msg="下铺传来翻书的声音。"
   return
  climb()
 elif id=="Riceton的衣柜":
  msg="内衬已经翻过了。夹层里只剩一道铜绿。" if chapter.state.cabinet else "衣架上贴着 Riceton 的名字，右边的内衬翘起了一角。"
 elif id=="阳台窗" and chapter.alone():
  chapter.state.window=true
  note("窗外  /  楼下的空地上，是"+PEOPLE[chapter.state.gone.back()]+"。我没敢再看第二眼。")
  mode="window"
  avatar.hide()
 elif missing and " / " in id: chapter.examine_bunk(self,id)
 elif id=="床脚" and missing:
  var trace="床柱外有几滴暗红色的痕迹。"
  trace+="旁边是我借给他的那支笔。" if chapter.state.pencil else "旁边滚着一支蓝笔。"
  record_finding("trace",trace)
 elif id=="蓝色零食箱":
  note(BOX_CLUE)
  if day>=2 and missing and not chapter.state.box: msg="盒盖下夹着半张面膜包装。Riceton 昨晚用过这个吗？"
 elif id=="镜子": note(MIRROR_CLUE)
 elif id=="洗手台": msg="水龙头没拧紧。水珠落进池子，一下，又一下。" if loot==null else "靠入户门的水池前沿有个橙色挂件。对准它按 E 拾取。"
 elif id=="木凳" and player.position.x>0:
  msg="纸上算了半道题，最后一行没写完。" if not chapter.state.pencil else "卷子背面写着「明早喊我」。是我那支蓝笔写的。"
  if missing: note("木凳  /  "+msg)
 elif id=="木凳": msg="凳面上有人用笔算了半道题，最后一行拿手抹花了。"
 elif id in ["阳台窗","窗户"]: window_attempt("observe"); msg="隔着玻璃听不清外面。按 G 敲敲窗。"
 elif id!="": msg=id

func climb():
 if chapter.alone(): return
 if offer: answer("leave")
 share_offer.clear()
 saves.remember(self,2)
 checkpoint={"p":player.position,"yaw":player.rotation.y,"pitch":pitch,"third":third}
 mode="bed"
 elapsed=0

func resume_room():
 if mode=="night":
  # Used by scene recovery tests. During play only Q on the bed can cancel.
  mode="walk"
  saves.restore(self,2)
  return
 player.position=checkpoint.p
 player.rotation.y=checkpoint.yaw
 pitch=checkpoint.pitch
 third=checkpoint.third
 danger=false
 mode="walk"
 lighting()

func _input(e):
 if mode in ["night","late"]:
  if e is InputEventMouseMotion:
   if mode=="late":
    player.rotate_y(-e.relative.x*.0025)
    pitch=clampf(pitch-e.relative.y*.0025,-1.35,1.2)
   else:
    night_look.x=clampf(night_look.x-e.relative.x*.002,-.58,.65)
    night_look.y=clampf(night_look.y-e.relative.y*.002,-.56,.32)
  if e is InputEventKey and e.pressed and not e.echo:
   if mode=="night" and e.keycode==KEY_H and watch.signal_bunk():
    sounds.cue("knock",UPPER_BED_VIEW+Vector3.DOWN)
   if e.keycode==KEY_C:
    var comforting=watch.crying()
    if watch.call_out(): say_night("我    ……别哭了。" if comforting else "我    ……谁在那儿？",1.1)
   if mode=="late" and e.keycode==KEY_E:
    if by_bunk():
     mode="night"
     late=false
     avatar.hide()
    elif doors.has(focus): toggle(focus)
  return
 if e is InputEventMouseMotion and mode=="walk" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  player.rotate_y(-e.relative.x*.0025)
  pitch=clamp(pitch-e.relative.y*.0025,-1.35,1.2)
 if e is InputEventMouseButton and e.pressed: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 if not (e is InputEventKey and e.pressed and not e.echo): return
 # Lighting inspection changes neither clock nor story. Movement and existing
 # room-light/door controls remain available for comparison.
 if mode=="walk" and inside and not danger and not chapter.state.armed and not chapter.state.unlocked:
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
 if danger:
  if e.keycode==KEY_E and (doors.has(focus) or light_states.has(focus)): interact(focus,false)
  return
 if mode=="window":
  if e.keycode in [KEY_E,KEY_Q,KEY_ESCAPE]:
   mode="walk"
   focus=""
  return
 if mode=="escaped" and e.keycode==KEY_ENTER:
  get_tree().reload_current_scene()
  return
 if mode=="book" and e.keycode==KEY_TAB:
  field_book.visible=not field_book.visible
  return
 if mode=="book" and e.keycode in [KEY_LEFT,KEY_RIGHT]:
  field_book.hide()
  journal_page=clampi(journal_page+(1 if e.keycode==KEY_RIGHT else -1),0,maxi(0,(notes.size()-1)/9))
  return
 if mode=="walk" and day>=2:
  if e.keycode==KEY_G and focus=="入户门" and chapter.testing():
   chapter.probe(self)
   return
  if e.keycode==KEY_N and by_bunk():
   climb()
   return
  if e.keycode==KEY_G and focus in ["蓝色零食箱","Riceton的衣柜"]:
   chapter.investigate(self)
   return
 if mode=="walk" and inside and e.keycode==KEY_G and focus in ["阳台窗","窗户"] and active=="":
  window_attempt("tap")
  sounds.cue("knock",cam.position-cam.basis.z)
  note("窗边  /  敲了敲玻璃，外面没人回应。")
  return
 if mode=="walk" and reply_key(e.keycode): return
 if menu(e): return
 if e.keycode==KEY_ESCAPE:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if mode=="dead" and e.keycode==KEY_R:
  if death_in_day: saves.reload_morning(self)
  elif not saves.restore(self,2): saves.restore(self,0)
  return
 if e.keycode==KEY_J and mode in ["walk","book"]:
  field_book.hide()
  journal_page=maxi(0,(notes.size()-1)/9)
  mode="walk" if mode=="book" else "book"
  return
 if mode!="walk": return
 if e.keycode==KEY_V: third=not third
 if e.keycode in [KEY_E,KEY_F]: interact(focus,e.keycode==KEY_F)

func ray(a,b):
 var q=PhysicsRayQueryParameters3D.create(a,b)
 q.exclude=[player.get_rid()]
 return get_world_3d().direct_space_state.intersect_ray(q)

func _physics_process(dt):
 closing.visible=mode=="escaped"
 reticle.visible=mode=="walk"
 lid.hide()
 shade.size=get_viewport().get_visible_rect().size
 shade.position=Vector2.ZERO
 shade.visible=mode in ["book","dead","bag","talk","records","escaped"]
 shade.color=Color("101c24f5")
 if mode=="window":
  cam.position=Vector3(2.49,1.84,-4.83)
  cam.look_at(remains.global_position+Vector3.UP*.1)
  hud.text="208    /    窗外      E 或 Q 离开\n\n"+msg
  return
 if mode=="escaped":
  escape_time+=dt
  shade.color=Color(.02,.028,.036,minf(1,.6+escape_time*.25))
  hud.text=""
  closing.modulate.a=smoothstep(.08,1.4,escape_time)
  closing_day.text="208    /    第 %d 天"%day
  return
 if mode=="bed":
  elapsed=min(elapsed+dt,1.0)
  var t=smoothstep(0,1,elapsed)
  avatar.hide()
  cam.position=(checkpoint.p+Vector3.UP*1.59).lerp(UPPER_BED_VIEW,t)
  cam.rotation=Vector3(-.14,-PI/2,0)
  hud.text="208    /    上铺        E  睡到熄灯      Q  下床     /     夜里按住右键闭眼，左键微睁"
  if day==1:
   hud.text+="\n\n周插b    "+("你明早踹两下床板就行。我听得见。" if chapter.state.pencil else "你别晃腿，我最后一行字都写歪了。")
   if elapsed>=.9: hud.text+="\n小猪子睿    嘘，走廊有人。快把声音关了。"
  if not chapter.state.plans.is_empty():
   hud.text+="\n\n今晚守夜    "+"、".join(chapter.state.plans.map(func(i): return PEOPLE[i]))
   hud.text+="\n看到 H 提示时，可敲床提醒一次。声音也会传到别处。"
  return
 if mode=="records":
  hud.text=saves.listing()
  return
 if mode=="bag":
  show_inventory()
  return
 if mode=="talk":
  shade.color=Color("0a141ec5")
  hud.text="\n\n\n\n     208   /   "+PEOPLE[talk]+"\n\n     "+msg+"\n\n     1 2 3   换食物      F   分享  "+FOOD[selected]+"  × "+str(stock[selected])+"         E   离开"
  hud.text+="\n     C  闲聊        R  索取"
  if can_question():
   hud.text+="\n     G  "+("继续追问昨晚的事     /     Q  不再问了" if pressing else "问他箱子里的面膜和昨晚的动静")
  if chapter.can_plan(self,talk): hud.text+="\n     G  商量今晚的调查       H  劝他今晚别冒险"
  if talk==0: hud.text+="        H  劝他夜里听见动静也别管"
  if day==1 and talk==0 and not chapter.state.pencil: hud.text+="\n     G  借他一支笔"
  return
 if mode=="book":
  if field_book.visible:
   hud.text=""
   field_book.refresh(self)
   return
  var page=notes.slice(journal_page*9,journal_page*9+9)
  hud.text="208   /   观察记录      %d / %d      ← → 翻页       Tab 线索比对       J 合上\n\n"%[journal_page+1,maxi(1,ceili(notes.size()/9.0))]+("\n\n".join(page) if notes else "还没写下什么。")
  return
 if mode=="dead":
  shade.color=Color("230f12")
  hud.text="\n\n\n\n\n                208    /    四周安静了下来。\n\n                R    读取睡前记录         L    选择记录"
  if death_in_day: hud.text=hud.text.replace("读取睡前记录","回到追猎之前")
  return
 if mode=="night":
  night(dt,Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT),Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
  return
 if mode=="walk": advance(dt)
 if mode=="dead": return
 if mode=="late":
  night(dt,false)
  if mode!="late": return
 ttl-=dt
 var duck=Input.is_key_pressed(KEY_CTRL)
 var axis=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 player.velocity=player.basis*axis.normalized()*(1.1 if duck else (3.7 if Input.is_key_pressed(KEY_SHIFT) else 2.1))
 player.velocity.y=-1
 player.move_and_slide()
 crossing()
 if chapter.state.unlocked and entry.position.y>3 and player.position.z>5.36:
  mode="escaped"
  escape_time=0
  latch.play()
  return
 var eye=player.position+Vector3.UP*(1.1 if duck else 1.59)
 cam.rotation=Vector3(pitch,player.rotation.y,0)
 var f=-cam.basis.z
 cam.position=eye
 if third and not late:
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
 var aim_direction=eye.direction_to(reach)
 if focus=="" and (chapter.state.armed or chapter.state.panel):
  focus=nearby_switch(eye,aim_direction)
 if focus=="":
  focus=nearby_npc_focus(eye,f)
 if focus=="":
  for key in doors:
   var d=doors[key]
   var v=d.frame.to_local(eye)
   var dir=d.frame.basis.inverse()*f
   if d.open and abs(v.z)<1.45 and abs(v.x)<.83 and abs(dir.z)>.55 and v.z*dir.z<0:
    focus=key
 if late:
  hud.text+="\n"+("E  爬上左侧窗边的上铺" if by_bunk() else "左侧窗边是我的床。   靠近后按 E 上床")
  return
 if focus=="床脚" and not missing: focus=""
 if danger:
  hud.text=msg+"\n"+("E  操作"+focus if doors.has(focus) or light_states.has(focus) else "")
  return
 if missing and focus in ["","我 / 周插b"] and near_trace(eye,aim_direction): focus="床脚"
 if is_instance_valid(loot) and focus in ["","洗手台"] and near_item(eye,aim_direction,KEYCHAIN_POS,"遗落的钥匙扣",.975):
  focus="遗落的钥匙扣"
 if day==1 and inside and by_bunk() and focus=="" and f.dot(eye.direction_to(UPPER_BED_VIEW))>.5: focus="我 / 周插b"
 if focus=="蓝色零食箱" and missing and not chapter.state.box:
  tip="E 查看     G 打开箱盖" if chapter.can_open_box(self) else "E 查看箱盖"
  ttl=.2
 elif focus=="Riceton的衣柜":
  if chapter.state.cabinet: tip="已搜过    E 再看一眼"
  else: tip="E 查看     G 检查内衬" if chapter.state.box else "E 查看"
  ttl=.2
 elif focus=="入户门" and (chapter.testing() or chapter.alone()):
  tip=chapter.door_prompt(self)
  ttl=.2
 elif light_states.has(focus) and chapter.state.armed:
  tip="E 关闭"+focus if light_states[focus] else "已关闭    E 重新打开会复位"
  ttl=.2
 elif light_states.has(focus) and chapter.testing() and chapter.state.panel:
  tip="E "+("关" if light_states[focus] else "开")+focus+"    只留一路亮，回门边按 G"
  ttl=.2
 elif focus in PEOPLE:
  tip="E 交谈    F 分享选中食物"
  ttl=.2
 elif focus in ["镜子","蓝色零食箱","木凳","洗手台","阳台窗","窗户"]:
  tip="E  仔细看看"
  ttl=.2
 elif focus=="遗落的钥匙扣":
  tip="E 拾取钥匙扣"
  ttl=.2
 elif focus=="床脚":
  tip="E 查看地板上的暗红痕迹" if not morning_findings.has("trace") else "E 再看痕迹    J 已记录"
  ttl=.2
 elif day>=2 and focus.begins_with("我"):
  tip="E 查看下铺" if not morning_findings.has("bed") else "E 再看下铺"
  ttl=.2
 elif focus.begins_with("我"): teach("bed","E 上床")
 elif focus=="入户门" or doors.has(focus): teach("door","E 操作门")
 elif light_states.has(focus): teach("light","E 开关灯")
 elif focus!="": teach("use","E 互动")
 hud.text="208   /   %02d:%02d     %s     B 背包    J 手册\n%s\n%s\n%s"%[int(minutes/60),int(minutes)%60,FOOD[selected],focus,msg,tip if ttl>0 else ""]
 if daylight.preview_index>=0:
  hud.text+="\n\n光照预览 %02d:%02d  |  F9 下一时段  F10 返回正常时间"%[int(daylight.displayed_minutes/60),int(daylight.displayed_minutes)%60]
 else:
  hud.text+="\n\n"+ambient_text()

 if not inside: hud.text+="\nL  读取安全记录"
 elif day==1 and daylight.preview_index<0:
  if minutes>=1320:
   hud.text+="\n"+("宿管    该熄灯了，十一点前都上床。" if evening_time<10 else "左侧窗边上铺   /   靠近床架按 E")
  else: hud.text+="\nK  保存     L  读档"
 elif day>=2 and daylight.preview_index<0:
  hud.text+="\n第 %d 天   /   "%day+chapter.hint(self)
  if not chapter.alone(): hud.text+="\n"+("N  上床过夜" if by_bunk() else "左侧窗边床旁 N 可过夜")+"     K 保存   L 读取"

func by_bunk():
 return player.position.x>0 and player.position.x<2.55 and player.position.z< -1.05

func reminder(dt):
 evening_time+=dt
 while knocks<3 and evening_time>=knocks*.94:
  sounds.cue("knock",Vector3(1.59,1.5,5))
  knocks+=1
 # The threshold stays sealed for the player during the inspection.
 warden.visible=evening_time>=2.6 and evening_time<6.5
 if warden.visible:
  warden.rotation.y=PI
  warden.position.z=4.86-1.05*sin(PI*(evening_time-2.6)/3.9)
  pose(warden,.18*sin(evening_time*7))
 if evening_time>=6.5: roll_call=true

func lights_out():
 for id in light_states: light_states[id]=false
 display_lock()
 warden.hide()
 minutes=1380
 lighting()

func say_night(line,duration=2.1):
 night_line=line
 night_line_time=duration

func night(dt,closed,peek=false):
 if watch.time<0 and dt>0:
  reminder(minf(dt,-watch.time))
  if watch.time+dt>=-.00001:
   roll_call=true
   lights_out()
 var eyes=Night.SHUT if closed else (Night.PEEK if peek else Night.OPEN)
 var seen=true
 if late:
  var start=actors[2].position+Vector3.UP*1.48
  var q=PhysicsRayQueryParameters3D.create(start,player.position+Vector3.UP*1.42)
  q.exclude=[player.get_rid(),actors[2].find_children("*","StaticBody3D",true,false)[0].get_rid()]
  seen=get_world_3d().direct_space_state.intersect_ray(q).is_empty()
  if watch.crying() and seen and player.position.distance_to(actors[2].position)<1.55: watch.call_out()
 watch.tick(dt,eyes,late,seen)
 performance.draw_night(self,dt,eyes)
 if watch.state==Night.LOST:
  mode="dead"
  danger=false
  late=false
  sounds.cue("hit",cam.position+cam.basis.z*.3)
 elif watch.time>=Night.DAWN:
  wake_up()

func show_roommates():
 for n in actors:
  n.rotation=Vector3.ZERO
  n.show()
  for child in n.get_children():
   if child is Label3D: child.show()
   if child is StaticBody3D: child.collision_layer=1

func can_question():
 return day>=2 and missing and not chapter.state.box and talk==2 and BOX_CLUE in notes and not morning_findings.has("escape")

func hide_missing():
 stain.visible=missing
 for i in chapter.state.gone:
  actors[i].hide()
  for child in actors[i].get_children():
   if child is StaticBody3D: child.collision_layer=0
 remains.visible=chapter.alone()
 if chapter.alone():
  var last=actors[chapter.state.gone.back()]
  fallen.scale=last.scale
  for k in [2,6,8]:
   fallen.get_child(k).material_override=last.get_child(k).material_override
 display_lock()

func reset_cycle():
 death_in_day=false
 mask.hide()
 remains.hide()
 theft=false
 hunt=Hunt.new()
 pressing=false
 sounds.silence()
 show_roommates()
 missing=false
 stain.hide()
 checkpoint.clear()
 watch=Night.new()
 late=false
 danger=false
 day=1
 mode="walk"
 talk=-1
 inside=true
 opened=false
 entry.position=Vector3.ZERO
 focus=""
 warden.hide()
 shade.hide()
 lid.hide()
 morning_findings.clear()
 morning_check=false
 morning_wait=0
 daylight.end_preview()
 daylight.last_applied=-1
 nav_grid=null

func wake_up():
 var next_day=day+1
 var gone=watch.lower_missing
 var later=watch.later
 var losses=watch.losses.duplicate()
 var signaled=watch.signaled_person
 var early_check=checked
 var findings=morning_findings.duplicate()
 reset_cycle()
 day=next_day
 minutes=395
 knocks=0
 evening_time=0
 roll_call=false
 warned=false
 if gone: chapter.state.gone.append(0)
 if later:
  morning_findings=findings
  chapter.after_night(self,losses,signaled)
 missing=0 in chapter.state.gone
 hide_missing()
 player.position=Vector3(1.75,0,-1.36)
 player.rotation.y=.43
 pitch=-.32
 third=false
 player.velocity=Vector3.ZERO
 tip=""
 ttl=0
 for id in auto_doors.keys():
  auto_doors[id]=0.0
 for i in actors.size():
  var r=life.create(i,BEDS[i])
  routines[i]=r
  if absent(i): continue
  actors[i].position=Vector3(r.home.x,0,r.home.y)
  life.arrive(i,r,minutes)
  activity_pose(i)
  social.request_after[i]=0
  social.gift_after[i]=0
  social.last_talk[i]=-1000
 morning_check=needs_morning_check(missing)
 if morning_check:
  var r=routines[4]
  life.travel(r,"door",Vector2(1.6,4.4))
  r.wait=0
 if gone:
  search.start(self)
  msg="……下铺怎么空了？"
  if early_check: record_finding("door","昨天下午试过了，入户门打不开。")
 elif not later:
  msg="周插b    你也醒了？昨晚楼道里动静真大。"
 lighting()
 display_lock()
 saves.remember(self,3)
 sounds.cue("bird",Vector3(2.8,2,-4.8))

func morning(dt):
 var limit=1080.0 if chapter.alone() else 1380.0
 if not danger:
  minutes=minf(limit,minutes+dt*5.0)
  if minutes>=1320 and not roll_call:
   if knocks==0: saves.remember(self,2)
   reminder(dt)
  if minutes>=1380:
   bedtime(true)
   return
 morning_wait+=dt
 lighting()
 patrol(dt)
 search.update(self,dt)
 if danger:
  hunt.update(self,dt)
  if theft and hunt.elapsed>=6.0 and danger and hunt.reflection<=0:
   hunt.finish(self,"warden")
   warden.show()
   warden.position=Vector3(1.59,0,4.4)
   warden.rotation.y=PI
   msg="宿管    碎～救～累——都回自己床上去！"
   sounds.cue("knock",warden.position)
   theft=false
   get_tree().create_timer(3.0).timeout.connect(warden.hide)
  mask.visible=danger and hunt.elapsed>=2.4 and hunt.reflection<=0
  if mode=="dead": death_in_day=true
  return
 if morning_check and routines[4].activity=="door":
  morning_check=false
  checked=true
  latch.play()
  record_finding("door","nk 试了几次门把手，门没开。")
  msg="nk喷人王    我了，门怎么打不开？"
 elif morning_check and routines[4].destination!="door":
  if player.position.distance_to(Vector3(1.6,0,4.4))<1.4:
   msg="nk喷人王    帮我试一下门，我出去找找。"
  else:
   life.travel(routines[4],"door",Vector2(1.6,4.4))
   routines[4].wait=0

func near_trace(eye,forward):
 return near_item(eye,forward,stain.position,"床脚",.95)

func nearby_switch(eye,forward):
 for id in light_switches:
  var panel=light_switches[id].get_parent()
  var local_eye=panel.to_local(eye)
  var direction=panel.global_basis.inverse()*forward
  if local_eye.z<=0 or direction.z>=-.1: continue
  # Include the plate's label, with a small margin on either side.
  var point=local_eye-direction*(local_eye.z/direction.z)
  if absf(point.x)>.22 or point.y<-.21 or point.y>.38: continue
  if near_item(eye,forward,panel.global_position,id,.88): return id
 return ""

func near_item(eye,forward,target,id,min_alignment):
 var delta=target-eye
 if delta.length()>2.4 or forward.dot(delta.normalized())<min_alignment: return false
 var hit=ray(eye,target)
 return hit and hit.collider.get_meta("id","")==id

func record_finding(key,line):
 if not morning_findings.has(key):
  morning_findings[key]=true
  note("次晨  /  "+line)
 msg=line

func morning_talk(i):
 var replies=["我昨晚没起来。你睡得怎么样？","我刚醒，手机还没电了。","……我不记得了。","耳机一直放在枕头边。","我了，昨晚谁在走？"]
 if missing:
  replies[i]=search.response(self,i)
  record_finding("talk","舍友也没见到下铺的人。")
  if chapter.take_report(self,i): return
 else:
  record_finding("talk","早上起来，六个人都在。")
 if i==2 and chapter.state.box: replies[i]=chapter.riceton()
 elif i==2 and morning_findings.has("escape"): replies[i]="……我刚才走到哪儿去了？"
 if i in chapter.state.plans: replies[i]="就照刚才商量的办。你先睡。"
 if i==3 and MIRROR_CLUE in notes and missing: replies[i]="你也去洗手间找过了？门一开，我还以为镜子里那人是他。"
 msg=PEOPLE[i]+"    "+replies[i]

func morning_hint():
 if not missing:
  return "第一昼夜结束    /    继续自由活动，或按 L 读取记录"
 if chapter.can_open_box(self):
  return "右侧窗边的蓝箱子没扣紧，靠近按 G 打开。"
 if morning_wait<5 and morning_findings.is_empty(): return "有人在喊周插b。"
 if not morning_findings.has("bed"): return "对准左侧床架按 E 查看下铺。"
 if not morning_findings.has("trace"): return "面向左床梯子，低头对准右边床柱外的地板，按 E 查看痕迹。"
 if not morning_findings.has("talk"): return "对准一名舍友按 E，问问周插b的事。"
 return "去入户门前按 E 试试门把手。"

func start_theft_hunt():
 theft=true
 hunt=Hunt.new()
 hunt.start(self)
 msg="Riceton    你拿我东西干什么？"

func display_lock():
 for i in lock_lights.size():
  lock_lights[i].visible=chapter.state.armed and i>=chapter.state.sequence
  if chapter.state.panel and chapter.testing():
   lock_lights[i].visible=light_states[Chapter.PANEL_LABELS[i]]

func build_chapter_props():
 # A shallow metal locker on the west wall, outside the door's travel.
 var locker=Node3D.new()
 add_child(locker)
 locker.position=Vector3(-5.24,0,-2.59)
 block(locker,Vector3(0,.98,0),Vector3(.46,1.96,1.02),"43565b",true,"Riceton的衣柜")
 block(locker,Vector3(.235,1,0),Vector3(.025,1.83,.93),"6c8184")
 for k in 4: block(locker,Vector3(.255,1.68-k*.056,0),Vector3(.02,.022,.49),"263438")
 block(locker,Vector3(.275,1.03,.33),Vector3(.06,.21,.04),"c5bca1")
 tag(locker,Vector3(.28,1.25,0),"Riceton")
 var panel=block(entry,Vector3(1.59,1.32,4.9),Vector3(.38,.115,.04),"282920")
 for i in 4:
  var dot=block(panel,Vector3(-.135+.09*i,0,-.025),Vector3(.046,.055,.015),"f8bc64")
  dot.material_override.emission_enabled=true
  dot.material_override.emission=Color("ffbf56")
  lock_lights.append(dot)
 display_lock()
 actors[2].add_child(mask)
 mask.position=Vector3(0,1.52,.155)
 block(mask,Vector3.ZERO,Vector3(.36,.32,.08),"8a534f")
 block(mask,Vector3(0,-.045,.08),Vector3(.19,.10,.095),"b47e76")
 for side in [-1,1]:
  block(mask,Vector3(side*.044,-.045,.132),Vector3(.027,.046,.012),"241e21")
  block(mask,Vector3(side*.087,.05,.045),Vector3(.06,.032,.016),"181516")
  var ear=block(mask,Vector3(side*.155,.16,0),Vector3(.09,.135,.065),"925452")
  ear.rotation.z=-side*.4
 mask.hide()
 # Only visible from inside the room. No playable exterior.
 add_child(remains)
 remains.position=Vector3(3.2,-3.5,-8.9)
 block(remains,Vector3(0,-.06,0),Vector3(48,.1,44),"5d6052")
 for i in 9:
  block(remains,Vector3(-6+i*1.5,.003,-1.65),Vector3(1.45,.035,.97),"84877f")
 fallen=person(Vector3(-.64,.21,0),"303940",-1)
 fallen.reparent(remains,false)
 fallen.rotation.z=-PI/2
 fallen.rotation.x=.15
 block(remains,Vector3(.12,.04,.04),Vector3(1.32,.03,.68),"422a2a")
 remains.hide()


func build_closing(layer):
 layer.add_child(closing)
 closing.hide()
 closing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for item in [[closing_day,170,22,"","d1b589"],[Label.new(),234,52,"走出 208","ebe7dc"],
  [Label.new(),351,24,"我跨过门槛。这一次，门把手没有弹回来。","c2cbca"],
  [Label.new(),461,22,"宿舍篇  ·  完","d1b589"],
  [Label.new(),601,19,"L   读取记录                 Enter   从头开始","8fa1a2"]]:
  var label=item[0]
  closing.add_child(label)
  label.position=Vector2(0,item[1])
  label.size=Vector2(1280,50)
  label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  label.text=item[3]
  label.add_theme_font_override("font",font)
  label.add_theme_font_size_override("font_size",item[2])
  label.add_theme_color_override("font_color",Color(item[4]))
 for x in [444,723]:
  var line=ColorRect.new()
  closing.add_child(line)
  line.position=Vector2(x,478)
  line.size=Vector2(113,1)
  line.color=Color("776950")
