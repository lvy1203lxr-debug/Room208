extends Node

# Short original mono cues. Captions carry the same information without audio.
var clips={}

func _ready():
 var rng=RandomNumberGenerator.new()
 rng.seed=208
 var lengths={"knock":.25,"step":.32,"creak":.8,"sob":1.55,"breath":1.1,"hit":.6,"bird":.52,"paper":.85,"pencil":1.23}
 for kind in lengths:
  var length=lengths[kind]
  var clip=AudioStreamWAV.new()
  clip.format=AudioStreamWAV.FORMAT_16_BITS
  clip.mix_rate=22050
  var data=PackedByteArray()
  var frames=int(length*clip.mix_rate)
  data.resize(frames*2)
  var noise=0.0
  var phase=0.0
  for j in frames:
   var t=float(j)/clip.mix_rate
   var u=t/length
   noise=lerpf(noise,rng.randf_range(-1,1),.18)
   var sample=0.0
   match kind:
    "paper": sample=noise*.5*sin(PI*u)*(.55+.45*sin(18*t))
    "pencil":
     sample=.42*exp(-14*t)*sin(342*t)
     for bounce in [.29,.55,.74,.86,.94]:
      var age=t-bounce
      if age>=0: sample+=(1.2-bounce)*exp(-42*age)*(.45*sin(5890*age)+noise)
    "knock": sample=exp(-20*t)*(sin(950*t)+.48*sin(1670*t)+noise)
    "step": sample=exp(-13*t)*(.65*sin(435*t)+noise*1.5)
    "creak": sample=sin(PI*u)*(.24*sin(2030*t+3*sin(36*t))+.14*sin(3872*t)+noise*.22)
    "sob":
     phase+=TAU*(236-64*u+13*sin(27*t))/clip.mix_rate
     sample=pow(sin(PI*u),2)*(.35+.15*sin(17*t))*(sin(phase)+.34*sin(2*phase)+noise)
    "breath": sample=sin(PI*u)*noise*.8
    "hit": sample=exp(-6*t)*(sin(369*t)+noise*2)
    "bird": sample=.16*sin(PI*u)*sin(12900*t+48*sin(t*22))
   data.encode_s16(j*2,int(clampf(sample,-1.6,1.6)*13500))
  clip.data=data
  clips[kind]=clip

func cue(kind,pos):
 var sound=AudioStreamPlayer3D.new()
 add_child(sound)
 sound.stream=clips[kind]
 sound.unit_size=3.5
 sound.global_position=pos
 sound.finished.connect(sound.queue_free)
 sound.play()

func silence():
 for sound in get_children():
  sound.stop()
  sound.queue_free()
