extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.inside=true
 g.set_physics_process(false)
 await physics_frame
 for key in g.doors:
  var d=g.doors[key]
  var center=d.frame.position
  var axis=d.frame.basis.z
  g.player.position=center+axis*.68
  var step=-axis*1.36
  assert(g.player.test_move(g.player.global_transform,step),key+" closed")
  g.interact(key,false)
  await create_timer(.5).timeout
  assert(not g.player.test_move(g.player.global_transform,step),key+" open")
  g.player.position=center
  g.interact(key,false)
  assert(d.open)
  g.player.position=center-axis*.68
  assert(not g.player.test_move(g.player.global_transform,-step),key+" reverse")
  g.interact(key,false)
  await create_timer(.5).timeout
  assert(g.player.test_move(g.player.global_transform,-step))
  print(key," PASS")
 quit()
