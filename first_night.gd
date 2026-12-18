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
 if state==LOST: return
 interrupted=true
 state=QUIET
 suspicion=0
 voice=0

func crying():
 return time>=CRY and not interrupted and not responding and state<FOUND

func tick(delta,eyes,standing=false,visible=true):
 # Subdivide long frames so attack, interruption and dawn stay ordered.
 while delta>0.00001 and state!=LOST and time<DAWN:
  var step=minf(.05,delta)
  delta-=step
  time+=step
  if time<0 or interrupted: continue
  if state>=FOUND:
   committed+=step
   if committed>=1.15: state=STRIKE
   if committed>=2.15: state=LOST
   continue
  # The lower bunk is targeted first. Only sustained, noticed exposure
  # there leads to an attack. Drawing attention can interrupt that window.
  var at_lower=time>=10.5 and time<14.0
  if at_lower and not lower_alert and not responding and state==QUIET:
   lower_exposure+=step
   if lower_exposure>=1.8: lower_missing=true
  var near_bed=time>=7.5-pressure*3 and time<CRY and not at_lower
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
