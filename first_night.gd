extends RefCounted

# Internal state only. Seconds and sight thresholds are playtest parameters.
enum { QUIET, LISTENING, FOUND, STRIKE, LOST }
enum { SHUT, PEEK, OPEN }
const DAWN=36.0
const CRY=24.0
var time=0.0
var state=QUIET
var suspicion=0.0
var committed=0.0
var voice=0.0
var call_after=0.0
var interrupted=false
var lower_alert=false
var lower_exposure=0.0
var lower_missing=false
var pressure=0.0
var responding=false
var later=false
var last_night=false
var locked=false
var events=[]
var losses=[]
var notices=[]
var signaled_person=-1
var signaled_at=0.0

func can_signal():
 return signaled_person<0 and not interrupted and not locked and state<FOUND and events.any(func(e):return e.phase==1)

func signal_bunk():
 if not can_signal(): return false
 signaled_at=time
 for event in events:
  if event.phase==1:
   signaled_person=event.person
   event.phase=4
 # A short agreed signal is audible, but not the same as speaking.
 responding=true
 voice=maxf(voice,.54)
 return true

func prepare(chapter):
 later=0 in chapter.state.gone
 if not later: return
 var alive=chapter.survivors()
 last_night=alive.size()==1
 # Reserve the last survivor before scheduling. Never cancel a valid attack
 # after the fact to enforce story order.
 for i in chapter.state.plans:
  if i not in alive or events.size()>=maxi(1,alive.size()-1): continue
  var begin={3:6.5,4:14.0,1:26.0}[i]
  events.append({"person":i,"at":begin,"exposure":0.0,"phase":0})

func witnesses(step):
 for event in events:
  var age=time-event.at
  if age<0 or event.phase>=3: continue
  var i=event.person
  if event.phase==0:
   if age>.55:
    event.phase=4
    continue
   if state!=QUIET or responding: continue
   event.phase=1
   notices.append([i,1])
  if event.phase==1:
   if age>3.0:
    event.phase=4
    continue
   if state!=QUIET or responding: continue
   # A watches the reflected lamps, nk answers a call and Z approaches
   # the crying figure. The three exposures have different detection times.
   event.exposure+=step
   if event.exposure>={3:2.2,4:1.25,1:1.85}[i]:
    event.phase=2
    locked=last_night
    notices.append([i,2])
  if event.phase==2 and age>=4.0:
   event.phase=3
   losses.append(i)
   notices.append([i,3])

func start(warned,empty,relation):
 lower_alert=warned
 # Resources affect attention, never the result of the attack directly.
 pressure=clampf((.35 if empty else 0.0)-relation*.08,0.0,.55)

func call_out():
 if time<0 or interrupted or time<call_after or state>=FOUND: return false
 call_after=time+1.8
 voice=1.15
 responding=true
 return true

func intervene():
 if state==LOST or locked: return
 interrupted=true
 state=QUIET
 suspicion=0
 voice=0

func crying():
 return time>=CRY and not interrupted and not responding and state<FOUND and not events.any(func(e):return e.person==1 and e.phase==2)

func tick(delta,eyes,standing=false,visible=true):
 # Subdivide long frames so attack, interruption and dawn stay ordered.
 while delta>0.00001 and state!=LOST and time<DAWN:
  var step=minf(.05,delta)
  delta-=step
  time+=step
  if time<0 or interrupted: continue
  if later: witnesses(step)
  if state>=FOUND:
   committed+=step
   if committed>=1.15: state=STRIKE
   if committed>=2.15: state=LOST
   continue
  # The lower bunk is targeted first. Only sustained, noticed exposure
  # there leads to an attack. Drawing attention can interrupt that window.
  var at_lower=not later and time>=10.5 and time<14.0
  if at_lower and not lower_alert and not responding and state==QUIET:
   lower_exposure+=step
   if lower_exposure>=1.8: lower_missing=true
  var near_bed=time>=7.5-pressure*3 and time<CRY and not at_lower
  if later and events.any(func(e):return e.phase in [1,2]): near_bed=false
  var watching=(near_bed or responding or (standing and time>=5)) and visible
  var rate=0.0
  if watching and not crying():
   if eyes==OPEN: rate=.56+pressure*.16
   elif eyes==PEEK: rate=.16
  if voice>0:
   rate+=1.08
   voice=maxf(0,voice-step)
  suspicion=clampf(suspicion+step*(rate if rate>0 else -.75),0,1)
  if suspicion>=1.0: state=FOUND
  elif suspicion>=.30: state=LISTENING
  elif suspicion<=0:
   state=QUIET
   responding=false
 if state in [FOUND,STRIKE] and time>=DAWN:
  time=DAWN-.05
