extends SceneTree
const Chapter=preload("res://chapter.gd")
const Night=preload("res://first_night.gd")

func night(c):
 var w=Night.new()
 w.prepare(c)
 return w

func _initialize():
 for a in [1,3,4]:
  for b in [1,3,4]:
   if a==b: continue
   var c=Chapter.new()
   c.state.gone=[0]
   c.state.box=true
   var last=8-a-b
   for i in [a,b,last]:
    var quiet=night(c)
    quiet.tick(40,Night.SHUT)
    assert(quiet.losses.is_empty() and not quiet.lower_missing)
    if i==last: c.state.cabinet=true
    c.state.plans=[i]
    var w=night(c)
    w.tick(w.events[0].at+.3,Night.SHUT)
    assert(w.signal_bunk() and not w.signal_bunk())
    w.tick(40,Night.SHUT)
    assert(w.losses.is_empty() and w.state==Night.QUIET)
    w=night(c)
    # Pre-lock intervention must stop the attempt, even on the last night.
    w.tick(w.events[0].at+.3,Night.SHUT)
    w.intervene()
    w.tick(40,Night.SHUT)
    assert(w.losses.is_empty())
    w=night(c)
    w.tick(w.events[0].at+2.6,Night.SHUT)
    assert(w.locked==(i==last))
    if w.locked:
     assert(not w.signal_bunk())
     w.intervene()
     assert(not w.interrupted)
    w.tick(40,Night.SHUT)
    assert(w.losses==[i] and w.state==Night.QUIET)
    c.state.gone.append(i)
    c.state.plans.clear()
   assert(c.alone() and c.state.gone==[0,a,b,last])
 var c=Chapter.new()
 c.state.gone=[0]
 c.state.box=true
 c.state.plans=[1,4,3]
 var w=night(c)
 w.tick(40,Night.SHUT)
 assert(w.losses.size()==2)
 print("BRANCHES PASS: all six orders, quiet nights, timely signal, intervention, final lock, two-loss limit")
 quit()
