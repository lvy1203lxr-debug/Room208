extends RefCounted

# Indexed like PEOPLE and BEDS. Durations are seconds of unpaused simulation.
# Each outing follows several activities in place. A number denotes a host.
const PROFILES=[
 {"home":[["math",24.0],["rest",9.0],["math",21.0]],"trips":[4,"toilet"]},
 {"home":[["game",18.0],["snack",8.0],["game",16.0]],"trips":[2,"toilet"]},
 {"home":[["snack",13.0],["phone",17.0],["rest",9.0]],"trips":["toilet",1]},
 {"home":[["headphones",26.0],["phone_seated",20.0],["headphones",23.0]],"trips":["toilet",4]},
 {"home":[["phone",12.0],["rest",8.0],["phone",10.0]],"trips":["wash",0,"toilet"]}
]
# Offset from the assigned bunk, on the aisle side and clear of the snack box.
const OFFSETS=[Vector2(1.15,.5),Vector2(-.92,.1),Vector2(-.92,.9),
 Vector2(-.92,-.61),Vector2(-.92,.59)]
const TOILET=Vector2(-2.6,4.6)
const SINK=Vector2(4.4,3.6)
const SEATED=["math","game","phone_seated","headphones","rest"]

func create(i,bed):
 var home=Vector2(bed.x,bed.z)+OFFSETS[i]
 return {"home":home,"target":home,"destination":"home","host":-1,
  "step":0,"trip":0,"wait":[2.0,5.0,3.0,3.5,2.5][i],
  "activity":["idle","phone","snack","phone","idle"][i],
  "phase":0.0,"retry":0.0,"blocked":0.0,"path":[]}

func travel(r,kind,point,host=-1):
 r.destination=kind
 r.target=point
 r.host=host
 r.path.clear()
 r.blocked=0.0
 r.retry=0.0

func go_home(r):
 travel(r,"home",r.home)

func at_home(r):
 return r.destination=="home" and r.wait>0 and r.activity!="walk" and r.step>0

func arrive(i,r,minutes):
 r.path.clear()
 r.blocked=0.0
 match r.destination:
  "home":
   var tasks=PROFILES[i].home
   var task=tasks[r.step%tasks.size()]
   r.step+=1
   r.activity=task[0]
   r.wait=task[1]*(1.35 if minutes>=1230 else 1.0)
  "visit","wash","toilet","door","search":
   r.activity=r.destination
   r.wait=6.0

func next_task(i,r,all,minutes,occupied):
 # Stop by the left bunk on the way in for the existing opening conversations.
 if i==4 and r.step==0 and r.activity=="idle":
  travel(r,"visit",all[0].home+Vector2(.8,.8),0)
  return
 if r.destination!="home":
  go_home(r)
  return
 var profile=PROFILES[i]
 if r.step==0 or r.step%profile.home.size()!=0 or minutes>=1320: return
 if all.any(func(a):return a.host==i): return
 var trip=profile.trips[r.trip%profile.trips.size()]
 r.trip+=1
 # Never queue at a shared destination or walk over to an empty bunk.
 match trip:
  "toilet":
   if not occupied and not all.any(func(a):return a.destination=="toilet"):
    travel(r,"toilet",TOILET)
  "wash":
   travel(r,"wash",SINK)
  _:
   if at_home(all[trip]) and not all.any(func(a):return a.host==trip):
    var offset=Vector2(1.0 if trip==0 else -1.0,0)
    travel(r,"visit",all[trip].home+offset,trip)
